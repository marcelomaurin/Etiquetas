# Etiquetas 0142

## Windows x64

Compile src/etiquetas.lpi com Lazarus e execute ISCC install/win/etiqueta.iss com Inno Setup 7. Disponibilize a biblioteca SQLite de 64 bits em src/libs/sqlite/win64/sqlite3.dll antes do empacotamento. O instalador preserva bancos locais existentes em C:\db.

## Debian e Ubuntu com GTK2

Execute como usuário comum em uma pasta gravável com Python 3.9 ou superior. Consulte a arquitetura com `dpkg --print-architecture`. Use apenas o pacote correspondente.

```sh
python3 etiquetas_0142_linux_amd64.pyz
python3 etiquetas_0142_linux_arm64.pyz
python3 etiquetas_0142_linux_armhf.pyz
```

O instalador pede autorização pelo sudo para instalar os pré-requisitos via apt e, depois da compilação, o pacote local. Requer acesso aos repositórios da distribuição e espaço para o Lazarus e o Free Pascal. A compilação usa um perfil temporário do Lazarus. O arquivo .deb fica no diretório atual. Inicie pelo menu de aplicativos ou com `etiquetas`. Para desinstalar use `sudo apt remove etiquetas`.

A opção `--check` verifica a integridade interna sem executar a compilação. A opção `--deb` exige que as dependências já estejam instaladas e apenas gera o pacote. A fila persistente protegida e a consulta ao spooler do Windows são específicas do Windows.

## Gerar os instaladores de fontes

Use uma cópia limpa do projeto com os bancos de exemplo versionados. Forneça os caminhos das bibliotecas locais e execute na pasta de saída.

```sh
python3 /caminho/Etiquetas/install/linux/gerar.py --chatgpt /caminho/CHATGPT --fortes /caminho/fortesreport-ce --lnet /caminho/lnet --zeosdbo /caminho/zeosdbo --barcodes /caminho/LazBarcodes
```

## QR Codes

Em **Manuais e vídeos**, preencha os campos e use a prévia para imprimir ou salve um PNG. Nenhum dos oito itens usa a lista de registros. No Wi-Fi, o código contém a senha. Compartilhe apenas com pessoas autorizadas. No WhatsApp, use DDD para números brasileiros e prefixo + com DDI para outros países. Marque a opção vCard para criar um contato. Em Avaliação, use a URL completa do site.

Em **Pix - pagamento**, informe chave, valor, nome e cidade. A opção de lembrar nome e cidade grava somente esses dois campos em recebedor-pix.ini no perfil do usuário. Para deixar a quantia a cargo do pagador, marque **Cliente digita o valor**. Outra opção é colar o Pix Copia e Cola e clicar em **Gerar QR Code**. O editor aceita Pix estático de pagamento em reais com uma chave, sem adicionais ou saque. Ao mudar os campos, confira o novo código antes de imprimir. O código gerado pelo formulário usa txid ***. A leitura do QR não confirma o crédito.

Selecione a impressora e o papel correspondente no driver. A POS-58 também tem saída direta USB no Windows para o dispositivo compatível. O modelo de venda da POS-58 continua exigindo preço.

[Manual de Padrões para Iniciação do Pix, Banco Central](https://www.bcb.gov.br/content/estabilidadefinanceira/pix/Regulamento_Pix/II_ManualdePadroesparaIniciacaodoPix.pdf)

## Imagens por IA

Abra Ferramentas > Configurar IA e selecione o provedor de imagens, o modelo e o endereço. Informe a chave apenas se o serviço exigir. As sugestões de modelo dependem da conta ou do servidor instalado. Para LocalAI e vLLM-Omni, ajuste o nome do modelo carregado, o endereço e a porta. No Windows, os perfis compatíveis esperam uma imagem em data[0].b64_json. Os demais adaptadores da biblioteca CHATGPT podem exigir as bibliotecas TLS compatíveis com o Free Pascal instalado.

No seletor de foto, imagem, fundo ou logo, abra um arquivo ou descreva a imagem e clique em Criar imagem por IA. O provedor recebe a descrição e pode cobrar pela solicitação. Confira a prévia antes de clicar em Usar imagem. O arquivo PNG é salvo no perfil do usuário em imagens-ia.

## Certificados

Selecione folhas A4 e abra Certificado Personalizado A4. Na etapa 2, cadastre ou importe os participantes e marque os desejados. O atalho Imprimir lote do banco (A4) abre a etapa 3. Confira a prévia antes de imprimir. A configuração inicial usa somente as frentes marcadas. Também é possível imprimir apenas versos, intercalar ou separar frente e verso. Configure papel A4 no driver da impressora.

## Compilação Windows

Mantenha os projetos Etiquetas e CHATGPT lado a lado e instale os pacotes do Lazarus indicados no projeto. Execute `lazbuild --build-all --no-write-project src/etiquetas.lpi` e `ISCC install/win/etiqueta.iss`. A saída do Inno Setup é bin/setup_etiquetas_0142.exe.
