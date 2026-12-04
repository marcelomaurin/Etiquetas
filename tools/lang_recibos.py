# -*- coding: utf-8 -*-
"""
Traduções da tela "Gerador de Recibos A4" (aba Dados do Modelo: CRUD, CSV,
impressão de registros marcados e modelos padrão).

Ordem de cada tupla: (en, es, ru, ar, fr, de, hi, zh, ja)
"""

RECIBOS_TRANSLATIONS = {
    "%d de %d registro(s)": (
        "%d of %d record(s)", "%d de %d registro(s)", "%d из %d записей", "%d من %d سجل",
        "%d sur %d enregistrement(s)", "%d von %d Datensätzen", "%d में से %d रिकॉर्ड", "%d / %d 条记录", "%d / %d 件"),
    "%d registro(s)": (
        "%d record(s)", "%d registro(s)", "Записей: %d", "%d سجل",
        "%d enregistrement(s)", "%d Datensätze", "%d रिकॉर्ड", "%d 条记录", "%d 件"),
    "Editando registro #%d": (
        "Editing record #%d", "Editando registro #%d", "Редактирование записи #%d", "تعديل السجل رقم %d",
        "Modification de l'enregistrement n° %d", "Datensatz #%d bearbeiten", "रिकॉर्ड #%d संपादित किया जा रहा है",
        "正在编辑记录 #%d", "レコード #%d を編集中"),
    "Alterações não salvas — clique em Salvar ou Cancelar": (
        "Unsaved changes — click Save or Cancel", "Cambios sin guardar — haga clic en Guardar o Cancelar",
        "Изменения не сохранены — нажмите «Сохранить» или «Отмена»", "تغييرات غير محفوظة — انقر حفظ أو إلغاء",
        "Modifications non enregistrées — cliquez sur Enregistrer ou Annuler",
        "Ungespeicherte Änderungen — klicken Sie auf Speichern oder Abbrechen",
        "बदलाव सहेजे नहीं गए — सहेजें या रद्द करें पर क्लिक करें", "有未保存的修改 — 请点击保存或取消",
        "未保存の変更があります — 保存またはキャンセルをクリックしてください"),
    "Cadastrado em %s": (
        "Created on %s", "Registrado el %s", "Создано: %s", "تاريخ الإنشاء: %s",
        "Créé le %s", "Erfasst am %s", "%s को दर्ज किया गया", "创建于 %s", "登録日時 %s"),
    "Preencha os campos e clique em Salvar (máx. 255 caracteres por campo)": (
        "Fill in the fields and click Save (max. 255 characters per field)",
        "Complete los campos y haga clic en Guardar (máx. 255 caracteres por campo)",
        "Заполните поля и нажмите «Сохранить» (не более 255 символов в поле)",
        "املأ الحقول وانقر حفظ (255 حرفاً كحد أقصى لكل حقل)",
        "Remplissez les champs et cliquez sur Enregistrer (255 caractères max. par champ)",
        "Felder ausfüllen und auf Speichern klicken (max. 255 Zeichen pro Feld)",
        "फ़ील्ड भरें और सहेजें पर क्लिक करें (प्रति फ़ील्ड अधिकतम 255 अक्षर)",
        "填写字段后点击保存（每个字段最多 255 个字符）",
        "項目を入力して保存をクリックしてください（各項目 最大255文字）"),
    "Defina os rótulos na aba Máscara de Campos.": (
        "Define the labels on the Field Mask tab.", "Defina las etiquetas en la pestaña Máscara de Campos.",
        "Задайте метки на вкладке «Маска полей».", "حدد التسميات في تبويب قناع الحقول.",
        "Définissez les libellés dans l'onglet Masque des champs.", "Legen Sie die Bezeichnungen im Reiter Feldmaske fest.",
        "फ़ील्ड मास्क टैब में लेबल निर्धारित करें।", "请在“字段模板”页签中定义标签。", "「項目マスク」タブでラベルを設定してください。"),
    "Imprimir Marcados (%d)": (
        "Print Selected (%d)", "Imprimir Marcados (%d)", "Печать отмеченных (%d)", "طباعة المحدد (%d)",
        "Imprimer la sélection (%d)", "Markierte drucken (%d)", "चिह्नित प्रिंट करें (%d)", "打印已勾选 (%d)", "選択分を印刷 (%d)"),
    "Imprimir Marcados": (
        "Print Selected", "Imprimir Marcados", "Печать отмеченных", "طباعة المحدد",
        "Imprimer la sélection", "Markierte drucken", "चिह्नित प्रिंट करें", "打印已勾选", "選択分を印刷"),
    "%d marcado(s) para imprimir": (
        "%d selected for printing", "%d marcado(s) para imprimir", "Отмечено для печати: %d", "%d محدد للطباعة",
        "%d sélectionné(s) pour impression", "%d zum Drucken markiert", "%d प्रिंट हेतु चिह्नित", "已勾选 %d 条待打印", "印刷対象 %d 件"),
    "Alterações não salvas": (
        "Unsaved changes", "Cambios sin guardar", "Несохранённые изменения", "تغييرات غير محفوظة",
        "Modifications non enregistrées", "Ungespeicherte Änderungen", "असहेजे बदलाव", "未保存的修改", "未保存の変更"),
    "O registro atual tem alterações que não foram salvas.": (
        "The current record has unsaved changes.", "El registro actual tiene cambios sin guardar.",
        "В текущей записи есть несохранённые изменения.", "السجل الحالي يحتوي على تغييرات غير محفوظة.",
        "L'enregistrement actuel contient des modifications non enregistrées.",
        "Der aktuelle Datensatz enthält ungespeicherte Änderungen.",
        "वर्तमान रिकॉर्ड में बिना सहेजे बदलाव हैं।", "当前记录有未保存的修改。", "現在のレコードに未保存の変更があります。"),
    "Deseja descartar essas alterações?": (
        "Discard these changes?", "¿Desea descartar estos cambios?", "Отменить эти изменения?", "هل تريد تجاهل هذه التغييرات؟",
        "Voulez-vous abandonner ces modifications ?", "Diese Änderungen verwerfen?", "क्या आप ये बदलाव छोड़ना चाहते हैं?",
        "是否放弃这些修改？", "これらの変更を破棄しますか？"),
    "Não há registros para imprimir.": (
        "There are no records to print.", "No hay registros para imprimir.", "Нет записей для печати.", "لا توجد سجلات للطباعة.",
        "Aucun enregistrement à imprimer.", "Keine Datensätze zum Drucken.", "प्रिंट करने के लिए कोई रिकॉर्ड नहीं है।",
        "没有可打印的记录。", "印刷するレコードがありません。"),
    "Os registros marcados não existem mais. Marque novamente na lista.": (
        "The selected records no longer exist. Select them again in the list.",
        "Los registros marcados ya no existen. Márquelos de nuevo en la lista.",
        "Отмеченные записи больше не существуют. Отметьте их в списке заново.",
        "السجلات المحددة لم تعد موجودة. حددها مجدداً في القائمة.",
        "Les enregistrements sélectionnés n'existent plus. Sélectionnez-les à nouveau dans la liste.",
        "Die markierten Datensätze existieren nicht mehr. Bitte in der Liste neu markieren.",
        "चिह्नित रिकॉर्ड अब मौजूद नहीं हैं। सूची में फिर से चिह्नित करें।",
        "已勾选的记录不存在，请在列表中重新勾选。", "選択したレコードは存在しません。一覧で選択し直してください。"),
    "%s (%d marcados)": (
        "%s (%d selected)", "%s (%d marcados)", "%s (отмечено: %d)", "%s (%d محدد)",
        "%s (%d sélectionnés)", "%s (%d markiert)", "%s (%d चिह्नित)", "%s（已勾选 %d 条）", "%s（%d 件選択）"),
    "Selecione ou crie um modelo antes de trabalhar com os registros.": (
        "Select or create a template before working with records.",
        "Seleccione o cree un modelo antes de trabajar con los registros.",
        "Выберите или создайте шаблон, прежде чем работать с записями.",
        "اختر نموذجاً أو أنشئ واحداً قبل العمل على السجلات.",
        "Sélectionnez ou créez un modèle avant de travailler sur les enregistrements.",
        "Wählen oder erstellen Sie eine Vorlage, bevor Sie mit Datensätzen arbeiten.",
        "रिकॉर्ड पर काम करने से पहले कोई मॉडल चुनें या बनाएँ।",
        "请先选择或创建模板，再处理记录。", "レコードを扱う前にテンプレートを選択または作成してください。"),
    "Preencha pelo menos um campo antes de salvar o registro.": (
        "Fill in at least one field before saving the record.", "Complete al menos un campo antes de guardar el registro.",
        "Заполните хотя бы одно поле перед сохранением записи.", "املأ حقلاً واحداً على الأقل قبل حفظ السجل.",
        "Remplissez au moins un champ avant d'enregistrer.", "Füllen Sie vor dem Speichern mindestens ein Feld aus.",
        "रिकॉर्ड सहेजने से पहले कम से कम एक फ़ील्ड भरें।", "保存前请至少填写一个字段。", "保存する前に少なくとも1つの項目を入力してください。"),
    "Selecione na lista o registro que deseja excluir.": (
        "Select the record to delete in the list.", "Seleccione en la lista el registro que desea eliminar.",
        "Выберите в списке запись для удаления.", "اختر من القائمة السجل الذي تريد حذفه.",
        "Sélectionnez dans la liste l'enregistrement à supprimer.", "Wählen Sie in der Liste den zu löschenden Datensatz aus.",
        "सूची में वह रिकॉर्ड चुनें जिसे हटाना है।", "请在列表中选择要删除的记录。", "削除するレコードを一覧から選択してください。"),
    "Excluir o registro #%d?": (
        "Delete record #%d?", "¿Eliminar el registro #%d?", "Удалить запись #%d?", "حذف السجل رقم %d؟",
        "Supprimer l'enregistrement n° %d ?", "Datensatz #%d löschen?", "रिकॉर्ड #%d हटाएँ?", "删除记录 #%d？", "レコード #%d を削除しますか？"),
    "Selecione na lista o registro que deseja duplicar.": (
        "Select the record to duplicate in the list.", "Seleccione en la lista el registro que desea duplicar.",
        "Выберите в списке запись для копирования.", "اختر من القائمة السجل الذي تريد تكراره.",
        "Sélectionnez dans la liste l'enregistrement à dupliquer.", "Wählen Sie in der Liste den zu duplizierenden Datensatz aus.",
        "सूची में वह रिकॉर्ड चुनें जिसकी प्रतिलिपि बनानी है।", "请在列表中选择要复制的记录。", "複製するレコードを一覧から選択してください。"),
    "Cópia do registro #%d — ajuste os campos e clique em Salvar": (
        "Copy of record #%d — adjust the fields and click Save", "Copia del registro #%d — ajuste los campos y haga clic en Guardar",
        "Копия записи #%d — измените поля и нажмите «Сохранить»", "نسخة من السجل رقم %d — عدّل الحقول وانقر حفظ",
        "Copie de l'enregistrement n° %d — ajustez les champs et cliquez sur Enregistrer",
        "Kopie von Datensatz #%d — Felder anpassen und auf Speichern klicken",
        "रिकॉर्ड #%d की प्रतिलिपि — फ़ील्ड बदलें और सहेजें पर क्लिक करें", "记录 #%d 的副本 — 修改字段后点击保存",
        "レコード #%d のコピー — 項目を調整して保存をクリックしてください"),
    "Este modelo não possui registros.": (
        "This template has no records.", "Este modelo no tiene registros.", "В этом шаблоне нет записей.", "لا توجد سجلات في هذا النموذج.",
        "Ce modèle ne contient aucun enregistrement.", "Diese Vorlage enthält keine Datensätze.", "इस मॉडल में कोई रिकॉर्ड नहीं है।",
        "此模板没有记录。", "このテンプレートにはレコードがありません。"),
    "Excluir TODOS os %d registro(s) do modelo \"%s\"?": (
        "Delete ALL %d record(s) of template \"%s\"?", "¿Eliminar TODOS los %d registro(s) del modelo \"%s\"?",
        "Удалить ВСЕ записи (%d) шаблона «%s»?", "حذف جميع السجلات (%d) في النموذج \"%s\"؟",
        "Supprimer TOUS les %d enregistrement(s) du modèle « %s » ?", "ALLE %d Datensätze der Vorlage „%s“ löschen?",
        "मॉडल \"%1:s\" के सभी %0:d रिकॉर्ड हटाएँ?",
        "删除模板“%1:s”的全部 %0:d 条记录？",
        "テンプレート「%1:s」の全 %0:d 件のレコードを削除しますか？"),
    "Os registros dos outros modelos não serão alterados.": (
        "Records of other templates will not be changed.", "Los registros de los demás modelos no se modificarán.",
        "Записи других шаблонов не изменятся.", "لن تتغير سجلات النماذج الأخرى.",
        "Les enregistrements des autres modèles ne seront pas modifiés.", "Datensätze anderer Vorlagen bleiben unverändert.",
        "अन्य मॉडलों के रिकॉर्ड नहीं बदलेंगे।", "其他模板的记录不会改变。", "他のテンプレートのレコードは変更されません。"),
    "Esta operação não pode ser desfeita.": (
        "This operation cannot be undone.", "Esta operación no se puede deshacer.", "Это действие нельзя отменить.",
        "لا يمكن التراجع عن هذه العملية.", "Cette opération est irréversible.", "Dieser Vorgang kann nicht rückgängig gemacht werden.",
        "यह कार्रवाई पूर्ववत नहीं की जा सकती।", "此操作无法撤销。", "この操作は元に戻せません。"),
    "Este modelo não possui registros para exportar.": (
        "This template has no records to export.", "Este modelo no tiene registros para exportar.",
        "В этом шаблоне нет записей для экспорта.", "لا توجد سجلات للتصدير في هذا النموذج.",
        "Ce modèle ne contient aucun enregistrement à exporter.", "Diese Vorlage enthält keine Datensätze zum Exportieren.",
        "इस मॉडल में निर्यात के लिए कोई रिकॉर्ड नहीं है।", "此模板没有可导出的记录。", "このテンプレートにはエクスポートするレコードがありません。"),
    "Exportar registros do modelo para CSV": (
        "Export template records to CSV", "Exportar registros del modelo a CSV", "Экспорт записей шаблона в CSV",
        "تصدير سجلات النموذج إلى CSV", "Exporter les enregistrements du modèle en CSV", "Vorlagendatensätze als CSV exportieren",
        "मॉडल के रिकॉर्ड CSV में निर्यात करें", "将模板记录导出为 CSV", "テンプレートのレコードをCSVにエクスポート"),
    "Confirmar exportação": (
        "Confirm export", "Confirmar exportación", "Подтверждение экспорта", "تأكيد التصدير",
        "Confirmer l'exportation", "Export bestätigen", "निर्यात की पुष्टि करें", "确认导出", "エクスポートの確認"),
    "Exportar %d registro(s) do modelo \"%s\" para:": (
        "Export %d record(s) of template \"%s\" to:", "Exportar %d registro(s) del modelo \"%s\" a:",
        "Экспортировать записи (%d) шаблона «%s» в файл:", "تصدير %d سجل من النموذج \"%s\" إلى:",
        "Exporter %d enregistrement(s) du modèle « %s » vers :", "%d Datensätze der Vorlage „%s“ exportieren nach:",
        "मॉडल \"%1:s\" के %0:d रिकॉर्ड यहाँ निर्यात करें:", "将模板“%1:s”的 %0:d 条记录导出到：",
        "テンプレート「%1:s」の %0:d 件を次の場所にエクスポート："),
    "Se o arquivo já existir, o conteúdo anterior será substituído.": (
        "If the file already exists, its previous content will be replaced.",
        "Si el archivo ya existe, su contenido anterior será reemplazado.",
        "Если файл уже существует, его содержимое будет заменено.", "إذا كان الملف موجوداً فسيتم استبدال محتواه السابق.",
        "Si le fichier existe déjà, son contenu sera remplacé.", "Falls die Datei bereits existiert, wird ihr Inhalt ersetzt.",
        "यदि फ़ाइल पहले से मौजूद है, तो उसकी पिछली सामग्री बदल दी जाएगी।", "如果文件已存在，原内容将被替换。",
        "ファイルが既に存在する場合、以前の内容は置き換えられます。"),
    "%d registro(s) exportado(s) para:": (
        "%d record(s) exported to:", "%d registro(s) exportado(s) a:", "Экспортировано записей: %d, файл:", "تم تصدير %d سجل إلى:",
        "%d enregistrement(s) exporté(s) vers :", "%d Datensätze exportiert nach:", "%d रिकॉर्ड यहाँ निर्यात किए गए:",
        "已导出 %d 条记录到：", "%d 件を次の場所にエクスポートしました："),
    "Deseja LIMPAR agora os registros do modelo \"%s\" no banco?": (
        "Do you want to CLEAR the records of template \"%s\" from the database now?",
        "¿Desea BORRAR ahora los registros del modelo \"%s\" en la base de datos?",
        "ОЧИСТИТЬ сейчас записи шаблона «%s» в базе данных?", "هل تريد مسح سجلات النموذج \"%s\" من قاعدة البيانات الآن؟",
        "Voulez-vous EFFACER maintenant les enregistrements du modèle « %s » dans la base ?",
        "Sollen die Datensätze der Vorlage „%s“ jetzt aus der Datenbank GELÖSCHT werden?",
        "क्या अब डेटाबेस से मॉडल \"%s\" के रिकॉर्ड साफ़ करने हैं?", "是否立即清空数据库中模板“%s”的记录？",
        "データベースからテンプレート「%s」のレコードを今すぐ消去しますか？"),
    "(Somente este modelo. Os outros modelos não são alterados.)": (
        "(Only this template. Other templates are not changed.)", "(Solo este modelo. Los demás modelos no se modifican.)",
        "(Только этот шаблон. Другие шаблоны не изменяются.)", "(هذا النموذج فقط. لا تتغير النماذج الأخرى.)",
        "(Uniquement ce modèle. Les autres modèles ne sont pas modifiés.)", "(Nur diese Vorlage. Andere Vorlagen bleiben unverändert.)",
        "(केवल यह मॉडल। अन्य मॉडल नहीं बदलते।)", "（仅此模板，其他模板不受影响。）", "（このテンプレートのみ。他のテンプレートは変更されません。）"),
    "Importar registros CSV para o modelo": (
        "Import CSV records into the template", "Importar registros CSV al modelo", "Импорт записей CSV в шаблон",
        "استيراد سجلات CSV إلى النموذج", "Importer des enregistrements CSV dans le modèle", "CSV-Datensätze in die Vorlage importieren",
        "मॉडल में CSV रिकॉर्ड आयात करें", "将 CSV 记录导入模板", "CSVのレコードをテンプレートにインポート"),
    "O arquivo não contém registros.": (
        "The file contains no records.", "El archivo no contiene registros.", "Файл не содержит записей.", "الملف لا يحتوي على سجلات.",
        "Le fichier ne contient aucun enregistrement.", "Die Datei enthält keine Datensätze.", "फ़ाइल में कोई रिकॉर्ड नहीं है।",
        "文件中没有记录。", "ファイルにレコードがありません。"),
    "O arquivo só tem o cabeçalho, nenhum registro para importar.": (
        "The file only has the header, no records to import.", "El archivo solo tiene la cabecera, ningún registro para importar.",
        "В файле только заголовок, записей для импорта нет.", "الملف يحتوي على العناوين فقط ولا توجد سجلات للاستيراد.",
        "Le fichier ne contient que l'en-tête, aucun enregistrement à importer.", "Die Datei enthält nur die Kopfzeile, keine Datensätze.",
        "फ़ाइल में केवल हेडर है, आयात के लिए कोई रिकॉर्ड नहीं।", "文件只有表头，没有可导入的记录。", "ファイルにはヘッダーしかなく、インポートするレコードがありません。"),
    "Confirmar importação": (
        "Confirm import", "Confirmar importación", "Подтверждение импорта", "تأكيد الاستيراد",
        "Confirmer l'importation", "Import bestätigen", "आयात की पुष्टि करें", "确认导入", "インポートの確認"),
    "Importar %d registro(s) do arquivo:": (
        "Import %d record(s) from file:", "Importar %d registro(s) del archivo:", "Импортировать записи (%d) из файла:",
        "استيراد %d سجل من الملف:", "Importer %d enregistrement(s) depuis le fichier :", "%d Datensätze aus Datei importieren:",
        "फ़ाइल से %d रिकॉर्ड आयात करें:", "从文件导入 %d 条记录：", "ファイルから %d 件をインポート："),
    "ATENÇÃO: os %d registro(s) atuais do modelo \"%s\" serão APAGADOS antes da importação.": (
        "WARNING: the %d current record(s) of template \"%s\" will be DELETED before importing.",
        "ATENCIÓN: los %d registro(s) actuales del modelo \"%s\" serán BORRADOS antes de importar.",
        "ВНИМАНИЕ: текущие записи (%d) шаблона «%s» будут УДАЛЕНЫ перед импортом.",
        "تنبيه: سيتم حذف السجلات الحالية (%d) في النموذج \"%s\" قبل الاستيراد.",
        "ATTENTION : les %d enregistrement(s) actuels du modèle « %s » seront SUPPRIMÉS avant l'importation.",
        "ACHTUNG: Die %d aktuellen Datensätze der Vorlage „%s“ werden vor dem Import GELÖSCHT.",
        "ध्यान दें: आयात से पहले मॉडल \"%1:s\" के वर्तमान %0:d रिकॉर्ड हटा दिए जाएँगे।",
        "注意：导入前将删除模板“%1:s”当前的 %0:d 条记录。",
        "注意：インポート前にテンプレート「%1:s」の現在の %0:d 件は削除されます。"),
    "Deseja continuar?": (
        "Do you want to continue?", "¿Desea continuar?", "Продолжить?", "هل تريد المتابعة؟",
        "Voulez-vous continuer ?", "Möchten Sie fortfahren?", "क्या आप जारी रखना चाहते हैं?", "是否继续？", "続行しますか？"),
    "Erro na importação": (
        "Import error", "Error en la importación", "Ошибка импорта", "خطأ في الاستيراد",
        "Erreur d'importation", "Importfehler", "आयात में त्रुटि", "导入错误", "インポートエラー"),
    "A importação foi cancelada e os dados anteriores do modelo foram mantidos.": (
        "The import was cancelled and the template's previous data was kept.",
        "La importación se canceló y se conservaron los datos anteriores del modelo.",
        "Импорт отменён, прежние данные шаблона сохранены.", "تم إلغاء الاستيراد والإبقاء على بيانات النموذج السابقة.",
        "L'importation a été annulée et les données précédentes du modèle ont été conservées.",
        "Der Import wurde abgebrochen, die bisherigen Daten der Vorlage bleiben erhalten.",
        "आयात रद्द कर दिया गया और मॉडल का पिछला डेटा सुरक्षित रखा गया।", "导入已取消，模板原有数据已保留。",
        "インポートは中止され、テンプレートの以前のデータは保持されました。"),
    "Importação concluída: %d registro(s) importado(s), %d registro(s) anterior(es) removido(s).": (
        "Import complete: %d record(s) imported, %d previous record(s) removed.",
        "Importación completada: %d registro(s) importado(s), %d registro(s) anterior(es) eliminado(s).",
        "Импорт завершён: импортировано записей — %d, удалено прежних — %d.",
        "اكتمل الاستيراد: تم استيراد %d سجل وحذف %d سجل سابق.",
        "Importation terminée : %d enregistrement(s) importé(s), %d ancien(s) supprimé(s).",
        "Import abgeschlossen: %d Datensätze importiert, %d bisherige entfernt.",
        "आयात पूर्ण: %d रिकॉर्ड आयात हुए, %d पुराने रिकॉर्ड हटाए गए।",
        "导入完成：已导入 %d 条记录，已删除原有 %d 条记录。",
        "インポート完了：%d 件をインポートし、以前の %d 件を削除しました。"),
    "Não foi encontrado o banco de modelos padrão (pasta db do programa).": (
        "The default templates database was not found (program's db folder).",
        "No se encontró la base de modelos predeterminados (carpeta db del programa).",
        "База стандартных шаблонов не найдена (папка db программы).", "لم يتم العثور على قاعدة النماذج الافتراضية (مجلد db في البرنامج).",
        "La base des modèles par défaut est introuvable (dossier db du programme).",
        "Die Standardvorlagen-Datenbank wurde nicht gefunden (Ordner db des Programms).",
        "डिफ़ॉल्ट मॉडल डेटाबेस नहीं मिला (प्रोग्राम का db फ़ोल्डर)।", "未找到默认模板数据库（程序的 db 文件夹）。",
        "標準テンプレートのデータベースが見つかりません（プログラムの db フォルダー）。"),
    "O programa já está usando o banco de modelos padrão.": (
        "The program is already using the default templates database.", "El programa ya está usando la base de modelos predeterminados.",
        "Программа уже использует базу стандартных шаблонов.", "البرنامج يستخدم بالفعل قاعدة النماذج الافتراضية.",
        "Le programme utilise déjà la base des modèles par défaut.", "Das Programm verwendet bereits die Standardvorlagen-Datenbank.",
        "प्रोग्राम पहले से डिफ़ॉल्ट मॉडल डेटाबेस का उपयोग कर रहा है।", "程序已在使用默认模板数据库。", "既に標準テンプレートのデータベースを使用しています。"),
    "Todos os modelos padrão já estão no seu banco.": (
        "All default templates are already in your database.", "Todos los modelos predeterminados ya están en su base de datos.",
        "Все стандартные шаблоны уже есть в вашей базе.", "جميع النماذج الافتراضية موجودة بالفعل في قاعدة بياناتك.",
        "Tous les modèles par défaut sont déjà dans votre base.", "Alle Standardvorlagen sind bereits in Ihrer Datenbank.",
        "सभी डिफ़ॉल्ट मॉडल पहले से आपके डेटाबेस में हैं।", "所有默认模板均已在您的数据库中。", "標準テンプレートはすべて既にデータベースにあります。"),
    "Adicionar Modelos Padrão": (
        "Add Default Templates", "Añadir Modelos Predeterminados", "Добавить стандартные шаблоны", "إضافة النماذج الافتراضية",
        "Ajouter les modèles par défaut", "Standardvorlagen hinzufügen", "डिफ़ॉल्ट मॉडल जोड़ें", "添加默认模板", "標準テンプレートを追加"),
    "Os seguintes %d modelo(s) serão adicionados ao seu banco:": (
        "The following %d template(s) will be added to your database:", "Se añadirán los siguientes %d modelo(s) a su base de datos:",
        "В вашу базу будут добавлены шаблоны (%d):", "ستتم إضافة النماذج التالية (%d) إلى قاعدة بياناتك:",
        "Les %d modèle(s) suivant(s) seront ajoutés à votre base :", "Die folgenden %d Vorlagen werden Ihrer Datenbank hinzugefügt:",
        "निम्नलिखित %d मॉडल आपके डेटाबेस में जोड़े जाएँगे:", "以下 %d 个模板将添加到您的数据库：", "次の %d 件のテンプレートをデータベースに追加します："),
    "Os modelos e registros que você já tem não serão alterados. Continuar?": (
        "Your existing templates and records will not be changed. Continue?",
        "Los modelos y registros que ya tiene no se modificarán. ¿Continuar?",
        "Существующие шаблоны и записи не изменятся. Продолжить?", "لن تتغير النماذج والسجلات الموجودة لديك. هل تريد المتابعة؟",
        "Vos modèles et enregistrements existants ne seront pas modifiés. Continuer ?",
        "Ihre vorhandenen Vorlagen und Datensätze bleiben unverändert. Fortfahren?",
        "आपके मौजूदा मॉडल और रिकॉर्ड नहीं बदलेंगे। जारी रखें?", "您现有的模板和记录不会被修改。是否继续？",
        "既存のテンプレートとレコードは変更されません。続行しますか？"),
    "%d modelo(s) padrão adicionado(s).": (
        "%d default template(s) added.", "%d modelo(s) predeterminado(s) añadido(s).", "Добавлено стандартных шаблонов: %d.",
        "تمت إضافة %d نموذج افتراضي.", "%d modèle(s) par défaut ajouté(s).", "%d Standardvorlagen hinzugefügt.",
        "%d डिफ़ॉल्ट मॉडल जोड़े गए।", "已添加 %d 个默认模板。", "標準テンプレートを %d 件追加しました。"),
    "Novo registro (Ctrl+N)": (
        "New record (Ctrl+N)", "Nuevo registro (Ctrl+N)", "Новая запись (Ctrl+N)", "سجل جديد (Ctrl+N)",
        "Nouvel enregistrement (Ctrl+N)", "Neuer Datensatz (Strg+N)", "नया रिकॉर्ड (Ctrl+N)", "新建记录 (Ctrl+N)", "新規レコード (Ctrl+N)"),
    "Salvar o registro (Ctrl+S)": (
        "Save the record (Ctrl+S)", "Guardar el registro (Ctrl+S)", "Сохранить запись (Ctrl+S)", "حفظ السجل (Ctrl+S)",
        "Enregistrer (Ctrl+S)", "Datensatz speichern (Strg+S)", "रिकॉर्ड सहेजें (Ctrl+S)", "保存记录 (Ctrl+S)", "レコードを保存 (Ctrl+S)"),
    "Descartar alterações não salvas (Esc)": (
        "Discard unsaved changes (Esc)", "Descartar cambios sin guardar (Esc)", "Отменить несохранённые изменения (Esc)",
        "تجاهل التغييرات غير المحفوظة (Esc)", "Abandonner les modifications non enregistrées (Échap)",
        "Ungespeicherte Änderungen verwerfen (Esc)", "बिना सहेजे बदलाव छोड़ें (Esc)", "放弃未保存的修改 (Esc)", "未保存の変更を破棄 (Esc)"),
    "Excluir o registro selecionado (Del)": (
        "Delete the selected record (Del)", "Eliminar el registro seleccionado (Supr)", "Удалить выбранную запись (Del)",
        "حذف السجل المحدد (Del)", "Supprimer l'enregistrement sélectionné (Suppr)", "Ausgewählten Datensatz löschen (Entf)",
        "चयनित रिकॉर्ड हटाएँ (Del)", "删除所选记录 (Del)", "選択したレコードを削除 (Del)"),
    "Duplicar": (
        "Duplicate", "Duplicar", "Копировать", "تكرار", "Dupliquer", "Duplizieren", "प्रतिलिपि", "复制", "複製"),
    "Criar um novo registro com os valores do atual (Ctrl+D)": (
        "Create a new record with the current values (Ctrl+D)", "Crear un nuevo registro con los valores del actual (Ctrl+D)",
        "Создать новую запись со значениями текущей (Ctrl+D)", "إنشاء سجل جديد بقيم السجل الحالي (Ctrl+D)",
        "Créer un nouvel enregistrement avec les valeurs actuelles (Ctrl+D)", "Neuen Datensatz mit den aktuellen Werten anlegen (Strg+D)",
        "वर्तमान मानों से नया रिकॉर्ड बनाएँ (Ctrl+D)", "以当前值新建记录 (Ctrl+D)", "現在の値で新しいレコードを作成 (Ctrl+D)"),
    "Imprime os registros marcados na lista. Sem marcações, imprime o registro atual.": (
        "Prints the records selected in the list. With none selected, prints the current record.",
        "Imprime los registros marcados en la lista. Sin marcas, imprime el registro actual.",
        "Печатает отмеченные в списке записи. Если ничего не отмечено — текущую запись.",
        "يطبع السجلات المحددة في القائمة. إذا لم يُحدد شيء يطبع السجل الحالي.",
        "Imprime les enregistrements cochés. Sans sélection, imprime l'enregistrement actuel.",
        "Druckt die in der Liste markierten Datensätze. Ohne Markierung den aktuellen Datensatz.",
        "सूची में चिह्नित रिकॉर्ड प्रिंट करता है। कुछ चिह्नित न हो तो वर्तमान रिकॉर्ड।",
        "打印列表中已勾选的记录；未勾选时打印当前记录。", "一覧で選択したレコードを印刷します。未選択の場合は現在のレコードを印刷します。"),
    "Imprimir Todos": (
        "Print All", "Imprimir Todos", "Печать всех", "طباعة الكل", "Tout imprimer", "Alle drucken", "सभी प्रिंट करें", "全部打印", "すべて印刷"),
    "Imprime todos os registros exibidos na lista": (
        "Prints all records shown in the list", "Imprime todos los registros mostrados en la lista",
        "Печатает все записи, показанные в списке", "يطبع جميع السجلات المعروضة في القائمة",
        "Imprime tous les enregistrements affichés", "Druckt alle in der Liste angezeigten Datensätze",
        "सूची में दिखाए गए सभी रिकॉर्ड प्रिंट करता है", "打印列表中显示的全部记录", "一覧に表示されているすべてのレコードを印刷します"),
    "Grava os registros deste modelo em um arquivo CSV": (
        "Saves this template's records to a CSV file", "Guarda los registros de este modelo en un archivo CSV",
        "Сохраняет записи этого шаблона в файл CSV", "يحفظ سجلات هذا النموذج في ملف CSV",
        "Enregistre les enregistrements de ce modèle dans un fichier CSV", "Speichert die Datensätze dieser Vorlage in einer CSV-Datei",
        "इस मॉडल के रिकॉर्ड CSV फ़ाइल में सहेजता है", "将此模板的记录保存为 CSV 文件", "このテンプレートのレコードをCSVファイルに保存します"),
    "Substitui os registros deste modelo pelos do arquivo CSV": (
        "Replaces this template's records with those from the CSV file",
        "Sustituye los registros de este modelo por los del archivo CSV",
        "Заменяет записи этого шаблона данными из файла CSV", "يستبدل سجلات هذا النموذج بسجلات ملف CSV",
        "Remplace les enregistrements de ce modèle par ceux du fichier CSV",
        "Ersetzt die Datensätze dieser Vorlage durch die der CSV-Datei",
        "इस मॉडल के रिकॉर्ड को CSV फ़ाइल के रिकॉर्ड से बदलता है", "用 CSV 文件中的记录替换此模板的记录",
        "このテンプレートのレコードをCSVファイルの内容で置き換えます"),
    "Limpar Modelo": (
        "Clear Template", "Vaciar Modelo", "Очистить шаблон", "مسح النموذج", "Vider le modèle", "Vorlage leeren",
        "मॉडल साफ़ करें", "清空模板", "テンプレートを空にする"),
    "Exclui todos os registros deste modelo (os outros modelos não são alterados)": (
        "Deletes all records of this template (other templates are not changed)",
        "Elimina todos los registros de este modelo (los demás modelos no se modifican)",
        "Удаляет все записи этого шаблона (другие шаблоны не изменяются)",
        "يحذف جميع سجلات هذا النموذج (لا تتغير النماذج الأخرى)",
        "Supprime tous les enregistrements de ce modèle (les autres modèles ne sont pas modifiés)",
        "Löscht alle Datensätze dieser Vorlage (andere Vorlagen bleiben unverändert)",
        "इस मॉडल के सभी रिकॉर्ड हटाता है (अन्य मॉडल नहीं बदलते)", "删除此模板的全部记录（其他模板不受影响）",
        "このテンプレートのすべてのレコードを削除します（他のテンプレートは変更されません）"),
    "Ctrl+N novo · Ctrl+S salvar · Esc cancelar · Del excluir · Espaço marca/desmarca": (
        "Ctrl+N new · Ctrl+S save · Esc cancel · Del delete · Space select/unselect",
        "Ctrl+N nuevo · Ctrl+S guardar · Esc cancelar · Supr eliminar · Espacio marcar/desmarcar",
        "Ctrl+N новая · Ctrl+S сохранить · Esc отмена · Del удалить · Пробел отметить",
        "Ctrl+N جديد · Ctrl+S حفظ · Esc إلغاء · Del حذف · مسافة تحديد/إلغاء",
        "Ctrl+N nouveau · Ctrl+S enregistrer · Échap annuler · Suppr supprimer · Espace cocher/décocher",
        "Strg+N neu · Strg+S speichern · Esc abbrechen · Entf löschen · Leertaste markieren",
        "Ctrl+N नया · Ctrl+S सहेजें · Esc रद्द · Del हटाएँ · Space चिह्नित/अचिह्नित",
        "Ctrl+N 新建 · Ctrl+S 保存 · Esc 取消 · Del 删除 · 空格 勾选/取消",
        "Ctrl+N 新規 · Ctrl+S 保存 · Esc キャンセル · Del 削除 · Space 選択/解除"),
    "Marca para impressão todos os registros exibidos": (
        "Selects all displayed records for printing", "Marca para imprimir todos los registros mostrados",
        "Отмечает для печати все показанные записи", "يحدد جميع السجلات المعروضة للطباعة",
        "Coche pour impression tous les enregistrements affichés", "Markiert alle angezeigten Datensätze zum Drucken",
        "दिखाए गए सभी रिकॉर्ड को प्रिंट हेतु चिह्नित करता है", "勾选所有显示的记录以便打印", "表示中のすべてのレコードを印刷対象にします"),
    "Copia para o seu banco os modelos de exemplo do idioma atual que ainda não existem (certificado, convites, crachá etc.)": (
        "Copies to your database the sample templates of the current language that you don't have yet (certificate, invitations, badge, etc.)",
        "Copia a su base de datos los modelos de ejemplo del idioma actual que aún no tiene (certificado, invitaciones, credencial, etc.)",
        "Копирует в вашу базу примеры шаблонов текущего языка, которых у вас ещё нет (сертификат, приглашения, бейдж и др.)",
        "ينسخ إلى قاعدة بياناتك نماذج اللغة الحالية غير الموجودة لديك (شهادة، دعوات، بطاقة تعريف وغيرها)",
        "Copie dans votre base les modèles d'exemple de la langue actuelle que vous n'avez pas encore (certificat, invitations, badge, etc.)",
        "Kopiert die Beispielvorlagen der aktuellen Sprache, die noch fehlen, in Ihre Datenbank (Zertifikat, Einladungen, Ausweis usw.)",
        "वर्तमान भाषा के वे नमूना मॉडल आपके डेटाबेस में कॉपी करता है जो अभी नहीं हैं (प्रमाण पत्र, निमंत्रण, पहचान पत्र आदि)",
        "将当前语言中您尚未拥有的示例模板（证书、请柬、胸卡等）复制到您的数据库",
        "現在の言語のサンプルテンプレートのうち未登録のもの（修了証、招待状、名札など）をデータベースにコピーします"),
}
