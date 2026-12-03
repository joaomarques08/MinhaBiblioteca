class Categoria {
  final int? id;
  final String nome;

  Categoria({this.id, required this.nome});

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nome': nome,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'],
      nome: map['nome'],
    );
  }
}
