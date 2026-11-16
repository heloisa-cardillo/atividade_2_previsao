String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');

const List<String> _diasSemana = [
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
  'Domingo',
];

String formatarData(DateTime? data) {
  if (data == null) return 'Data indisponível';
  return '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year}';
}

String formatarDiaMes(DateTime? data) {
  if (data == null) return '--/--';
  return '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}';
}

String formatarDiaSemana(DateTime? data) {
  if (data == null) return 'Dia indisponível';
  return _diasSemana[data.weekday - 1];
}

String formatarDataHora(DateTime instante) {
  final local = instante.toLocal();
  return '${formatarData(local)} às '
      '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
}

String formatarTemperatura(int? graus) {
  if (graus == null) return '--';
  return '$graus °C';
}

String formatarIuv(double? iuv) {
  if (iuv == null) return '';
  final texto = iuv == iuv.roundToDouble()
      ? iuv.toStringAsFixed(0)
      : iuv.toStringAsFixed(1).replaceAll('.', ',');
  return 'UV $texto · ${classificarIuv(iuv)}';
}

String classificarIuv(double iuv) {
  if (iuv < 3) return 'Baixo';
  if (iuv < 6) return 'Moderado';
  if (iuv < 8) return 'Alto';
  if (iuv < 11) return 'Muito alto';
  return 'Extremo';
}