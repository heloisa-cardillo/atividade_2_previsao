<img src="assets/icons/previsao.png" width="80" alt="Logo do app">

# Previsão do Tempo

Atividade 2 da disciplina Programação para Dispositivos Móveis I (Prof. Arley, FATEC).

App Flutter para Android que pesquisa cidades brasileiras no CPTEC/INPE, mostra a previsão dos próximos 4 dias e um gráfico com as temperaturas mínima e máxima. A última previsão de cada cidade fica salva no celular e aparece quando não há internet.

<details>
<summary><strong>Telas e funcionalidades</strong></summary>

<br>

**Busca**

- Campo para digitar o nome da cidade (pelo menos 3 letras), com pesquisa no serviço de localidades do CPTEC/INPE.
- Resultados com o nome da cidade e a sigla do estado.
- O código usado para buscar a previsão é o identificador devolvido pelo próprio CPTEC.
- Lista das últimas 10 cidades consultadas, com opção de remover cada uma.
- Aviso quando nenhuma cidade é encontrada.

**Previsão**

- Todos os dias devolvidos pelo serviço de previsão de 4 dias.
- Para cada dia: data, mínima e máxima em °C, descrição do tempo, ícone da condição e índice UV quando disponível.
- Índice UV com selo colorido (baixo, moderado, alto, muito alto e extremo).
- Data de atualização informada pelo CPTEC.
- Botão de atualizar no topo e atualização ao puxar a tela para baixo.
- Siglas do CPTEC (como `ps`, `pn` e `pnt`) convertidas em texto, conforme a documentação oficial.

**Gráfico**

- Linhas de máxima e mínima dos dias da previsão, com legenda.
- Valor de cada ponto ao tocar nele.
- Tabela com a mínima e a máxima de cada dia.

Todas as telas identificam o CPTEC/INPE como fonte dos dados.

</details>

<details>
<summary><strong>Capturas de tela</strong></summary>

<br>

| Ícone | Início | Busca | Nenhuma cidade |
| :---: | :---: | :---: | :---: |
| <img src="assets/media/prints/icone.jpg" width="180"> | <img src="assets/media/prints/inicio.jpg" width="180"> | <img src="assets/media/prints/busca.jpg" width="180"> | <img src="assets/media/prints/nenhuma_cidade.jpg" width="180"> |

| Previsão (São José dos Campos) | Previsão (São Paulo) | Gráfico | Sem internet |
| :---: | :---: | :---: | :---: |
| <img src="assets/media/prints/previsao.jpg" width="180"> | <img src="assets/media/prints/previsao_sao_paulo.jpg" width="180"> | <img src="assets/media/prints/grafico.jpg" width="180"> | <img src="assets/media/prints/offline.jpg" width="180"> |

</details>

<details>
<summary><strong>Tratamento de erros</strong></summary>

<br>

- Indicador de carregamento durante as consultas, com os botões travados para evitar clique duplo.
- Falha de conexão, serviço fora do ar (resposta diferente de 200 ou demora de mais de 15 segundos) e XML inválido viram mensagens em português.
- Se a atualização falhar e houver previsão salva, ela aparece com um aviso amarelo informando quando foi salva.
- Mensagem própria quando o CPTEC não tem previsão para a cidade.
- Campos ausentes no XML (data, temperaturas, sigla ou UV) aparecem como "--" ou "Não definido", sem fechar o app.

</details>

<details>
<summary><strong>Persistência local</strong></summary>

<br>

Banco SQLite `previsao.db`, com duas tabelas:

**cidades_recentes**

| Coluna | Tipo | Observação |
| --- | --- | --- |
| id | INTEGER | Chave primária, código do CPTEC |
| nome | TEXT | Obrigatória |
| uf | TEXT | Obrigatória |
| consultada_em | TEXT | Obrigatória, UTC em ISO 8601 |

**previsoes**

| Coluna | Tipo | Observação |
| --- | --- | --- |
| cidade_id | INTEGER | Chave primária, código do CPTEC |
| xml | TEXT | Obrigatória, resposta completa do CPTEC |
| salva_em | TEXT | Obrigatória, UTC em ISO 8601 |

Cada cidade aberta é gravada (ou tem a data atualizada) em `cidades_recentes`, e a lista mostra as 10 mais recentes. Toda previsão baixada com sucesso substitui a anterior da mesma cidade em `previsoes`. O XML é guardado inteiro e lido de novo pelo mesmo código que lê a resposta do serviço, então a previsão salva aparece igual à original.

</details>

<details>
<summary><strong>Bibliotecas utilizadas</strong></summary>

<br>

| Biblioteca | Uso |
| --- | --- |
| `http` 1.6.0 | Requisições ao CPTEC/INPE |
| `xml` 7.1.0 | Leitura das respostas em XML |
| `sqflite` 2.4.6 | Banco SQLite local |
| `path` 1.9.1 | Caminho do arquivo do banco |
| `fl_chart` 1.3.1 | Gráfico de temperaturas |
| `flutter_localizations` | Textos do Flutter em português |

Fonte Plus Jakarta Sans (licença OFL) e ícones [Lucide](https://lucide.dev) (licença ISC).

O CPTEC usa endereço `http://`, por isso o `AndroidManifest.xml` tem a permissão `INTERNET` e `android:usesCleartextTraffic="true"`.

</details>

<details>
<summary><strong>Estrutura</strong></summary>

<br>

```
assets/
├── fonts/
├── icons/
└── media/
    └── prints/
lib/
├── main.dart
├── app.dart
└── features/
    └── previsao/
        ├── models/
        │   ├── cidade.dart
        │   └── previsao.dart
        ├── data/
        │   ├── database/
        │   │   └── banco_previsao.dart
        │   └── repositories/
        │       └── repositorio_previsao.dart
        ├── services/
        │   └── servico_cptec.dart
        ├── utils/
        │   ├── condicoes_tempo.dart
        │   └── formatar_previsao.dart
        └── presentation/
            ├── screens/
            │   ├── tela_busca.dart
            │   ├── tela_previsao.dart
            │   └── tela_grafico.dart
            └── widgets/
                ├── item_cidade.dart
                ├── cartao_dia.dart
                └── grafico_temperaturas.dart
```

</details>

<details>
<summary><strong>Como executar</strong></summary>

<br>

Requisitos: Flutter instalado e um celular Android com depuração USB ativada.

No PowerShell, dentro da pasta do projeto:

```powershell
flutter pub get
flutter devices
flutter run
```

</details>

<br>

Autora: Heloisa Cardillo Lima