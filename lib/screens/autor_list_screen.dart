import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/autor_cubit.dart';
import '../models/autor.dart';
import '../utils/datas.dart';
import '../widgets/card_cadastro.dart';
import 'autor_form_screen.dart';

class AutorListScreen extends StatefulWidget {
  const AutorListScreen({super.key});

  @override
  State<AutorListScreen> createState() => _AutorListScreenState();
}

class _AutorListScreenState extends State<AutorListScreen> {
  @override
  void initState() {
    super.initState();
    // recarrega sempre que a tela abre
    context.read<AutorCubit>().carregar();
  }

  void _abrirFormulario([Autor? autor]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AutorFormScreen(autor: autor)),
    );
  }

  Future<void> _confirmarExclusao(Autor autor) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir autor'),
        content: Text('Deseja realmente excluir "${autor.nome}"?'),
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
      context.read<AutorCubit>().excluir(autor.id!);
    }
  }

  String _montarSubtitulo(Autor autor) {
    final partes = <String>[];
    if (autor.cidadeNascimento != null) partes.add(autor.cidadeNascimento!);
    if (autor.paisNascimento != null) partes.add(autor.paisNascimento!);
    if (autor.dataNascimento != null) {
      partes.add(formatarData(autor.dataNascimento!));
    }
    return partes.join(' - ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Autores')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<AutorCubit, AutorState>(
        listener: (context, state) {
          if (state is AutorAviso) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.mensagem)),
            );
          }
        },
        buildWhen: (anterior, atual) => atual is! AutorAviso,
        builder: (context, state) {
          if (state is AutorInitial || state is AutorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AutorError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.mensagem, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<AutorCubit>().carregar(),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is AutorLoaded) {
            if (state.autores.isEmpty) {
              return const Center(child: Text('Nenhum autor cadastrado.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: state.autores.length,
              itemBuilder: (context, index) {
                final autor = state.autores[index];
                final subtitulo = _montarSubtitulo(autor);

                return CardCadastro(
                  titulo: autor.nome,
                  icone: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    foregroundColor: Theme.of(context).colorScheme.onSecondary,
                    child: Text(
                        autor.nome.isEmpty ? '?' : autor.nome[0].toUpperCase()),
                  ),
                  subtitulo: subtitulo.isEmpty ? null : subtitulo,
                  editar: () => _abrirFormulario(autor),
                  excluir: () => _confirmarExclusao(autor),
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
