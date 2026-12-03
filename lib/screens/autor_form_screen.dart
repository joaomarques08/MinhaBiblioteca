import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/autor_cubit.dart';
import '../models/autor.dart';
import '../utils/datas.dart';
import '../widgets/painel_formulario.dart';

class AutorFormScreen extends StatefulWidget {
  final Autor? autor;

  const AutorFormScreen({super.key, this.autor});

  @override
  State<AutorFormScreen> createState() => _AutorFormScreenState();
}

class _AutorFormScreenState extends State<AutorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _dataController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _paisController = TextEditingController();

  DateTime? _dataNascimento;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();

    // se veio um autor, é edição: preenche os campos
    final autor = widget.autor;
    if (autor != null) {
      _nomeController.text = autor.nome;
      _cidadeController.text = autor.cidadeNascimento ?? '';
      _paisController.text = autor.paisNascimento ?? '';
      _dataNascimento = autor.dataNascimento;
      if (_dataNascimento != null) {
        _dataController.text = formatarData(_dataNascimento!);
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _dataController.dispose();
    _cidadeController.dispose();
    _paisController.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _dataNascimento ?? DateTime(1970),
      firstDate: DateTime(1000),
      lastDate: DateTime.now(),
    );

    if (data != null) {
      setState(() {
        _dataNascimento = data;
        _dataController.text = formatarData(data);
      });
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final cidade = _cidadeController.text.trim();
    final pais = _paisController.text.trim();

    final autor = Autor(
      id: widget.autor?.id,
      nome: _nomeController.text.trim(),
      dataNascimento: _dataNascimento,
      cidadeNascimento: cidade.isEmpty ? null : cidade,
      paisNascimento: pais.isEmpty ? null : pais,
    );

    final cubit = context.read<AutorCubit>();
    await cubit.salvar(autor);

    if (!mounted) return;
    if (cubit.state is AutorError) {
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text((cubit.state as AutorError).mensagem)),
      );
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.autor != null;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar autor' : 'Novo autor')),
      body: Form(
        key: _formKey,
        child: PainelFormulario(
          children: [
            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Informe o nome do autor';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dataController,
              readOnly: true,
              onTap: _escolherData,
              decoration: InputDecoration(
                labelText: 'Data de nascimento',
                suffixIcon: _dataNascimento == null
                    ? const Icon(Icons.calendar_today)
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _dataNascimento = null;
                            _dataController.clear();
                          });
                        },
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cidadeController,
              decoration: const InputDecoration(
                labelText: 'Cidade de nascimento',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _paisController,
              decoration: const InputDecoration(
                labelText: 'País de nascimento',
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
