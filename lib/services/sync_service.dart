import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../database/database_helper.dart';
import '../utils/arquivos.dart';

// Cuida da sincronização entre o SQLite e o Supabase.
// No celular, envia os dados pendentes e baixa as mudanças do Supabase.
// Na web, a atualização apenas recarrega os dados.
class SyncService {
  static final SyncService instance = SyncService._();
  SyncService._();

  final _dbHelper = DatabaseHelper.instance;
  StreamSubscription? _assinatura;
  bool _ocupado = false;
  bool? _proximaSincronizacaoCompleta;

  // a tela inicial usa isso pra mostrar o aviso de "sem conexão"
  final ValueNotifier<bool> online = ValueNotifier(true);

  // chamado depois de baixar dados, pra tela recarregar as listas
  VoidCallback? aoAtualizarDados;

  SupabaseClient get _client => Supabase.instance.client;

  Future<void> iniciar() async {
    online.value = await temConexao();

    _assinatura?.cancel();
    _assinatura = Connectivity().onConnectivityChanged.listen((resultados) {
      final conectado = !resultados.contains(ConnectivityResult.none);
      online.value = conectado;
      if (conectado) {
        // voltou a internet, envia o que ficou pendente
        sincronizar();
      }
    });

    sincronizar();
  }

  Future<bool> temConexao() async {
    final resultado = await Connectivity().checkConnectivity();
    return !resultado.contains(ConnectivityResult.none);
  }

  // envia os pendentes e depois baixa tudo do Supabase
  Future<String> sincronizar() {
    return _executar(completo: true);
  }

  // só envia os pendentes (usado depois de salvar/excluir algo)
  Future<void> enviarPendentes() async {
    await _executar(completo: false);
  }

  Future<String> _executar({required bool completo}) async {
    if (kIsWeb) {
      if (!await temConexao()) return 'Sem conexão com a internet.';
      if (completo) aoAtualizarDados?.call();
      return 'Dados atualizados do Supabase.';
    }

    if (!SupabaseConfig.configurado) {
      return 'Supabase não configurado. Os dados estão salvos só no aparelho.';
    }

    if (_ocupado) {
      // já tem uma sincronização rodando, roda de novo quando terminar
      _proximaSincronizacaoCompleta =
          completo || (_proximaSincronizacaoCompleta ?? false);
      return 'Sincronização em andamento...';
    }

    _ocupado = true;
    try {
      if (!await temConexao()) {
        return 'Sem conexão. As alterações ficam salvas no aparelho.';
      }

      final falhas = await _enviar();

      if (completo) {
        await _baixar();
        aoAtualizarDados?.call();
      }

      if (falhas > 0) {
        return '$falhas registro(s) não foram enviados. Tente de novo mais tarde.';
      }
      return 'Sincronização concluída.';
    } catch (e) {
      debugPrint('Erro na sincronização: $e');
      return 'Erro ao sincronizar. Tente novamente mais tarde.';
    } finally {
      _ocupado = false;
      final proxima = _proximaSincronizacaoCompleta;
      _proximaSincronizacaoCompleta = null;
      if (proxima != null) {
        unawaited(_executar(completo: proxima));
      }
    }
  }

  // ---------- ENVIO ----------

  // IS também compara campos nulos, como a foto e o país.
  String _compararLinha(Map<String, Object?> linha) {
    return linha.keys.map((coluna) => '$coluna IS ?').join(' AND ');
  }

