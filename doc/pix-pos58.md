# Pix com preço do produto na POS-58

Abra Térmica 55 / 58 mm e selecione Pix com valor do produto. Escolha um item salvo em Preço Rápido ou digite produto e preço. O item cadastrado fornece o preço de venda e ignora o campo promocional. Volte a abrir a tela para atualizar o catálogo após uma alteração de preço.

Informe a chave Pix, o nome do recebedor e a cidade. A chave deve estar ativa e cadastrada na instituição do recebedor. A validação de formato local não consulta o DICT. O nome confirmado pelo banco prevalece sobre o texto impresso. Prefira chave aleatória se a etiqueta ficar exposta ao público.

O botão Gerar QR Code monta um BR Code estático com moeda 986, preço positivo obrigatório no campo 54 e CRC16. O identificador opcional admite até 25 letras e números. Sem ele o campo 62-05 contém três asteriscos. O QR pode ser reutilizado. Verifique cada recebimento no extrato. Para conciliação automática ou vencimento use uma integração com o banco.

Confira o valor e o destinatário antes de imprimir. No Windows, escolha o driver configurado com bobina de 58 mm ou a saída USB direta da POS-58 0416:5011 quando for a única impressora USB conectada. O raster ESC/POS usa 384 pontos. No Linux use o driver. Ao mudar o preço, substitua as etiquetas antigas.

Referência do Banco Central – [Manual de Padrões para Iniciação do Pix, seção 2.6](https://www.bcb.gov.br/content/estabilidadefinanceira/pix/Regulamento_Pix/II_ManualdePadroesparaIniciacaodoPix.pdf).

O projeto tests/testar_pix58.lpi usa SQLite em memória e uma chave fictícia do manual. Gera teste58.bin no diretório do teste sem enviar dados à impressora.
