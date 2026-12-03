import 'package:flutter/foundation.dart';
import '../services/web_repository.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/categoria.dart';
import '../services/sync_service.dart';

class CategoriaRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<List<Categoria>> listar() async {
    if (kIsWeb) {
      final dados = await WebRepository.listar('categorias', 'nome');
      return dados.map((map) => Categoria.fromMap(map)).toList();
    }
    final db = await _dbHelper.database;
    final resultado = await db.query(
      'categorias',
      where: 'excluido = 0',
      orderBy: 'nome COLLATE NOCASE',
    );
    return resultado.map((map) => Categoria.fromMap(map)).toList();
  }

  Future<void> inserir(Categoria categoria) async {
    if (kIsWeb) return WebRepository.inserir('categorias', categoria.toMap());
    final db = await _dbHelper.database;
    final dados = categoria.toMap();
    dados['pendente'] = 1;
    await db.insert('categorias', dados);
    SyncService.instance.enviarPendentes();
  }

  Future<void> atualizar(Categoria categoria) async {
    if (kIsWeb) return WebRepository.atualizar('categorias', categoria.id!, categoria.toMap());
    final db = await _dbHelper.database;
    final dados = categoria.toMap();
    dados['pendente'] = 1;
    await db.update('categorias', dados,
        where: 'id = ?', whereArgs: [categoria.id]);
    SyncService.instance.enviarPendentes();
  }

  // retorna false se a categoria ainda tem livros
  Future<bool> excluir(int id) async {
    if (kIsWeb) return WebRepository.excluirRelacionado('categorias', 'categoria_id', id);
    final db = await _dbHelper.database;

    final total = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM livros WHERE categoria_id = ? AND excluido = 0',
      [id],
    ));
    if (total != null && total > 0) {
      return false;
    }

    await db.update(
      'categorias',
      {'excluido': 1, 'pendente': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
    SyncService.instance.enviarPendentes();
    return true;
  }
}
