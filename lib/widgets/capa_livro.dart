import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../utils/arquivos.dart';

// Mostra a capa do livro. Pode ser um arquivo do aparelho (só o nome
// fica salvo no banco) ou uma URL que veio do Supabase.
class CapaLivro extends StatelessWidget {
  final String? foto;
  final double largura;
  final double altura;

  const CapaLivro({
    super.key,
    required this.foto,
    this.largura = 50,
    this.altura = 70,
  });

  @override
  Widget build(BuildContext context) {
    Widget imagem;

    if (foto == null || foto!.isEmpty) {
      imagem = const Icon(Icons.menu_book, size: 32, color: Colors.grey);
    } else if (foto!.startsWith('http')) {
      imagem = Image.network(
        foto!,
        width: largura,
        height: altura,
        fit: BoxFit.cover,
        errorBuilder: (context, erro, stack) =>
            const Icon(Icons.broken_image, color: Colors.grey),
      );
    } else if (kIsWeb) {
      imagem = const Icon(Icons.broken_image, color: Colors.grey);
    } else {
      imagem = Image.file(
        File(Arquivos.caminhoCompleto(foto!)),
        width: largura,
        height: altura,
        fit: BoxFit.cover,
        errorBuilder: (context, erro, stack) =>
            const Icon(Icons.broken_image, color: Colors.grey),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: largura,
        height: altura,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: imagem,
      ),
    );
  }
}
