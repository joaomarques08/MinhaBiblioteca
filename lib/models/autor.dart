class Autor {
  final int? id;
  final String nome;
  final DateTime? dataNascimento;
  final String? cidadeNascimento;
  final String? paisNascimento;

  Autor({
    this.id,
    required this.nome,
    this.dataNascimento,
    this.cidadeNascimento,
    this.paisNascimento,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nome': nome,
      'data_nascimento': dataNascimento?.toIso8601String().substring(0, 10),
      'cidade_nascimento': cidadeNascimento,
      'pais_nascimento': paisNascimento,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Autor.fromMap(Map<String, dynamic> map) {
    return Autor(
      id: map['id'],
      nome: map['nome'],
      dataNascimento: map['data_nascimento'] != null
          ? DateTime.tryParse(map['data_nascimento'])
          : null,
      cidadeNascimento: map['cidade_nascimento'],
      paisNascimento: map['pais_nascimento'],
    );
  }
}
