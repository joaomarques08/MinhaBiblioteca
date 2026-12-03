class Livro {
  final int? id;
  final String titulo;
  final int? ano;
  final int autorId;
  final int categoriaId;
  final int editoraId;
  final String? fotoCapa;

  // esses três só vêm preenchidos na listagem (JOIN), pra mostrar os nomes
  final String? autorNome;
  final String? categoriaNome;
  final String? editoraNome;

  Livro({
    this.id,
    required this.titulo,
    this.ano,
    required this.autorId,
    required this.categoriaId,
    required this.editoraId,
    this.fotoCapa,
    this.autorNome,
    this.categoriaNome,
    this.editoraNome,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'titulo': titulo,
      'ano': ano,
      'autor_id': autorId,
      'categoria_id': categoriaId,
      'editora_id': editoraId,
      'foto_capa': fotoCapa,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Livro.fromMap(Map<String, dynamic> map) {
    return Livro(
      id: map['id'],
      titulo: map['titulo'],
      ano: map['ano'],
      autorId: map['autor_id'],
      categoriaId: map['categoria_id'],
      editoraId: map['editora_id'],
      fotoCapa: map['foto_capa'],
      autorNome: map['autor_nome'],
      categoriaNome: map['categoria_nome'],
      editoraNome: map['editora_nome'],
    );
  }
}
