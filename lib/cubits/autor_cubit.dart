import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/autor.dart';
import '../repositories/autor_repository.dart';

abstract class AutorState {}

class AutorInitial extends AutorState {}

class AutorLoading extends AutorState {}

class AutorLoaded extends AutorState {
  final List<Autor> autores;
  AutorLoaded(this.autores);
}

class AutorError extends AutorState {
  final String mensagem;
  AutorError(this.mensagem);
}

// usado só pra mostrar um aviso (SnackBar) sem derrubar a lista
class AutorAviso extends AutorState {
  final String mensagem;
  AutorAviso(this.mensagem);
}

class AutorCubit extends Cubit<AutorState> {
  final AutorRepository _repository;

  AutorCubit(this._repository) : super(AutorInitial());

  Future<void> carregar() async {
    emit(AutorLoading());
    try {
      final autores = await _repository.listar();
      emit(AutorLoaded(autores));
    } catch (e) {
      emit(AutorError('Erro ao carregar os autores: $e'));
    }
  }

  Future<void> salvar(Autor autor) async {
    try {
      if (autor.id == null) {
        await _repository.inserir(autor);
      } else {
        await _repository.atualizar(autor);
      }
      await carregar();
    } catch (e) {
      emit(AutorError('Erro ao salvar o autor: $e'));
    }
  }

  Future<void> excluir(int id) async {
    try {
      final excluiu = await _repository.excluir(id);
      if (!excluiu) {
        emit(AutorAviso(
            'Não é possível excluir: existem livros cadastrados com esse autor.'));
      }
      await carregar();
    } catch (e) {
      emit(AutorError('Erro ao excluir o autor: $e'));
    }
  }
}
