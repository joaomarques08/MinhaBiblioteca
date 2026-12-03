import 'package:flutter/foundation.dart';
import '../services/web_repository.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/editora.dart';
import '../services/sync_service.dart';

class EditoraRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<List<Editora>> listar() async {
    if (kIsWeb) {
      final dados = await WebRepository.listar('editoras', 'nome');
      return dados.map((map) => Editora.fromMap(map)).toList();
    }
    final db = await _dbHelper.database;
    final resultado = await db.query(
      'editoras',
      where: 'excluido = 0',
      orderBy: 'nome COLLATE NOCASE',
    );
    return resultado.map((map) => Editora.fromMap(map)).toList();
  }

  Future<void> inserir(Editora editora) async {
    if (kIsWeb) return WebRepository.inserir('editoras', editora.toMap());
    final db = await _dbHelper.database;
    final dados = editora.toMap();
    dados['pendente'] = 1;
    await db.insert('editoras', dados);
    SyncService.instance.enviarPendentes();
  }

  Future<void> atualizar(Editora editora) async {
    if (kIsWeb) return WebRepository.atualizar('editoras', editora.id!, editora.toMap());
    final db = await _dbHelper.database;
    final dados = editora.toMap();
    dados['pendente'] = 1;
    await db.update('editoras', dados,
        where: 'id = ?', whereArgs: [editora.id]);
    SyncService.instance.enviarPendentes();
  }

  // retorna false se a editora ainda tem livros
  Future<bool> excluir(int id) async {
    if (kIsWeb) return WebRepository.excluirRelacionado('editoras', 'editora_id', id);
    final db = await _dbHelper.database;

    final total = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM livros WHERE editora_id = ? AND excluido = 0',
      [id],
    ));
    if (total != null && total > 0) {
      return false;
    }

    await db.update(
      'editoras',
      {'excluido': 1, 'pendente': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
    SyncService.instance.enviarPendentes();
    return true;
  }
}
