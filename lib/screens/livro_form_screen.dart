import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../cubits/autor_cubit.dart';
import '../cubits/categoria_cubit.dart';
import '../cubits/editora_cubit.dart';
import '../cubits/livro_cubit.dart';
import '../models/autor.dart';
import '../models/categoria.dart';
import '../models/editora.dart';
import '../models/livro.dart';
import '../widgets/capa_livro.dart';
import '../widgets/painel_formulario.dart';

class LivroFormScreen extends StatefulWidget {
  final Livro? livro;

  const LivroFormScreen({super.key, this.livro});

  @override
  State<LivroFormScreen> createState() => _LivroFormScreenState();
}

class _LivroFormScreenState extends State<LivroFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _anoController = TextEditingController();
  final _picker = ImagePicker();

  int? _autorId;
  int? _categoriaId;
  int? _editoraId;
  String? _fotoCapa; // só o nome do arquivo
  bool _salvando = false;

  @override
  void initState() {
    super.initState();

    final livro = widget.livro;
    if (livro != null) {
      _tituloController.text = livro.titulo;
      _anoController.text = livro.ano?.toString() ?? '';
      _autorId = livro.autorId;
      _categoriaId = livro.categoriaId;
      _editoraId = livro.editoraId;
      _fotoCapa = livro.fotoCapa;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _anoController.dispose();
    super.dispose();
  }

  Future<void> _escolherFoto(ImageSource origem) async {
    try {
      final imagem = await _picker.pickImage(
        source: origem,
        maxWidth: 800,
        imageQuality: 80,
      );
      if (imagem == null) return; // usuário cancelou

      if (kIsWeb) {
        final bytes = await imagem.readAsBytes();
        final nome =
            'web_${DateTime.now().microsecondsSinceEpoch}_${bytes.length}.jpg';
        await Supabase.instance.client.storage.from('capas').uploadBinary(
              nome,
              bytes,
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            );
        final url =
            Supabase.instance.client.storage.from('capas').getPublicUrl(nome);
        if (!mounted) return;
        setState(() => _fotoCapa = url);
        return;
      }

      // copia a foto pra pasta do app, senão o arquivo temporário pode sumir
      final pasta = await getApplicationDocumentsDirectory();
      final nomeArquivo = 'capa_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(imagem.path).copy('${pasta.path}/$nomeArquivo');

      if (!mounted) return;
      setState(() {
        _fotoCapa = nomeArquivo;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível carregar a imagem.')),
      );
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final livro = Livro(
      id: widget.livro?.id,
      titulo: _tituloController.text.trim(),
      ano: int.parse(_anoController.text.trim()),
      autorId: _autorId!,
      categoriaId: _categoriaId!,
      editoraId: _editoraId!,
      fotoCapa: _fotoCapa,
    );

    final cubit = context.read<LivroCubit>();
    await cubit.salvar(livro);

    if (!mounted) return;
    if (cubit.state is LivroError) {
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text((cubit.state as LivroError).mensagem)),
      );
      return;
    }
    Navigator.pop(context);
  }

  // campo de seleção (dropdown) usado para autor, categoria e editora
  Widget _campoSelecao({
    required String rotulo,
    required int? valor,
    required List<DropdownMenuItem<int>> itens,
    required ValueChanged<int?> aoMudar,
    required String mensagemErro,
  }) {
    // evita erro se o valor ainda não está na lista (ex: lista carregando)
    final valorValido = itens.any((item) => item.value == valor) ? valor : null;

    return FormField<int>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) => valorValido == null ? mensagemErro : null,
      builder: (campo) {
        return InputDecorator(
          isEmpty: valorValido == null,
          decoration: InputDecoration(
            labelText: rotulo,
            errorText: campo.errorText,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: valorValido,
              isExpanded: true,
              isDense: true,
              items: itens,
              onChanged: (novo) {
                aoMudar(novo);
                campo.didChange(novo);
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.livro != null;

    // pega as listas que já estão carregadas nos outros cubits
    final estadoAutores = context.watch<AutorCubit>().state;
    final estadoCategorias = context.watch<CategoriaCubit>().state;
    final estadoEditoras = context.watch<EditoraCubit>().state;

    final autores =
        estadoAutores is AutorLoaded ? estadoAutores.autores : <Autor>[];
    final categorias = estadoCategorias is CategoriaLoaded
        ? estadoCategorias.categorias
        : <Categoria>[];
    final editoras =
        estadoEditoras is EditoraLoaded ? estadoEditoras.editoras : <Editora>[];

    final faltaCadastro =
        autores.isEmpty || categorias.isEmpty || editoras.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar livro' : 'Novo livro')),
      body: Form(
        key: _formKey,
        child: PainelFormulario(
          children: [
            if (faltaCadastro)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .secondary
                      .withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Para cadastrar um livro é preciso ter pelo menos um autor, '
                  'uma categoria e uma editora cadastrados.',
                ),
              ),

            // capa
            Center(
              child: CapaLivro(foto: _fotoCapa, largura: 140, altura: 200),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _escolherFoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Câmera'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _escolherFoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeria'),
                ),
              ],
            ),
            if (_fotoCapa != null)
              TextButton(
                onPressed: () => setState(() => _fotoCapa = null),
                child: const Text('Remover foto'),
              ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _tituloController,
              decoration: const InputDecoration(
                labelText: 'Título',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Informe o título do livro';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _anoController,
              decoration: const InputDecoration(
                labelText: 'Ano de publicação',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Informe o ano';
                }
                final ano = int.tryParse(valor.trim());
                if (ano == null || ano < 1 || ano > DateTime.now().year) {
                  return 'Ano inválido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            _campoSelecao(
              rotulo: 'Autor',
              valor: _autorId,
              itens: autores
                  .map((a) => DropdownMenuItem<int>(
                        value: a.id,
                        child: Text(a.nome, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              aoMudar: (valor) => setState(() => _autorId = valor),
              mensagemErro: 'Selecione o autor',
            ),
            const SizedBox(height: 16),

            _campoSelecao(
              rotulo: 'Categoria',
              valor: _categoriaId,
              itens: categorias
                  .map((c) => DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(c.nome, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              aoMudar: (valor) => setState(() => _categoriaId = valor),
              mensagemErro: 'Selecione a categoria',
            ),
            const SizedBox(height: 16),

            _campoSelecao(
              rotulo: 'Editora',
              valor: _editoraId,
              itens: editoras
                  .map((e) => DropdownMenuItem<int>(
                        value: e.id,
                        child: Text(e.nome, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              aoMudar: (valor) => setState(() => _editoraId = valor),
              mensagemErro: 'Selecione a editora',
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: (_salvando || faltaCadastro) ? null : _salvar,
              child: Text(_salvando ? 'Salvando...' : 'Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
