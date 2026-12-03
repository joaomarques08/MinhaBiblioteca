import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/editora_cubit.dart';
import '../models/editora.dart';
import '../widgets/card_cadastro.dart';
import 'editora_form_screen.dart';

class EditoraListScreen extends StatefulWidget {
  const EditoraListScreen({super.key});

  @override
  State<EditoraListScreen> createState() => _EditoraListScreenState();
}

class _EditoraListScreenState extends State<EditoraListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EditoraCubit>().carregar();
  }

  void _abrirFormulario([Editora? editora]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditoraFormScreen(editora: editora)),
    );
  }

  Future<void> _confirmarExclusao(Editora editora) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir editora'),
        content: Text('Deseja realmente excluir "${editora.nome}"?'),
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
      context.read<EditoraCubit>().excluir(editora.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editoras')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<EditoraCubit, EditoraState>(
        listener: (context, state) {
          if (state is EditoraAviso) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.mensagem)),
            );
          }
        },
        buildWhen: (anterior, atual) => atual is! EditoraAviso,
        builder: (context, state) {
          if (state is EditoraInitial || state is EditoraLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is EditoraError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.mensagem, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<EditoraCubit>().carregar(),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is EditoraLoaded) {
            if (state.editoras.isEmpty) {
              return const Center(child: Text('Nenhuma editora cadastrada.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: state.editoras.length,
              itemBuilder: (context, index) {
                final editora = state.editoras[index];

                return CardCadastro(
                  titulo: editora.nome,
                  icone: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    foregroundColor: Theme.of(context).colorScheme.onSecondary,
                    child: const Icon(Icons.business_rounded),
                  ),
                  subtitulo: editora.pais,
                  editar: () => _abrirFormulario(editora),
                  excluir: () => _confirmarExclusao(editora),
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
