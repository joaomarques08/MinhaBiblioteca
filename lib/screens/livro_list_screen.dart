import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/livro_cubit.dart';
import '../models/livro.dart';
import '../widgets/capa_livro.dart';
import '../widgets/card_cadastro.dart';
import 'livro_form_screen.dart';

class LivroListScreen extends StatefulWidget {
  const LivroListScreen({super.key});

  @override
  State<LivroListScreen> createState() => _LivroListScreenState();
}

class _LivroListScreenState extends State<LivroListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<LivroCubit>().carregar();
  }

  void _abrirFormulario([Livro? livro]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LivroFormScreen(livro: livro)),
    );
  }

  Future<void> _confirmarExclusao(Livro livro) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir livro'),
        content: Text('Deseja realmente excluir "${livro.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmou == true && mounted) {
      context.read<LivroCubit>().excluir(livro.id!);
    }
  }

  String _montarSubtitulo(Livro livro) {
    final linha1 =
        '${livro.autorNome ?? '-'}  |  ${livro.categoriaNome ?? '-'}';
    final linha2 = '${livro.editoraNome ?? '-'}, ${livro.ano ?? '-'}';
    return '$linha1\n$linha2';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Livros')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<LivroCubit, LivroState>(
        builder: (context, state) {
          if (state is LivroInitial || state is LivroLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is LivroError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.mensagem, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<LivroCubit>().carregar(),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is LivroLoaded) {
            if (state.livros.isEmpty) {
              return const Center(child: Text('Nenhum livro cadastrado.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: state.livros.length,
              itemBuilder: (context, index) {
                final livro = state.livros[index];

                return CardCadastro(
                  titulo: livro.titulo,
                  icone: CapaLivro(foto: livro.fotoCapa),
                  subtitulo: _montarSubtitulo(livro),
                  editar: () => _abrirFormulario(livro),
                  excluir: () => _confirmarExclusao(livro),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
