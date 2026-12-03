import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/categoria_cubit.dart';
import '../models/categoria.dart';
import '../widgets/card_cadastro.dart';
import 'categoria_form_screen.dart';

class CategoriaListScreen extends StatefulWidget {
  const CategoriaListScreen({super.key});

  @override
  State<CategoriaListScreen> createState() => _CategoriaListScreenState();
}

class _CategoriaListScreenState extends State<CategoriaListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CategoriaCubit>().carregar();
  }

  void _abrirFormulario([Categoria? categoria]) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => CategoriaFormScreen(categoria: categoria)),
    );
  }

  Future<void> _confirmarExclusao(Categoria categoria) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir categoria'),
        content: Text('Deseja realmente excluir "${categoria.nome}"?'),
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
      context.read<CategoriaCubit>().excluir(categoria.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<CategoriaCubit, CategoriaState>(
        listener: (context, state) {
          if (state is CategoriaAviso) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.mensagem)),
            );
          }
        },
        buildWhen: (anterior, atual) => atual is! CategoriaAviso,
        builder: (context, state) {
          if (state is CategoriaInitial || state is CategoriaLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CategoriaError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.mensagem, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<CategoriaCubit>().carregar(),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is CategoriaLoaded) {
            if (state.categorias.isEmpty) {
              return const Center(child: Text('Nenhuma categoria cadastrada.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: state.categorias.length,
              itemBuilder: (context, index) {
                final categoria = state.categorias[index];

                return CardCadastro(
                  titulo: categoria.nome,
                  icone: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    foregroundColor: Theme.of(context).colorScheme.onSecondary,
                    child: const Icon(Icons.label_outline_rounded),
                  ),
                  editar: () => _abrirFormulario(categoria),
                  excluir: () => _confirmarExclusao(categoria),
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
