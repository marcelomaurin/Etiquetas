# Etiquetas 0.41

## Windows x64

Compile src/etiquetas.lpi com Lazarus e execute ISCC install/win/etiqueta.iss com Inno Setup 7. Disponibilize a biblioteca SQLite de 64 bits em src/libs/sqlite/win64/sqlite3.dll antes do empacotamento. O instalador preserva bancos locais existentes em C:\db.

## Debian e Ubuntu com GTK2

Execute como usuário comum em uma pasta gravável com Python 3.9 ou superior. Consulte a arquitetura com `dpkg --print-architecture`. Use apenas o pacote correspondente.

```sh
python3 etiquetas_0.41_linux_amd64.pyz
python3 etiquetas_0.41_linux_arm64.pyz
python3 etiquetas_0.41_linux_armhf.pyz
```

O instalador pede autorização pelo sudo para instalar os pré-requisitos via apt e, depois da compilação, o pacote local. Requer acesso aos repositórios da distribuição e espaço para o Lazarus e o Free Pascal. A compilação usa um perfil temporário do Lazarus. O arquivo .deb fica no diretório atual. Inicie pelo menu de aplicativos ou com `etiquetas`. Para desinstalar use `sudo apt remove etiquetas`.

A opção `--check` verifica a integridade interna sem executar a compilação. A opção `--deb` exige que as dependências já estejam instaladas e apenas gera o pacote. A fila persistente protegida e a consulta ao spooler do Windows são específicas do Windows.

## Gerar os instaladores de fontes

Use uma cópia limpa do projeto com os bancos de exemplo versionados. Forneça os caminhos das bibliotecas locais e execute na pasta de saída.

```sh
python3 /caminho/Etiquetas/install/linux/gerar.py --chatgpt /caminho/CHATGPT --fortes /caminho/fortesreport-ce --lnet /caminho/lnet --zeosdbo /caminho/zeosdbo --barcodes /caminho/LazBarcodes
```
