import 'package:flutter/foundation.dart';
import '../services/web_repository.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/autor.dart';
import '../services/sync_service.dart';

class AutorRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<List<Autor>> listar() async {
    if (kIsWeb) {
      final dados = await WebRepository.listar('autores', 'nome');
      return dados.map((map) => Autor.fromMap(map)).toList();
    }
    final db = await _dbHelper.database;
    final resultado = await db.query(
      'autores',
      where: 'excluido = 0',
      orderBy: 'nome COLLATE NOCASE',
    );
    return resultado.map((map) => Autor.fromMap(map)).toList();
  }

  Future<void> inserir(Autor autor) async {
    if (kIsWeb) return WebRepository.inserir('autores', autor.toMap());
    final db = await _dbHelper.database;
    final dados = autor.toMap();
    dados['pendente'] = 1;
    await db.insert('autores', dados);
    SyncService.instance.enviarPendentes();
  }

  Future<void> atualizar(Autor autor) async {
    if (kIsWeb) return WebRepository.atualizar('autores', autor.id!, autor.toMap());
    final db = await _dbHelper.database;
    final dados = autor.toMap();
    dados['pendente'] = 1;
    await db.update('autores', dados, where: 'id = ?', whereArgs: [autor.id]);
    SyncService.instance.enviarPendentes();
  }

  // retorna false se o autor ainda tem livros cadastrados
  Future<bool> excluir(int id) async {
    if (kIsWeb) return WebRepository.excluirRelacionado('autores', 'autor_id', id);
    final db = await _dbHelper.database;

    final total = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM livros WHERE autor_id = ? AND excluido = 0',
      [id],
    ));
    if (total != null && total > 0) {
      return false;
    }

    await db.update(
      'autores',
      {'excluido': 1, 'pendente': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
    SyncService.instance.enviarPendentes();
    return true;
  }
}