  Future<int> _enviar() async {
    final db = await _dbHelper.database;
    int falhas = 0;

    // 1) inserções e alterações (livros por último, porque dependem dos outros)
    for (final tabela in ['autores', 'categorias', 'editoras', 'livros']) {
      final pendentes =
          await db.query(tabela, where: 'pendente = 1 AND excluido = 0');

      for (final linha in pendentes) {
        try {
          final dados = Map<String, dynamic>.from(linha);
          dados.remove('pendente');
          dados.remove('excluido');

          if (tabela == 'livros') {
            dados['foto_capa'] =
                await _enviarFoto(dados['foto_capa'], dados['id']);
          }

          await _client.from(tabela).upsert(dados);
          // Só confirma a versão que foi enviada. Uma edição ou exclusão
          // durante a requisição continua pendente para a próxima passagem.
          await db.update(tabela, {'pendente': 0},
              where: _compararLinha(linha), whereArgs: linha.values.toList());
        } catch (e) {
          falhas++;
          debugPrint('Erro ao enviar $tabela ${linha['id']}: $e');
        }
      }
    }

    // 2) exclusões (livros primeiro, senão o Supabase reclama da chave estrangeira)
    for (final tabela in ['livros', 'editoras', 'categorias', 'autores']) {
      final excluidos =
          await db.query(tabela, where: 'pendente = 1 AND excluido = 1');

      for (final linha in excluidos) {
        try {
          if (tabela == 'livros') {
            try {
              await _client.storage
                  .from('capas')
                  .remove(['livro_${linha['id']}.jpg']);
            } catch (_) {
              // Se a foto não for apagada, continua com o restante.
            }
          }

          await _client.from(tabela).delete().eq('id', linha['id'] as int);
          await db.delete(tabela,
              where: _compararLinha(linha), whereArgs: linha.values.toList());
        } catch (e) {
          falhas++;
          debugPrint('Erro ao excluir $tabela ${linha['id']}: $e');
        }
      }
    }

    return falhas;
  }

  // Sobe a foto pro Storage do Supabase e devolve a URL pública.
  // Localmente continua guardado só o nome do arquivo.
  Future<String?> _enviarFoto(String? foto, int id) async {
    if (foto == null || foto.isEmpty) return null;
    if (foto.startsWith('http')) return foto;

    final arquivo = File(Arquivos.caminhoCompleto(foto));
    if (!await arquivo.exists()) return null;

    final nomeNoStorage = 'livro_$id.jpg';
    await _client.storage.from('capas').upload(
          nomeNoStorage,
          arquivo,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('capas').getPublicUrl(nomeNoStorage);
  }

  // ---------- DOWNLOAD ----------

  Future<void> _baixar() async {
    final db = await _dbHelper.database;
    final idsRemotos = <String, List<int>>{};

    for (final tabela in ['autores', 'categorias', 'editoras', 'livros']) {
      idsRemotos[tabela] = [];
      int? ultimoId;

      // A API limita a quantidade de linhas por resposta. Leia todas as
      // páginas antes de usar os IDs remotos para excluir registros locais.
      while (true) {
        final consulta = _client.from(tabela).select();
        final remotos =
            await (ultimoId == null ? consulta : consulta.gt('id', ultimoId))
                .order('id', ascending: true)
                .limit(500);
        if (remotos.isEmpty) break;

        // A consulta local e a escrita ocorrem na mesma transação para
        // evitar que o download sobrescreva uma alteração feita no aparelho.
        await db.transaction((txn) async {
          for (final remoto in remotos) {
            final id = remoto['id'] as int;
            idsRemotos[tabela]!.add(id);

            final locais =
                await txn.query(tabela, where: 'id = ?', whereArgs: [id]);
            if (locais.isNotEmpty && locais.first['pendente'] == 1) continue;

            final dados = Map<String, dynamic>.from(remoto);
            dados['pendente'] = 0;
            dados['excluido'] = 0;

            if (locais.isEmpty) {
              await txn.insert(tabela, dados);
            } else {
              if (tabela == 'livros') {
                // mantém a foto que já está no aparelho em vez da URL
                final fotoLocal = locais.first['foto_capa'] as String?;
                if (fotoLocal != null && !fotoLocal.startsWith('http')) {
                  dados['foto_capa'] = fotoLocal;
                }
              }
              await txn.update(tabela, dados, where: 'id = ?', whereArgs: [id]);
            }
          }
        });
        ultimoId = remotos.last['id'] as int;
      }
    }

    // apaga do aparelho o que já foi sincronizado mas não existe mais no Supabase
    for (final tabela in ['livros', 'editoras', 'categorias', 'autores']) {
      final locais =
          await db.query(tabela, columns: ['id'], where: 'pendente = 0');

      for (final local in locais) {
        final id = local['id'] as int;
        if (!idsRemotos[tabela]!.contains(id)) {
          await db.delete(tabela,
              where: 'id = ? AND pendente = 0', whereArgs: [id]);
        }
      }
    }
  }
}
