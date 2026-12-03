import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/editora_cubit.dart';
import '../models/editora.dart';
import '../widgets/painel_formulario.dart';

class EditoraFormScreen extends StatefulWidget {
  final Editora? editora;

  const EditoraFormScreen({super.key, this.editora});

  @override
  State<EditoraFormScreen> createState() => _EditoraFormScreenState();
}

class _EditoraFormScreenState extends State<EditoraFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _paisController = TextEditingController();
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final editora = widget.editora;
    if (editora != null) {
      _nomeController.text = editora.nome;
      _paisController.text = editora.pais ?? '';
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _paisController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final pais = _paisController.text.trim();

    final editora = Editora(
      id: widget.editora?.id,
      nome: _nomeController.text.trim(),
      pais: pais.isEmpty ? null : pais,
    );

    final cubit = context.read<EditoraCubit>();
    await cubit.salvar(editora);

    if (!mounted) return;
    if (cubit.state is EditoraError) {
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text((cubit.state as EditoraError).mensagem)),
      );
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.editora != null;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar editora' : 'Nova editora')),
      body: Form(
        key: _formKey,
        child: PainelFormulario(
          children: [
            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome da editora',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Informe o nome da editora';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _paisController,
              decoration: const InputDecoration(
                labelText: 'País',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _salvando ? null : _salvar,
              child: Text(_salvando ? 'Salvando...' : 'Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
