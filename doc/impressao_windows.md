# Impressão de etiquetas no Windows
Base 11c8648. O aplicativo mantém as telas A4/Carta no driver Windows. Para USB com a biblioteca local, instale a fila no Windows. USB direto só aparece quando a biblioteca exporta piUsb e TUsbPrinterPortArray.

No primeiro passo selecione a saída e confirme o método do rolo. Lâminas, bolsas de sangue, transporte biológico e patrimônio exigem ribbon. A pulseira usa confirmação separada. A seleção é manual. Os perfis de bobina térmica aceitam 55, 58 ou 80 mm. As variantes compartilhadas usam a medida da bobina. Modelos personalizados mais largos são bloqueados. O tamanho ZPL aceita 203, 300 ou 600 dpi. A tipografia e os códigos do driver direto ainda usam pontos fixos. Confira o desenho em bancada antes de emitir o lote.

Em bancada use dados fictícios. Verifique uma unidade antes de enviar um lote de três. Confira leitura dos códigos, largura útil, orientação, avanço, sensor e corte. O envio direto gera texto e barras e pode diferir da prévia gráfica. Confira a fila antes de repetir um lote interrompido. O teste automatizado não confirma a saída física.

## Testes
Mantenha CHATGPT e Etiquetas lado a lado. Na raiz do projeto, execute os comandos abaixo com Python, FPC e Lazarus disponíveis. O script extrai as funções da revisão atual e gera um programa isolado, sem acesso a impressoras.

    python tests/verificar_impressao.py
    fpc "-Fu../CHATGPT/pacote/AI Output" verificar.pas
    .\verificar.exe
    lazbuild tests/testar_inicio.lpi
    .\tests\testar_inicio.exe

A suíte de interface usa a DLL SQLite Win64 em src e cria um banco de teste em tests/output. Confira a última linha de tests/output/verificacao.txt.

## Gerenciador setorial
No primeiro passo é possível definir o número inicial. Use {SEQ} em campos de texto ou código para incrementar a cada etiqueta. O intervalo de reimpressão mantém os números do lote original enquanto os dados e a ordem forem os mesmos. O histórico informa horário, intervalo, protocolo e resultado de envio, sem copiar dados das etiquetas. Exportação XLSX no passo 1. Os arquivos impressoras.ini e lotes.csv ficam em GetAppConfigDir(False).

Ao clicar em imprimir, escolha o intervalo. Primeiro teste com 1 a 1. Para o Windows, use ajustes em décimos de milímetro. Se a impressão ficar 1 mm para a direita, aplique -10 em X. O perfil fica associado à descrição do destino e protocolo. A estimativa de consumo usa o lote inteiro, altura e margem, sem desperdícios. Uma pausa de 10 envia dez unidades por trabalho e solicita confirmação antes do bloco seguinte. Interromper não cancela o que o driver já aceitou. Com foto, selecione o Windows e zere a calibração no aplicativo. O relatório fotográfico usa o ajuste do driver.

## Planilhas e provedores
Nos cadastros com importação compartilhada, use uma folha XLSX simples com o cabeçalho completo do modelo CSV na mesma ordem. Use texto para códigos, datas e zeros iniciais. Números são importados pelo valor armazenado, sem formatação. Não use fórmulas, erros ou quebras de linha. O leitor trata sheet1.xml e limita a 50 mil registros e 16 MB de XML por parte.

Em Configuração > IA de Imagem > Catálogo de provedores consulte modelos de texto, imagem, som e vídeo. Apenas imagem tem configuração operacional nessa tela. O botão de validação confere campos localmente. As chaves ficam separadas durante a edição e só o provedor selecionado é persistido no formato de configuração existente. No Windows, ao salvar, o programa protege a chave pela DPAPI no contexto do usuário. Arquivos antigos com chave em texto são lidos para migração. Não distribua arquivos de configuração, cópias antigas nem pastas de fila. O botão Testar conexão faz uma consulta GET de diagnóstico. Para serviço local ou compatível o teste não envia a chave. Serviços externos usam endereços fixos, sem redirecionamentos. Uma resposta do serviço não garante acesso a um modelo ou saldo. Nenhuma conta externa foi usada nos testes de integração.

## Limites
Os controles de lote se aplicam ao assistente setorial. O diagnóstico do Windows depende das informações do driver. Mídia e ribbon exigem confirmação do operador. Não há leitura direta dos sensores pela porta serial ou rede. O relatório de prévia e o envio direto usam renderizadores distintos. A validação final exige impressão física. Nenhum instalador é substituído pelo pacote.

## Recuperação no Windows

O passo 1 oferece Diagnosticar impressora e Lotes pendentes / retomar. Escolha a mesma fila, modelo, método, protocolo, tamanho e tipo de mídia da tentativa anterior. O aplicativo guarda o intervalo solicitado, o conteúdo, os caminhos das fotos e a calibração na pasta fila do perfil, protegidos pela DPAPI. As fotos externas precisam continuar disponíveis e sem alterações. O registro local é apagado quando todos os blocos são enviados. Aceitação pelo spooler não confirma a saída em papel.

Em cada bloco o aplicativo registra a intenção de envio e atualiza o próximo índice após o retorno. Se houver interrupção entre esses dois momentos, confira o que já saiu antes de reenviar ou marcar o bloco como enviado. Em caso de saída parcial, cancele e recrie o intervalo remanescente com os dados originais. Descartar pendência apaga somente a cópia local. Nenhuma rotina remove trabalhos do Windows ou reinicia o spooler.

## Testes adicionais

Com diretório work criado na raiz do projeto, execute os testes no Windows com FPC disponível.

    fpc -Fusrc -FUwork -FEwork tests/testar_fila.lpr
    .\work\testar_fila.exe
    fpc -Fusrc "-Fu../CHATGPT/pacote/AI Image" -FUwork -FEwork tests/testar_conexao.lpr
    .\work\testar_conexao.exe

O teste de fila usa dados sintéticos. O teste de rotas sem argumentos não acessa a rede. Para o teste adicional de loopback, execute python tests/servidor_ia_teste.py em um ambiente com comunicação local habilitada.
