# Histórico de versões — Etiquetas

## 0142 - 31/12/2026

- Pagamento Pix estático com valor fixo ou livre e Pix Copia e Cola editável para POS-58, POS-80 e ribbon.
- QR Codes de Wi-Fi, WhatsApp, vCard e avaliação sem listagem. Manuais e vídeos usam os dados do editor.
- Ferramentas > Configurar IA e geração de imagens nos seletores de arquivo.
- Certificados exclusivos A4 com leitura do lote do banco, seleção e impressão página a página.

Instalador: `bin/setup_etiquetas_0142.exe` (1.42.0.0).

## 0141 - 30/12/2026

Instalador: `bin/setup_etiquetas_0141.exe`.

- **Versão 0141 (1.41.0.0):** atualizada em `src/main.pas`, `src/etiquetas.lpi` e
  `install/win/etiqueta.iss`, com recompilação em `bin/etiquetas.exe` e geração do
  instalador `bin/setup_etiquetas_0141.exe`.

## 0140 — 17/12/2026

Instalador: `bin/setup_etiquetas_0140.exe`.

- **Versão 0140 (1.40.0.0):** atualizada em `src/main.pas`, `src/etiquetas.lpi` e
  `install/win/etiqueta.iss`, com geração do instalador `bin/setup_etiquetas_0140.exe`.

## 0139 — 17/12/2026

Instalador: `bin/setup_etiquetas_0139.exe`.

- **Versão 0139 (1.39.0.0):** atualizada em `src/main.pas`, `src/etiquetas.lpi` e
  `install/win/etiqueta.iss`.
- **Impressão USB direta (ESC/POS):** no Passo 1 da emissão, a conexão ganhou a
  opção **USB**, que lista as portas USB de impressão (USB001, USB002...) e envia
  os comandos direto para a impressora, sem driver do Windows. É o caminho das
  térmicas chinesas de 58 e 80 mm.
- **Portas seriais separadas das USB:** a conexão **Serial (porta COM)** lista só
  as portas COM presentes no computador. O botão **Atualizar** procura as portas
  de novo. Uma porta USB digitada no campo serial leva para a conexão USB.
- **Imprimir Gráfico (Windows):** o papel do driver é ajustado ao tamanho exato da
  etiqueta, uma etiqueta por página, com aviso quando o driver recusa o tamanho.
- **Compilação:** o projeto passa a compilar com o FortesReport CE atual, em que
  `ScreenPPI` vem da unit `RLUtils`.

## 0133 — 12/12/2026

Instalador: `bin/setup_etiquetas_0133.exe`.

- **Versão 0133 (1.33.0.0):** atualizada em `src/main.pas`, `src/etiquetas.lpi` e
  `install/win/etiqueta.iss`.
- **Instalador (`install/win/etiqueta.iss`):** removida a tela duplicada de seleção
  de idioma do aplicativo/banco de dados, utilizando diretamente o idioma escolhido
  na tela inicial do instalador para configurar o idioma do Etiquetas e o banco
  SQLite correspondente.

## 0132 — 04/12/2026

Instalador: `bin/setup_etiquetas_0132.exe`.

- **Versão 0132 (1.32.0.0):** atualizada em `src/main.pas`, `src/etiquetas.lpi` e
  `install/win/etiqueta.iss`.

- **Gerador de Recibos A4 — aba "3. Dados do Modelo (CRUD)" (`src/notarecibo.pas`):**
  - Layout no padrão de CRUD: barra de ferramentas (Novo, Salvar, Cancelar, Excluir,
    Duplicar | Imprimir Marcados, Imprimir Todos | Exportar CSV, Importar CSV,
    Limpar Modelo), lista com pesquisa à esquerda, formulário com cabeçalho
    ("Novo registro" / "Editando registro #N") e botões Salvar/Cancelar à direita,
    barra de status com total de registros, marcados e atalhos
    (Ctrl+N, Ctrl+S, Ctrl+D, Esc, Del, Espaço). Screenshot: `img/screens/recibos-crud.png`.
  - Controle de alterações: Salvar/Cancelar só ficam ativos quando há alteração e o
    programa pergunta antes de descartar edições não salvas. Depois de salvar, o
    registro salvo continua selecionado. Excluir/alterar só atuam no modelo atual.
  - **Impressão seletiva:** coluna de caixas de marcação na lista (clique no
    cabeçalho marca/desmarca todos) e botões Marcar todos / Desmarcar todos.
    "Imprimir Marcados (N)" imprime só os escolhidos, mesmo os ocultos pela pesquisa.
  - **Exportar CSV:** grava os registros do modelo (UTF-8 com BOM, separador `;`,
    cabeçalho com os rótulos), com confirmação; ao final pergunta se deve limpar
    os registros do modelo (padrão: Não).
  - **Importar CSV:** detecta `;`, `,` ou TAB, aceita campos entre aspas (inclusive
    com quebra de linha), arquivos UTF-8 ou ANSI, cabeçalho por rótulo ou
    `colunaNN` (sem cabeçalho, por posição). Após confirmação, **apaga somente os
    registros do modelo atual** e importa em uma transação (em caso de erro nada é
    alterado). Os registros dos outros modelos são mantidos.
