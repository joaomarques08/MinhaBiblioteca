import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/editora.dart';
import '../repositories/editora_repository.dart';

abstract class EditoraState {}

class EditoraInitial extends EditoraState {}

class EditoraLoading extends EditoraState {}

class EditoraLoaded extends EditoraState {
  final List<Editora> editoras;
  EditoraLoaded(this.editoras);
}

class EditoraError extends EditoraState {
  final String mensagem;
  EditoraError(this.mensagem);
}

class EditoraAviso extends EditoraState {
  final String mensagem;
  EditoraAviso(this.mensagem);
}

class EditoraCubit extends Cubit<EditoraState> {
  final EditoraRepository _repository;

  EditoraCubit(this._repository) : super(EditoraInitial());

  Future<void> carregar() async {
    emit(EditoraLoading());
    try {
      final editoras = await _repository.listar();
      emit(EditoraLoaded(editoras));
    } catch (e) {
      emit(EditoraError('Erro ao carregar as editoras: $e'));
    }
  }

  Future<void> salvar(Editora editora) async {
    try {
      if (editora.id == null) {
        await _repository.inserir(editora);
      } else {
        await _repository.atualizar(editora);
      }
      await carregar();
    } catch (e) {
      emit(EditoraError('Erro ao salvar a editora: $e'));
    }
  }

  Future<void> excluir(int id) async {
    try {
      final excluiu = await _repository.excluir(id);
      if (!excluiu) {
        emit(EditoraAviso(
            'Não é possível excluir: existem livros cadastrados com essa editora.'));
      }
      await carregar();
    } catch (e) {
      emit(EditoraError('Erro ao excluir a editora: $e'));
    }
  }
}
