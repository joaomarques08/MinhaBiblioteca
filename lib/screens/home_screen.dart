import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/autor_cubit.dart';
import '../cubits/categoria_cubit.dart';
import '../cubits/editora_cubit.dart';
import '../cubits/livro_cubit.dart';
import '../services/sync_service.dart';
import 'autor_list_screen.dart';
import 'categoria_list_screen.dart';
import 'editora_list_screen.dart';
import 'livro_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _sincronizando = false;

  @override
  void initState() {
    super.initState();
    // quando baixar dados novos do Supabase, recarrega as listas
    SyncService.instance.aoAtualizarDados = _recarregarListas;
    SyncService.instance.iniciar();
  }

  @override
  void dispose() {
    SyncService.instance.aoAtualizarDados = null;
    super.dispose();
  }

  void _recarregarListas() {
    if (!mounted) return;
    context.read<LivroCubit>().carregar();
    context.read<AutorCubit>().carregar();
    context.read<CategoriaCubit>().carregar();
    context.read<EditoraCubit>().carregar();
  }

  Future<void> _sincronizarManual() async {
    setState(() => _sincronizando = true);

    final mensagem = await SyncService.instance.sincronizar();

    if (!mounted) return;
    setState(() => _sincronizando = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  void _abrir(Widget tela) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => tela));
  }

  Widget _atalho(IconData icone, String titulo, Widget tela) {
    final cores = Theme.of(context).colorScheme;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: cores.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: cores.primary.withValues(alpha: 0.12),
          foregroundColor: cores.onSurface,
          child: Icon(icone),
        ),
        title:
            Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => _abrir(tela),
      ),
    );
  }

  Widget _atalhoLivros() {
    final cores = Theme.of(context).colorScheme;

    return Card(
      color: cores.secondary,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: InkWell(
        onTap: () => _abrir(const LivroListScreen()),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Livros',
                  style: TextStyle(
                    color: cores.onSecondary,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.2,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 34,
                backgroundColor: cores.primary,
                foregroundColor: cores.surface,
                child: const Icon(Icons.auto_stories_rounded, size: 34),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: cores.primary,
        foregroundColor: cores.onPrimary,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 64,
        title: Text('Minha Biblioteca', style: TextStyle(color: cores.surface)),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: cores.secondary,
          border: Border(top: BorderSide(color: cores.primary, width: 8)),
        ),
        child: const SafeArea(
          top: false,
          child: SizedBox(height: 40),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ValueListenableBuilder<bool>(
                    valueListenable: SyncService.instance.online,
                    builder: (context, online, child) {
                      if (online) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          kIsWeb
                              ? 'Sem conexão. A versão web precisa de internet para acessar os dados.'
                              : 'Sem conexão. Os dados ficam salvos no aparelho e são '
                                  'enviados quando a internet voltar.',
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
                  ),
                  _atalhoLivros(),
                  const SizedBox(height: 16),
                  _atalho(
                      Icons.person_rounded, 'Autores', const AutorListScreen()),
                  const SizedBox(height: 8),
                  _atalho(Icons.label_rounded, 'Categorias',
                      const CategoriaListScreen()),
                  const SizedBox(height: 8),
                  _atalho(Icons.business_rounded, 'Editoras',
                      const EditoraListScreen()),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton.icon(
                      onPressed: _sincronizando ? null : _sincronizarManual,
                      icon: _sincronizando
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync_rounded),
                      label: Text(
                          _sincronizando ? 'Sincronizando…' : 'Sincronizar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
