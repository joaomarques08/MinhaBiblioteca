import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/livro.dart';
import '../repositories/livro_repository.dart';

abstract class LivroState {}

class LivroInitial extends LivroState {}

class LivroLoading extends LivroState {}

class LivroLoaded extends LivroState {
  final List<Livro> livros;
  LivroLoaded(this.livros);
}

class LivroError extends LivroState {
  final String mensagem;
  LivroError(this.mensagem);
}

class LivroCubit extends Cubit<LivroState> {
  final LivroRepository _repository;

  LivroCubit(this._repository) : super(LivroInitial());

  Future<void> carregar() async {
    emit(LivroLoading());
    try {
      final livros = await _repository.listar();
      emit(LivroLoaded(livros));
    } catch (e) {
      emit(LivroError('Erro ao carregar os livros: $e'));
    }
  }

  Future<void> salvar(Livro livro) async {
    try {
      if (livro.id == null) {
        await _repository.inserir(livro);
      } else {
        await _repository.atualizar(livro);
      }
      await carregar();
    } catch (e) {
      emit(LivroError('Erro ao salvar o livro: $e'));
    }
  }

  Future<void> excluir(int id) async {
    try {
      await _repository.excluir(id);
      await carregar();
    } catch (e) {
      emit(LivroError('Erro ao excluir o livro: $e'));
    }
  }
}
