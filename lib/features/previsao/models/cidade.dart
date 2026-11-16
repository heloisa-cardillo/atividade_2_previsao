class Cidade {
  final int id;
  final String nome;
  final String uf;

  const Cidade({required this.id, required this.nome, required this.uf});

  String get nomeCompleto => '$nome - $uf';

  Map<String, Object?> paraMapa() {
    return {'id': id, 'nome': nome, 'uf': uf};
  }

  factory Cidade.deMapa(Map<String, Object?> mapa) {
    return Cidade(
      id: mapa['id'] as int,
      nome: mapa['nome'] as String,
      uf: mapa['uf'] as String,
    );
  }
}
