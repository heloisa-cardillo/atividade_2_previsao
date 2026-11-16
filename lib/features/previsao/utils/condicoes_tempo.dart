class CondicaoTempo {
  final String descricao;
  final String icone;

  const CondicaoTempo(this.descricao, this.icone);
}

const String _pasta = 'assets/icons';

const Map<String, CondicaoTempo> _condicoes = {
  'cl': CondicaoTempo('Céu claro', '$_pasta/sol.png'),
  'ps': CondicaoTempo('Predomínio de sol', '$_pasta/sol_nuvem.png'),
  'pn': CondicaoTempo('Parcialmente nublado', '$_pasta/sol_nuvem.png'),
  'vn': CondicaoTempo('Variação de nebulosidade', '$_pasta/sol_nuvem.png'),
  'n': CondicaoTempo('Nublado', '$_pasta/nuvem.png'),
  'e': CondicaoTempo('Encoberto', '$_pasta/nublado.png'),
  'c': CondicaoTempo('Chuva', '$_pasta/chuva.png'),
  'ch': CondicaoTempo('Chuvoso', '$_pasta/chuva.png'),
  'ci': CondicaoTempo('Chuvas isoladas', '$_pasta/chuva.png'),
  'ec': CondicaoTempo('Encoberto com chuvas isoladas', '$_pasta/chuva.png'),
  'cm': CondicaoTempo('Chuva pela manhã', '$_pasta/chuva.png'),
  'ct': CondicaoTempo('Chuva à tarde', '$_pasta/chuva.png'),
  'cn': CondicaoTempo('Chuva à noite', '$_pasta/chuva.png'),
  'pc': CondicaoTempo('Pancadas de chuva', '$_pasta/chuva.png'),
  'pm': CondicaoTempo('Pancadas de chuva pela manhã', '$_pasta/chuva.png'),
  'pt': CondicaoTempo('Pancadas de chuva à tarde', '$_pasta/chuva.png'),
  'pnt': CondicaoTempo('Pancadas de chuva à noite', '$_pasta/chuva.png'),
  'np': CondicaoTempo('Nublado e pancadas de chuva', '$_pasta/chuva.png'),
  'npm': CondicaoTempo('Nublado com pancadas pela manhã', '$_pasta/chuva.png'),
  'npt': CondicaoTempo('Nublado com pancadas à tarde', '$_pasta/chuva.png'),
  'npn': CondicaoTempo('Nublado com pancadas à noite', '$_pasta/chuva.png'),
  'pp': CondicaoTempo(
    'Possibilidade de pancadas de chuva',
    '$_pasta/sol_chuva.png',
  ),
  'ppm': CondicaoTempo(
    'Possibilidade de pancadas de chuva pela manhã',
    '$_pasta/sol_chuva.png',
  ),
  'ppt': CondicaoTempo(
    'Possibilidade de pancadas de chuva à tarde',
    '$_pasta/sol_chuva.png',
  ),
  'ppn': CondicaoTempo(
    'Possibilidade de pancadas de chuva à noite',
    '$_pasta/sol_chuva.png',
  ),
  'psc': CondicaoTempo('Possibilidade de chuva', '$_pasta/sol_chuva.png'),
  'pcm': CondicaoTempo(
    'Possibilidade de chuva pela manhã',
    '$_pasta/sol_chuva.png',
  ),
  'pct': CondicaoTempo(
    'Possibilidade de chuva à tarde',
    '$_pasta/sol_chuva.png',
  ),
  'pcn': CondicaoTempo(
    'Possibilidade de chuva à noite',
    '$_pasta/sol_chuva.png',
  ),
  'npp': CondicaoTempo(
    'Nublado com possibilidade de chuva',
    '$_pasta/sol_chuva.png',
  ),
  'ncm': CondicaoTempo(
    'Nublado com possibilidade de chuva pela manhã',
    '$_pasta/sol_chuva.png',
  ),
  'nct': CondicaoTempo(
    'Nublado com possibilidade de chuva à tarde',
    '$_pasta/sol_chuva.png',
  ),
  'ncn': CondicaoTempo(
    'Nublado com possibilidade de chuva à noite',
    '$_pasta/sol_chuva.png',
  ),
  'cv': CondicaoTempo('Chuvisco', '$_pasta/chuvisco.png'),
  't': CondicaoTempo('Tempestade', '$_pasta/tempestade.png'),
  'in': CondicaoTempo('Instável', '$_pasta/tempestade.png'),
  'nv': CondicaoTempo('Nevoeiro', '$_pasta/nevoeiro.png'),
  'g': CondicaoTempo('Geada', '$_pasta/geada.png'),
  'ne': CondicaoTempo('Neve', '$_pasta/neve.png'),
  'nd': CondicaoTempo('Não definido', '$_pasta/indefinido.png'),
};

CondicaoTempo condicaoDaSigla(String sigla) {
  return _condicoes[sigla.trim().toLowerCase()] ?? _condicoes['nd']!;
}
