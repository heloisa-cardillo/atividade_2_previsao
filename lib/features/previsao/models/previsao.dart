class PrevisaoDia {
  final DateTime? data;
  final String sigla;
  final int? minima;
  final int? maxima;
  final double? iuv;

  const PrevisaoDia({
    required this.data,
    required this.sigla,
    required this.minima,
    required this.maxima,
    required this.iuv,
  });
}

class Previsao {
  final String nomeCidade;
  final String uf;
  final DateTime? atualizacao;
  final List<PrevisaoDia> dias;

  const Previsao({
    required this.nomeCidade,
    required this.uf,
    required this.atualizacao,
    required this.dias,
  });

  bool get vazia => dias.isEmpty;
}