- **Novos modelos A4 nos 10 bancos de idioma (`db/etiqueta*.db`):** Certificado de
  Conclusão de Curso, Convite de Casamento, Convite de Evento, Crachá de Evento,
  Vale-Presente, Carta de Recomendação, Diploma de Menção Honrosa e Ficha de
  Cadastro de Cliente, traduzidos (nome, texto, rótulos e exemplo) em pt, en, es,
  ru, ar, fr, de, hi, zh e ja. Fonte: `tools/modelos_extras.py`; aplicados com
  `tools/adicionar_modelos_extras.py` e incluídos em `tools/gerar_bancos_idiomas.py`.
- **Botão "Adicionar Modelos Padrão" (aba 0. Modelos):** copia para o banco do
  usuário (já instalado em `C:\db`) os modelos do idioma atual que ainda não
  existem, sem alterar os modelos e registros existentes.
- **Traduções (`tools/lang_recibos.py`, `lang/*.lang`):** todos os textos novos da tela
  traduzidos nos 10 idiomas.

## 0131 — 03/12/2026

Instalador: `bin/setup_etiquetas_0131.exe`.

- **Menu Ajuda e tela "Sobre nós" (`src/sobre.pas`, `src/main.pas`):** adicionado
  menu suspenso **Ajuda → Sobre nós...** exibindo os dados do autor
  (**Marcelo Maurin Martins**), e-mail, WhatsApp, versão atual e direitos
  reservados, com links clicáveis, botão de cópia de contato e tradução nos 10
  idiomas (`tools/gerar_lang_files.py`, `lang/*.lang`).
- **Versão 0131 (1.31.0.0):** atualizada em `src/main.pas`, `src/etiquetas.lpi` e
  `install/win/etiqueta.iss`.

## 0130 — 02/12/2026

Instalador: `bin/setup_etiquetas_0130.exe`.

- **Controle de idioma no instalador (`install/win/etiqueta.iss`):** habilitada a
  seleção explícita de idioma na abertura do instalador (`ShowLanguageDialog=yes`
  e detecção por `uilanguage`) com mensagens e componentes localizados em **10 idiomas**:
  Português (Brasil), Inglês, Espanhol, Russo, Árabe, Francês, Alemão, Hindi
  (arquivo personalizado `install/win/Languages/Hindi.isl`), Chinês Simplificado
  e Japonês. Grava o idioma selecionado em `idioma.cfg` e no Registro do Windows.
- **Idioma no aplicativo (`src/uIdioma.pas`, `lang/*.lang`):** adicionada barra de
  seleção de idioma diretamente na tela principal (`src/main.pas`) e no menu
  `Configurações -> Idioma` (além da tela de Preferências `src/config.pas`),
  traduzindo a interface de início (`src/inicio.pas`), menus, formulários,
  assistentes, calendário A4, gerador de recibos/modelos e cadastros nos 10 idiomas.
- **Versões do banco SQLite por idioma (`db/etiqueta_<idioma>.db`):** geradas 10
  versões localizadas do banco (`etiqueta_pt.db`, `etiqueta_en.db`, `etiqueta_es.db`,
  `etiqueta_ru.db`, `etiqueta_ar.db`, `etiqueta_fr.db`, `etiqueta_de.db`,
  `etiqueta_hi.db`, `etiqueta_zh.db`, `etiqueta_ja.db`) via
  `tools/gerar_bancos_idiomas.py`, com modelos HTML (`nota`), dados de exemplo
  (`nota_dados`) e eventos do calendário (`calendario_eventos`) traduzidos. Ao
  trocar o idioma na tela principal, o aplicativo alterna automaticamente para o
  banco padrão correspondente quando em uso.
- **Correção de compatibilidade x64 (`src/dmbase.pas` e `install/win/etiqueta.iss`):**
  validação da arquitetura PE (32/64 bits) ao resolver `sqlite3.dll` (evitando
  erro de SO 193 ao migrar de instalações 32 bits) e empacotamento alinhado da
  DLL 64 bits na raiz da instalação.
