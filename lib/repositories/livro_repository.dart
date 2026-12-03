import 'package:flutter/foundation.dart';
import '../services/web_repository.dart';
import '../database/database_helper.dart';
import '../models/livro.dart';
import '../services/sync_service.dart';

class LivroRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<List<Livro>> listar() async {
    if (kIsWeb) {
      final dados = await WebRepository.listarLivros();
      return dados.map((map) => Livro.fromMap(map)).toList();
    }
    final db = await _dbHelper.database;

    // junta com as outras tabelas pra mostrar o nome do autor, categoria e editora
    final resultado = await db.rawQuery('''
      SELECT l.*,
             a.nome AS autor_nome,
             c.nome AS categoria_nome,
             e.nome AS editora_nome
      FROM livros l
      LEFT JOIN autores a ON a.id = l.autor_id
      LEFT JOIN categorias c ON c.id = l.categoria_id
      LEFT JOIN editoras e ON e.id = l.editora_id
      WHERE l.excluido = 0
      ORDER BY l.titulo COLLATE NOCASE
    ''');
    return resultado.map((map) => Livro.fromMap(map)).toList();
  }

  Future<void> inserir(Livro livro) async {
    if (kIsWeb) return WebRepository.inserir('livros', livro.toMap());
    final db = await _dbHelper.database;
    final dados = livro.toMap();
    dados['pendente'] = 1;
    await db.insert('livros', dados);
    SyncService.instance.enviarPendentes();
  }

  Future<void> atualizar(Livro livro) async {
    if (kIsWeb) return WebRepository.atualizar('livros', livro.id!, livro.toMap());
    final db = await _dbHelper.database;
    final dados = livro.toMap();
    dados['pendente'] = 1;
    await db.update('livros', dados, where: 'id = ?', whereArgs: [livro.id]);
    SyncService.instance.enviarPendentes();
  }

  Future<void> excluir(int id) async {
    if (kIsWeb) return WebRepository.excluir('livros', id);
    final db = await _dbHelper.database;
    await db.update(
      'livros',
      {'excluido': 1, 'pendente': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
    SyncService.instance.enviarPendentes();
  }
}
