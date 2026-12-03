import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

// No navegador, as consultas são feitas direto no Supabase.
class WebRepository {
  static SupabaseClient get _client => Supabase.instance.client;
  static final _random = Random.secure();

  static Future<List<Map<String, dynamic>>> listar(
      String tabela, String ordem) async {
    return await _client.from(tabela).select().order(ordem);
  }

  static Future<List<Map<String, dynamic>>> listarLivros() async {
    final resultado = await _client
        .from('livros')
        .select('*, autores(nome), categorias(nome), editoras(nome)')
        .order('titulo');

    final livros = <Map<String, dynamic>>[];
    for (final linha in resultado) {
      final livro = Map<String, dynamic>.from(linha);
      livro['autor_nome'] = linha['autores']?['nome'];
      livro['categoria_nome'] = linha['categorias']?['nome'];
      livro['editora_nome'] = linha['editoras']?['nome'];
      livros.add(livro);
    }
    return livros;
  }

  static Future<void> inserir(String tabela, Map<String, dynamic> dados) async {
    // Gera um ID diferente dos números pequenos usados no celular.
    dados['id'] = (1 << 48) +
        _random.nextInt(1 << 24) * (1 << 24) +
        _random.nextInt(1 << 24);
    await _client.from(tabela).insert(dados);
  }

  static Future<void> atualizar(
      String tabela, int id, Map<String, dynamic> dados) async {
    await _client.from(tabela).update(dados).eq('id', id);
  }

  static Future<void> excluir(String tabela, int id) async {
    await _client.from(tabela).delete().eq('id', id);
  }

  static Future<bool> excluirRelacionado(
      String tabela, String coluna, int id) async {
    final livros =
        await _client.from('livros').select('id').eq(coluna, id).limit(1);
    if (livros.isNotEmpty) return false;
    try {
      await excluir(tabela, id);
      return true;
    } on PostgrestException catch (e) {
      if (e.code == '23503') return false;
      rethrow;
    }
  }
}
