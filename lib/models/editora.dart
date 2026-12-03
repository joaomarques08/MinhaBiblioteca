class Editora {
  final int? id;
  final String nome;
  final String? pais;

  Editora({this.id, required this.nome, this.pais});

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nome': nome,
      'pais': pais,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Editora.fromMap(Map<String, dynamic> map) {
    return Editora(
      id: map['id'],
      nome: map['nome'],
      pais: map['pais'],
    );
  }
}