- **Versão 0130 (1.30.0.0):** atualizada em `src/main.pas`, `src/etiquetas.lpi` e
  no instalador `bin/setup_etiquetas_0130.exe`.
- **Configurações de Porta Serial e IA de Imagem (`src/config.pas`, `src/setmain.pas`):**
  listagem de portas seriais em `TComboBox` via `TAIListSerialDevices` (com
  botão Atualizar e entrada manual) e nova aba **IA de Imagem** seguindo o
  padrão do pacote `CHATGPT` (`GetAIImageProviders`,
  `GetAIImageModelsForProvider`, seleção ou digitação livre de modelo,
  URL/Endpoint configurável, token e validação com `TAIUnifiedImage`).

## 0123 — 19/11/2026

Instalador: `bin/setup_etiquetas_0123.exe`.

- Nova compilação e empacotamento da versão 0123 (1.23.0.0), incluindo todas as
  funcionalidades e recursos da versão 0122.

## 0122 — 19/11/2026

Instalador: `bin/setup_etiquetas_0122.exe`.

### Novidades

- **Menu Cadastros e gerenciador de tabelas.** Um único menu reúne todas as
  tabelas de apoio das etiquetas, agrupadas por segmento (varejo, laboratório,
  hospital, logística, crachás, atendimento, QR Code/PIX, clássicos). O
  gerenciador mostra quantos registros cada tabela tem e permite abrir os
  registros, importar e exportar CSV.
- **Gerenciar registros (CRUD).** Lista com pesquisa, edição lateral,
  atalhos de teclado (Ctrl+N, Ctrl+S, Del, Ctrl+F, Esc) e o menu **Mais ▾**
  com importação/exportação CSV e limpeza da tabela.
- **Protocolo de comunicação no Passo 1 do assistente.** A saída de impressão
  começa pelo protocolo (ZPL, EPL, ESC/POS, Padrão Windows etc.) e mostra só
  os campos da conexão escolhida: serial (porta e velocidade), rede (host e
  porta) ou a **impressora do Windows por nome** (TAIPOSPrinter).
- **Início em coluna.** Os tipos de impressora ficam numa coluna à esquerda e
  os modelos ocupam o painel principal, com busca e filtro por finalidade.
- **QR Code com imagem de topo e imagem de fundo.**
  - O antigo "Fundo ilustrado" passa a se chamar **Imagem de topo** (ilustração
    acima do título), com a opção **Nenhuma**.
  - Novo campo **Imagem de fundo**, que cobre a etiqueta inteira sem distorcer:
    nove fundos padrão (Saúde, Logística, Empresa, Teatro, Educação,
    Alimentação, Tecnologia, Eventos e Neutro) ou **Escolher imagem...** para
    usar um PNG/JPG/BMP próprio.
  - O QR Code é sempre desenhado sobre um quadro branco com margem (zona de
    silêncio), para continuar legível sobre qualquer fundo.
  - O fundo aparece na prévia, no **Salvar imagem PNG** e na impressão
    (inclusive no Cartaz A4) e fica salvo com o registro.
- **Impressão do QR Code como relatório do Windows** (FortesReport): uma página
  por etiqueta, com pré-visualização e escolha da impressora instalada.

### Banco de dados

- Nova coluna `imagem_fundo` no fim da tabela `etq_qr_midia`. Bancos criados
  por versões anteriores recebem a coluna automaticamente ao abrir o programa;
  os registros existentes ficam com fundo branco.

### Instalador

- Inclui `background\fundos\*.png` (fundos padrão do QR Code).
- Versão 0122 (1.22) no executável e no instalador.

### Ferramentas e testes

- `tools/gerar_fundos.py` gera os nove fundos (1063 × 1417 px, 90 × 120 mm a
  300 dpi) com Pillow: `python tools\gerar_fundos.py background\fundos`.
- `tests/testar_inicio.lpr` cobre os fundos, a migração do banco e captura as
  telas usadas na documentação; `tests/verificar_qr.py` decodifica todos os QR
  gerados.

## 0121 — 18/11/2026

- Criação automática do banco local em `C:\db\`, CRUD e ferramentas CSV por
  finalidade, modelo Mercado Livre 150 × 100 mm, exclusividade por tipo de
  impressora e assistente de impressão em 3 etapas.

## 0120 — 14/11/2026

- Início visual com cartões, editor de QR Code para manuais e vídeos e
  importação de etiquetas do Mercado Livre.
