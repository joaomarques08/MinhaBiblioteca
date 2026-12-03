import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/categoria.dart';
import '../repositories/categoria_repository.dart';

abstract class CategoriaState {}

class CategoriaInitial extends CategoriaState {}

class CategoriaLoading extends CategoriaState {}

class CategoriaLoaded extends CategoriaState {
  final List<Categoria> categorias;
  CategoriaLoaded(this.categorias);
}

class CategoriaError extends CategoriaState {
  final String mensagem;
  CategoriaError(this.mensagem);
}

class CategoriaAviso extends CategoriaState {
  final String mensagem;
  CategoriaAviso(this.mensagem);
}

class CategoriaCubit extends Cubit<CategoriaState> {
  final CategoriaRepository _repository;

  CategoriaCubit(this._repository) : super(CategoriaInitial());

  Future<void> carregar() async {
    emit(CategoriaLoading());
    try {
      final categorias = await _repository.listar();
      emit(CategoriaLoaded(categorias));
    } catch (e) {
      emit(CategoriaError('Erro ao carregar as categorias: $e'));
    }
  }

  Future<void> salvar(Categoria categoria) async {
    try {
      if (categoria.id == null) {
        await _repository.inserir(categoria);
      } else {
        await _repository.atualizar(categoria);
      }
      await carregar();
    } catch (e) {
      emit(CategoriaError('Erro ao salvar a categoria: $e'));
    }
  }

  Future<void> excluir(int id) async {
    try {
      final excluiu = await _repository.excluir(id);
      if (!excluiu) {
        emit(CategoriaAviso(
            'Não é possível excluir: existem livros cadastrados nessa categoria.'));
      }
      await carregar();
    } catch (e) {
      emit(CategoriaError('Erro ao excluir a categoria: $e'));
    }
  }
}
