#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Gera os arquivos lang/<codigo>.lang (UTF-8, formato Chave<TAB>Traducao)
para os 10 idiomas suportados pelo aplicativo Etiquetas.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lang_recibos import RECIBOS_TRANSLATIONS  # noqa: E402

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LANG_DIR = os.path.join(BASE_DIR, "lang")
LANGS = ["pt", "en", "es", "ru", "ar", "fr", "de", "hi", "zh", "ja"]

# Ordem das traduções em cada entrada:
# (en, es, ru, ar, fr, de, hi, zh, ja)
TRANSLATIONS = {
    # === Barra de idioma, Menu Principal e Tela Principal ===
    "Idioma:": (
        "Language:", "Idioma:", "Язык:", "اللغة:", "Langue :",
        "Sprache:", "भाषा:", "语言：", "言語："
    ),
    "Idioma": (
        "Language", "Idioma", "Язык", "اللغة", "Langue",
        "Sprache", "भाषा", "语言", "言語"
    ),
    "Idioma do aplicativo": (
        "Application language", "Idioma de la aplicación", "Язык приложения", "لغة التطبيق", "Langue de l'application",
        "Anwendungssprache", "ऐप की भाषा", "应用语言", "アプリの言語"
    ),
    "Banco do idioma:": (
        "Language DB:", "BD del idioma:", "БД языка:", "قاعدة اللغة:", "BD langue :",
        "Sprach-DB:", "भाषा DB:", "语言数据库：", "言語DB："
    ),
    "Etiquetas Maurinsoft — Supermercados, Varejo, Hospitais e Laboratórios": (
        "Etiquetas Maurinsoft — Supermarkets, Retail, Hospitals & Laboratories",
        "Etiquetas Maurinsoft — Supermercados, Comercio, Hospitales y Laboratorios",
        "Etiquetas Maurinsoft — Супермаркеты, розница, больницы и лаборатории",
        "Etiquetas Maurinsoft — السوبرماركت والتجزئة والمستشفيات والمختبرات",
        "Etiquetas Maurinsoft — Supermarchés, Commerce, Hôpitaux et Laboratoires",
        "Etiquetas Maurinsoft — Supermärkte, Einzelhandel, Kliniken & Labore",
        "Etiquetas Maurinsoft — सुपरमार्केट, रिटेल, अस्पताल और प्रयोगशालाएं",
        "Etiquetas Maurinsoft — 超市、零售、医院与实验室标签系统",
        "Etiquetas Maurinsoft — スーパー・小売・病院・検査室向けラベル"
    ),
    "Impressoras": (
        "Printers", "Impresoras", "Принтеры", "الطابعات", "Imprimantes",
        "Drucker", "प्रिंटर", "打印机", "プリンター"
    ),
    "Cadastros": (
        "Records", "Registros", "Справочники", "السجلات", "Données",
        "Stammdaten", "डेटाबेस", "数据管理", "データ管理"
    ),
    "Ferramentas": (
        "Tools", "Herramientas", "Инструменты", "الأدوات", "Outils",
        "Werkzeuge", "उपकरण", "工具", "ツール"
    ),
    "Configurações": (
        "Settings", "Configuración", "Настройки", "الإعدادات", "Paramètres",
        "Einstellungen", "सेटिंग्स", "设置", "設定"
    ),
    "Preferências": (
        "Preferences", "Preferencias", "Параметры", "التفضيلات", "Préférences",
        "Einstellungen", "प्राथमिकताएं", "首选项", "環境設定"
    ),
    "Alternar início / tela clássica": (
        "Switch Start / Classic View", "Alternar inicio / vista clásica", "Переключить главную / классический вид",
        "تبديل البداية / العرض الكلاسيكي", "Basculer Accueil / Vue classique", "Startseite / Klassische Ansicht wechseln",
        "प्रारंभ / क्लासिक दृश्य बदलें", "切换首页 / 经典视图", "ホーム / クラシック画面を切替"
    ),
    "Importar dados (telas clássicas)": (
        "Import data (classic screens)", "Importar datos (pantallas clásicas)", "Импорт данных (классические формы)",
        "استيراد البيانات (الشاشات الكلاسيكية)", "Importer des données (vues classiques)", "Daten importieren (klassisch)",
        "डेटा आयात करें (क्लासिक)", "导入数据（经典界面）", "データ取込（クラシック画面）"
    ),
    "Sair": (
        "Exit", "Salir", "Выход", "خروج", "Quitter",
        "Beenden", "बाहर निकलें", "退出", "終了"
    ),
    "Ver modelos no início": (
        "Show templates on Start", "Ver modelos en inicio", "Показать шаблоны на главной",
        "عرض القوالب في البداية", "Voir les modèles à l'accueil", "Vorlagen auf Startseite anzeigen",
        "प्रारंभ में टेम्पलेट देखें", "在首页查看模板", "ホームでテンプレートを表示"
    ),
    "Gerenciar todas as tabelas...": (
        "Manage all tables...", "Gestionar todas las tablas...", "Управление всеми таблицами...",
        "إدارة جميع الجداول...", "Gérer toutes les tables...", "Alle Tabellen verwalten...",
        "सभी तालिकाएं प्रबंधित करें...", "管理所有数据表...", "すべてのテーブルを管理..."
    ),
    "Importar / Exportar CSV...": (
        "Import / Export CSV...", "Importar / Exportar CSV...", "Импорт / Экспорт CSV...",
        "استيراد / تصدير CSV...", "Importer / Exporter CSV...", "CSV importieren / exportieren...",
        "CSV आयात / निर्यात...", "导入 / 导出 CSV...", "CSV インポート / エクスポート..."
    ),
    "Sobre": (
        "About", "Acerca de", "О программе", "حول", "À propos",
        "Über", "परिचय", "关于", "バージョン情報"
    ),
    "Selecionar Tipo de Impressora": (
        "Select Printer Type", "Seleccionar tipo de impresora", "Выбрать тип принтера",
        "اختر نوع الطابعة", "Sélectionner le type d'imprimante", "Druckertyp auswählen",
        "प्रिंटर प्रकार चुनें", "选择打印机类型", "プリンターの種類を選択"
    ),

    # === Tela Inicial (inicio.pas) ===
    "Etiquetas": (
        "Labels", "Etiquetas", "Этикетки", "الملصقات", "Étiquettes",
        "Etiketten", "लेबल", "标签", "ラベル"
    ),
    "1  Tipo de impressora": (
        "1  Printer type", "1  Tipo de impresora", "1  Тип принтера",
        "1  نوع الطابعة", "1  Type d'imprimante", "1  Druckertyp",
        "1  प्रिंटर प्रकार", "1  打印机类型", "1  プリンターの種類"
    ),
    "2  O que você quer imprimir?": (
        "2  What do you want to print?", "2  ¿Qué desea imprimir?", "2  Что вы хотите напечатать?",
        "2  ماذا تريد أن تطبع؟", "2  Que souhaitez-vous imprimer ?", "2  Was möchten Sie drucken?",
        "2  आप क्या प्रिंट करना चाहते हैं?", "2  您想打印什么？", "2  何を印刷しますか？"
    ),
    "3  Preencha o conteúdo, visualize e imprima. Selecione o dispositivo e o papel na janela de impressão.": (
        "3  Fill in the content, preview, and print. Select the device and paper in the print window.",
        "3  Complete el contenido, previsualice e imprima. Seleccione el dispositivo y el papel en la ventana de impresión.",
        "3  Заполните содержимое, просмотрите и распечатайте. Выберите устройство и бумагу в окне печати.",
        "3  أدخل المحتوى وعاين واطبع. اختر الجهاز والورق في نافذة الطباعة.",
        "3  Remplissez le contenu, prévisualisez et imprimez. Choisissez l'appareil et le papier dans la fenêtre d'impression.",
        "3  Inhalt ausfüllen, Vorschau prüfen und drucken. Gerät und Papier im Druckfenster wählen.",
        "3  सामग्री भरें, पूर्वावलोकन देखें और प्रिंट करें। प्रिंट विंडो में डिवाइस और पेपर चुनें।",
        "3  填写内容、预览并打印。请在打印窗口中选择设备和纸张。",
        "3  内容を入力してプレビューし、印刷してください。印刷画面でデバイスと用紙を選択できます。"
    ),
    "Buscar modelo de etiqueta...": (
        "Search label template...", "Buscar modelo de etiqueta...", "Поиск шаблона этикетки...",
        "ابحث عن قالب ملصق...", "Rechercher un modèle d'étiquette...", "Etikettenvorlage suchen...",
        "लेबल टेम्पलेट खोजें...", "搜索标签模板...", "ラベルテンプレートを検索..."
    ),
    "Nenhum modelo encontrado. Altere a busca ou a finalidade.": (
        "No template found. Change your search or category.",
        "No se encontró ningún modelo. Cambie la búsqueda o la categoría.",
        "Шаблоны не найдены. Измените запрос или категорию.",
        "لم يتم العثور على قوالب. غيّر البحث أو الفئة.",
        "Aucun modèle trouvé. Modifiez la recherche ou la catégorie.",
        "Keine Vorlage gefunden. Ändern Sie die Suche oder Kategorie.",
        "कोई टेम्पलेट नहीं मिला। खोज या श्रेणी बदलें।",
        "未找到模板，请更改搜索条件或分类。",
        "テンプレートが見つかりません。検索条件やカテゴリを変更してください。"
    ),
    "SELECIONADA": (
        "SELECTED", "SELECCIONADA", "ВЫБРАНО", "محددة", "SÉLECTIONNÉE",
        "AUSGEWÄHLT", "चयनित", "已选择", "選択中"
    ),
    "Selecionar": (
        "Select", "Seleccionar", "Выбрать", "اختيار", "Sélectionner",
        "Auswählen", "चुनें", "选择", "選択"
    ),
    "Importar etiqueta  >": (
        "Import label  >", "Importar etiqueta  >", "Импорт этикетки  >",
        "استيراد ملصق  >", "Importer étiquette  >", "Etikett importieren  >",
        "लेबल आयात करें  >", "导入标签  >", "ラベルを取込  >"
    ),
    "Personalizar QR Code  >": (
        "Customize QR Code  >", "Personalizar QR Code  >", "Настроить QR-код  >",
        "تخصيص رمز QR  >", "Personnaliser QR Code  >", "QR-Code anpassen  >",
        "QR कोड कस्टमाइज़ करें  >", "自定义二维码  >", "QRコードを編集  >"
    ),
    "Criar etiqueta  >": (
        "Create label  >", "Crear etiqueta  >", "Создать этикетку  >",
        "إنشاء ملصق  >", "Créer étiquette  >", "Etikett erstellen  >",
        "लेबल बनाएं  >", "创建标签  >", "ラベルを作成  >"
    ),
    " selecionada. Os modelos ao lado serão abertos neste formato.": (
        " selected. The templates on the right will open in this format.",
        " seleccionada. Los modelos de al lado se abrirán en este formato.",
        " выбран(а). Шаблоны справа откроются в этом формате.",
        " محددة. ستُفتح القوالب المجاورة بهذا التنسيق.",
        " sélectionnée. Les modèles ci-contre s'ouvriront dans ce format.",
        " ausgewählt. Die Vorlagen rechts werden in diesem Format geöffnet.",
        " चयनित। दाईं ओर के टेम्पलेट इसी प्रारूप में खुलेंगे।",
        " 已选择。右侧模板将以该格式打开。",
        " を選択中。右側のテンプレートはこの形式で開きます。"
    ),
    "Todas as finalidades": (
        "All purposes", "Todas las finalidades", "Все категории",
        "جميع الأغراض", "Toutes les catégories", "Alle Kategorien",
        "सभी श्रेणियां", "全部分类", "すべての用途"
    ),
    "Varejo": (
        "Retail", "Comercio", "Розница", "التجزئة", "Commerce",
        "Einzelhandel", "खुदरा", "零售", "小売"
    ),
    "Saúde": (
        "Healthcare", "Salud", "Здравоохранение", "الصحة", "Santé",
        "Gesundheit", "स्वास्थ्य", "医疗健康", "医療・健康"
    ),
    "Logística": (
        "Logistics", "Logística", "Логистика", "اللوجستيات", "Logistique",
        "Logistik", "लॉजिस्टिक्स", "物流", "物流"
    ),
    "Identificação": (
        "Identification", "Identificación", "Идентификация", "التعريف", "Identification",
        "Identifikation", "पहचान", "身份标识", "識別・名札"
    ),
    "Conteúdo digital": (
        "Digital content", "Contenido digital", "Цифровой контент", "محتوى رقمي", "Contenu numérique",
        "Digitale Inhalte", "डिजिटल सामग्री", "数字内容", "デジタルコンテンツ"
    ),
    "Zebra / Ribbon (rolo)": (
        "Zebra / Ribbon (roll)", "Zebra / Ribbon (rollo)", "Zebra / Ribbon (рулон)",
        "زيبرا / ريبون (لفة)", "Zebra / Ribbon (rouleau)", "Zebra / Farbband (Rolle)",
        "Zebra / रिबन (रोल)", "Zebra / 碳带（卷纸）", "Zebra / リボン（ロール）"
    ),
    "Térmica 80 mm (80 col)": (
        "Thermal 80 mm (80 col)", "Térmica 80 mm (80 col)", "Термо 80 мм (80 кол.)",
        "حرارية 80 مم (80 عمود)", "Thermique 80 mm (80 col)", "Thermo 80 mm (80 Sp.)",
        "थर्मल 80 मिमी (80 कॉलम)", "热敏 80 毫米（80列）", "サーマル 80mm（80桁）"
    ),
    "Térmica 55 / 58 mm": (
        "Thermal 55 / 58 mm", "Térmica 55 / 58 mm", "Термо 55 / 58 мм",
        "حرارية 55 / 58 مم", "Thermique 55 / 58 mm", "Thermo 55 / 58 mm",
        "थर्मल 55 / 58 मिमी", "热敏 55 / 58 毫米", "サーマル 55 / 58mm"
    ),
    "Convencional · Papel A4": (
        "Standard · A4 Paper", "Convencional · Papel A4", "Обычный · Бумага A4",
        "عادية · ورق A4", "Conventionnel · Papier A4", "Standard · A4-Papier",
        "मानक · A4 पेपर", "常规 · A4 纸", "通常 · A4用紙"
    ),
    "Etiquetas adesivas com ou sem ribbon": (
        "Adhesive labels with or without ribbon", "Etiquetas adhesivas con o sin ribbon", "Самоклеящиеся этикетки с риббоном и без",
        "ملصقات لاصقة مع أو بدون ريبون", "Étiquettes adhésives avec ou sans ruban", "Selbstklebeetiketten mit oder ohne Farbband",
        "रिबन के साथ या बिना चिपकने वाले लेबल", "带或不带碳带的不干胶标签", "リボンあり/なしの粘着ラベル"
    ),
    "Bobina térmica 80 mm (PDV / balcão)": (
        "80 mm thermal roll (POS / counter)", "Rollo térmico 80 mm (TPV / mostrador)", "Термолента 80 мм (POS / касса)",
        "لفة حرارية 80 مم (نقاط البيع)", "Bobine thermique 80 mm (PDV / comptoir)", "80-mm-Thermorolle (Kasse / Theke)",
        "80 मिमी थर्मल रोल (POS / काउंटर)", "80 毫米热敏纸卷（POS / 柜台）", "80mm 感熱ロール紙（POS・レジ）"
    ),
    "Bobina compacta 55/58 mm (40–55 col)": (
        "Compact 55/58 mm roll (40–55 col)", "Rollo compacto 55/58 mm (40–55 col)", "Компактная лента 55/58 мм (40–55 кол.)",
        "لفة مدمجة 55/58 مم (40-55 عمود)", "Bobine compacte 55/58 mm (40–55 col)", "Kompaktrolle 55/58 mm (40–55 Sp.)",
        "कॉम्पैक्ट 55/58 मिमी रोल (40–55 कॉलम)", "紧凑型 55/58 毫米纸卷（40–55列）", "コンパクト 55/58mm ロール（40〜55桁）"
    ),
    "Exclusivo Papel A4 / Carta (Laser e Jato)": (
        "A4 / Letter Paper Only (Laser & Inkjet)", "Exclusivo Papel A4 / Carta (Láser e Inyección)", "Только бумага A4 / Letter (лазер и струйный)",
        "ورق A4 / Letter فقط (ليزر ونفث الحبر)", "Papier A4 / Lettre uniquement (Laser & Jet d'encre)", "Nur A4 / Letter-Papier (Laser & Tintenstrahl)",
        "केवल A4 / लेटर पेपर (लेज़र व इंकजेट)", "仅限 A4 / 信纸（激光与喷墨）", "A4 / レター用紙専用（レーザー・インクジェット）"
    ),

    # === Modelos de cartões em inicio.pas ===
    "Manuais e vídeos · QR Code": (
        "Manuals & videos · QR Code", "Manuales y vídeos · QR Code", "Инструкции и видео · QR-код",
        "الأدلة والفيديو · رمز QR", "Manuels et vidéos · QR Code", "Handbücher & Videos · QR-Code",
        "मैनुअल और वीडियो · QR कोड", "手册与视频 · 二维码", "マニュアル・動画 · QRコード"
    ),
    "Link, título, texto e imagem em uma etiqueta": (
        "Link, title, text and image on one label", "Enlace, título, texto e imagen en una etiqueta", "Ссылка, заголовок, текст и картинка на этикетке",
        "رابط وعنوان ونص وصورة في ملصق واحد", "Lien, titre, texte et image sur une étiquette", "Link, Titel, Text und Bild auf einem Etikett",
        "एक लेबल में लिंक, शीर्षक, टेक्स्ट और छवि", "在一张标签中添加链接、标题、文本和图片", "リンク・タイトル・テキスト・画像を1枚に"
    ),
    "Mercado Livre · envios": (
        "Mercado Livre · shipping", "Mercado Libre · envíos", "Mercado Livre · доставка",
        "Mercado Livre · الشحن", "Mercado Livre · expéditions", "Mercado Livre · Versand",
        "Mercado Livre · शिपिंग", "Mercado Livre · 发货", "Mercado Livre · 発送"
    ),
    "Importar etiqueta original PDF, ZIP ou ZPL": (
        "Import original PDF, ZIP or ZPL label", "Importar etiqueta original PDF, ZIP o ZPL", "Импорт оригинальной этикетки PDF, ZIP или ZPL",
        "استيراد ملصق PDF أو ZIP أو ZPL الأصلي", "Importer l'étiquette d'origine PDF, ZIP ou ZPL", "Original-PDF-, ZIP- oder ZPL-Etikett importieren",
        "मूल PDF, ZIP या ZPL लेबल आयात करें", "导入原始 PDF、ZIP 或 ZPL 标签", "元の PDF / ZIP / ZPL ラベルを取込"
    ),
    "Preços e gôndola": (
        "Prices & shelf tags", "Precios y góndola", "Цены и ценники",
        "الأسعار والرفوف", "Prix et rayonnage", "Preise & Regaletiketten",
        "कीमतें और शेल्फ टैग", "价格与货架标签", "価格・棚札"
    ),
    "Padaria e açougue": (
        "Bakery & butcher", "Panadería y carnicería", "Пекарня и мясной отдел",
        "المخبز والملحمة", "Boulangerie et boucherie", "Bäckerei & Metzgerei",
        "बेकरी और कसाई", "烘焙与肉类", "ベーカリー・精肉"
    ),
    "Validade de produtos": (
        "Product expiration", "Caducidad de productos", "Срок годности товаров",
        "صلاحية المنتجات", "Date de péremption", "Haltbarkeit von Produkten",
        "उत्पाद समाप्ति तिथि", "商品保质期", "消費・賞味期限"
    ),
    "Tubos de coleta": (
        "Collection tubes", "Tubos de muestra", "Пробирки для анализов",
        "أنابيب العينات", "Tubes de prélèvement", "Probenröhrchen",
        "नमूना संग्रह ट्यूब", "采血管", "採血管・検体チューブ"
    ),
    "Lâminas de laboratório": (
        "Lab microscope slides", "Láminas de laboratorio", "Лабораторные стёкла",
        "شرائح المختبر", "Lames de laboratoire", "Labor-Objektträger",
        "लैब स्लाइड", "实验室载玻片", "プレパラート・スライド"
    ),
    "Bolsas de sangue": (
        "Blood bags", "Bolsas de sangre", "Пакеты с кровью",
        "أكياس الدم", "Poches de sang", "Blutbeutel",
        "रक्त बैग", "血袋", "血液バッグ"
    ),
    "Transporte biológico": (
        "Biological transport", "Transporte biológico", "Биологический транспорт",
        "النقل البيولوجي", "Transport biologique", "Biologischer Transport",
        "जैविक परिवहन", "生物样本运输", "生物学的輸送"
    ),
    "Medicamentos": (
        "Medications", "Medicamentos", "Медикаменты",
        "الأدوية", "Médicaments", "Medikamente",
        "दवाइयाँ", "药品", "医薬品"
    ),
    "Dose unitária": (
        "Unit dose", "Dosis unitaria", "Единичная доза",
        "جرعة موحدة", "Dose unitaire", "Einzeldosis",
        "यूनिट खुराक", "单剂量", "単回投与"
    ),
    "Soro e infusão": (
        "IV & infusion", "Suero e infusión", "Инфузии и капельницы",
        "المحاليل الوريدية", "Perfusion et sérum", "Infusion & Serum",
        "सिरम और इन्फ्यूजन", "输液与药液", "点滴・輸液"
    ),
    "Envio e despacho": (
        "Shipping & dispatch", "Envío y despacho", "Отправка и доставка",
        "الشحن والإرسال", "Expédition et envoi", "Versand & Auslieferung",
        "प्रेषण और शिपिंग", "发货与配送", "発送・出荷"
    ),
    "Etiqueta tipo ML (150 × 100 mm)": (
        "ML-style label (150 × 100 mm)", "Etiqueta tipo ML (150 × 100 mm)", "Этикетка типа ML (150 × 100 мм)",
        "ملصق نوع ML (150 × 100 مم)", "Étiquette type ML (150 × 100 mm)", "ML-Etikett (150 × 100 mm)",
        "ML प्रकार लेबल (150 × 100 मिमी)", "ML 快递标签 (150 × 100 mm)", "ML型ラベル (150 × 100 mm)"
    ),
    "Patrimônio e ativo fixo": (
        "Assets & fixed property", "Patrimonio y activo fijo", "Инвентарь и основные средства",
        "الأصول والممتلكات", "Patrimoine et immobilisations", "Inventar & Anlagevermögen",
        "संपत्ति और फिक्स्ड एसेट", "固定资产", "固定資産・備品"
    ),
    "Crachá de visitante": (
        "Visitor badge", "Credencial de visitante", "Бейдж посетителя",
        "بطاقة زائر", "Badge visiteur", "Besucherausweis",
        "विज़िटर बैज", "访客证", "来訪者証"
    ),
    "Crachá com foto": (
        "Photo ID badge", "Credencial con foto", "Бейдж с фото",
        "بطاقة بصورة", "Badge avec photo", "Ausweis mit Foto",
        "फोटो आईडी बैज", "带照片工牌", "顔写真入り社員証"
    ),
    "Pulseiras de bebê": (
        "Baby wristbands", "Pulseras de bebé", "Браслеты для новорожденных",
        "أساور المواليد", "Bracelets bébé", "Baby-Armbänder",
        "शिशु रिस्टबैंड", "婴儿腕带", "新生児リストバンド"
    ),
    "Comanda e pedido 80 mm": (
        "Kitchen order 80 mm", "Comanda y pedido 80 mm", "Заказ / чек 80 мм",
        "طلب المطبخ 80 مم", "Commande cuisine 80 mm", "Bestellbon 80 mm",
        "किचन ऑर्डर 80 मिमी", "80mm 点菜单", "80mm 注文伝票"
    ),
    "Senha de atendimento 80 mm": (
        "Queue ticket 80 mm", "Turno de atención 80 mm", "Талон очереди 80 мм",
        "تذكرة انتظار 80 مم", "Ticket d'attente 80 mm", "Wartemarke 80 mm",
        "कतार टिकट 80 मिमी", "80mm 叫号单", "80mm 整理券"
    ),
    "Gerador de Recibos e Modelos": (
        "Receipt & Template Generator", "Generador de Recibos y Plantillas", "Генератор квитанций и шаблонов",
        "مولد الإيصالات والنماذج", "Générateur de Reçus et Modèles", "Beleg- & Vorlagengenerator",
        "रसीद और टेम्पलेट जनरेटर", "收据与模板生成器", "領収書・帳票ジェネレーター"
    ),
    "Gerador de recibos, receitas e dispensas médicas em A4": (
        "Generator of receipts, prescriptions and medical notes on A4",
        "Generador de recibos, recetas y certificados médicos en A4",
        "Генератор квитанций, рецептов и справок формата A4",
        "منشئ الإيصالات والوصفات والشهادات الطبية بحجم A4",
        "Générateur de reçus, ordonnances et certificats médicaux en A4",
        "Generator für Quittungen, Rezepte und Atteste im A4-Format",
        "A4 में रसीद, नुस्खे और चिकित्सा प्रमाण पत्र जनरेटर",
        "A4 收据、处方和医疗证明生成器",
        "A4 領収書・処方箋・診断書ジェネレーター"
    ),
    "Calendário Empresarial A4": (
        "Business Calendar A4", "Calendario Empresarial A4", "Корпоративный календарь A4",
        "التقويم التجاري A4", "Calendrier d'Entreprise A4", "Unternehmenskalender A4",
        "बिज़नेस कैलेंडर A4", "企业 A4 日历", "A4 ビジネスカレンダー"
    ),
    "Calendário mensal com eventos, logo da empresa e background": (
        "Monthly calendar with events, company logo and background",
        "Calendario mensual con eventos, logotipo y fondo",
        "Ежемесячный календарь с событиями, логотипом и фоном",
        "تقويم شهري مع الأحداث وشعار الشركة والخلفية",
        "Calendrier mensuel avec événements, logo et arrière-plan",
        "Monatskalender mit Terminen, Firmenlogo und Hintergrund",
        "इवेंट्स, कंपनी लोगो और बैकग्राउंड वाला मासिक कैलेंडर",
        "带日程、公司徽标和背景的月历",
        "イベント・企業ロゴ・背景付きの月間カレンダー"
    ),
    "Mercado Livre · PDF A4": (
        "Mercado Livre · A4 PDF", "Mercado Libre · PDF A4", "Mercado Livre · PDF A4",
        "Mercado Livre · PDF A4", "Mercado Livre · PDF A4", "Mercado Livre · A4 PDF",
        "Mercado Livre · A4 PDF", "Mercado Livre · A4 PDF", "Mercado Livre · A4 PDF"
    ),
    "Importar etiqueta original PDF em folha A4": (
        "Import original PDF label on A4 sheet", "Importar etiqueta PDF original en hoja A4", "Импорт оригинальной PDF-этикетки на лист A4",
        "استيراد ملصق PDF الأصلي على ورق A4", "Importer l'étiquette PDF d'origine sur feuille A4", "Original-PDF-Etikett auf A4-Blatt importieren",
        "A4 शीट पर मूल PDF लेबल आयात करें", "导入 A4 纸上的原始 PDF 标签", "A4用紙に元のPDFラベルを取込"
    ),
    "Etiqueta tipo ML em A4 (150 × 100 mm)": (
        "ML-style label on A4 (150 × 100 mm)", "Etiqueta tipo ML en A4 (150 × 100 mm)", "Этикетка типа ML на A4 (150 × 100 мм)",
        "ملصق نوع ML على A4 (150 × 100 مم)", "Étiquette type ML sur A4 (150 × 100 mm)", "ML-Etikett auf A4 (150 × 100 mm)",
        "A4 पर ML लेबल (150 × 100 मिमी)", "A4 纸 ML 标签 (150 × 100 mm)", "A4用紙 ML型ラベル (150 × 100 mm)"
    ),
    "Aviso / identificação A4": (
        "A4 Notice / signage", "Aviso / identificación A4", "Объявление / маркировка A4",
        "إشعار / تعريف A4", "Avis / identification A4", "A4-Hinweis / Kennzeichnung",
        "A4 सूचना / पहचान", "A4 公告 / 标识", "A4 案内・識別表示"
    ),
    "Código de barras": (
        "Barcodes", "Código de barras", "Штрихкоды",
        "الباركود", "Code-barres", "Barcodes",
        "बारकोड", "条形码", "バーコード"
    ),
    "Preços em folha Carta": (
        "Prices on Letter sheet", "Precios en hoja Carta", "Цены на листе Letter",
        "الأسعار على ورق Letter", "Prix sur feuille Lettre", "Preise auf Letter-Bogen",
        "लेटर शीट पर कीमतें", "Letter 纸价格标签", "レター用紙価格ラベル"
    ),
    "Cartaz de oferta A4": (
        "A4 Offer poster", "Cartel de oferta A4", "Акционный плакат A4",
        "ملصق عرض A4", "Affiche promotionnelle A4", "A4-Angebotsplakat",
        "A4 ऑफर पोस्टर", "A4 促销海报", "A4 特価ポスター"
    ),
    "Lâminas e microtubos": (
        "Slides & microtubes", "Láminas y microtubos", "Стёкла и микропробирки",
        "الشرائح والأنابيب الدقيقة", "Lames et microtubes", "Objektträger & Mikroröhrchen",
        "स्लाइड और माइक्रोट्यूब", "载玻片与离心管", "スライド・マイクロチューブ"
    ),
    "Soro e farmácia": (
        "IV & pharmacy", "Suero y farmacia", "Растворы и аптека",
        "المحاليل والصيدلية", "Sérum et pharmacie", "Infusion & Apotheke",
        "सिरम और फ़ार्मेसी", "输液与药房", "輸液・薬局"
    ),
    "Mala direta": (
        "Mail merge", "Correo directo", "Почтовая рассылка",
        "البريد المباشر", "Publipostage", "Serienbrief / Adressetiketten",
        "डायरेक्ट मेल", "直邮地址标签", "宛名ラベル"
    ),
    "Envelopes e expedição": (
        "Envelopes & dispatch", "Sobres y expedición", "Конверты и отправка",
        "الأظرف والشحن", "Enveloppes et expédition", "Umschläge & Versand",
        "लिफाफे और प्रेषण", "信封与发货", "封筒・発送"
    ),
    "Crachás e identificação": (
        "Badges & ID", "Credenciales e identificación", "Бейджи и пропуска",
        "البطاقات والتعريف", "Badges et identification", "Ausweise & Kennzeichnung",
        "बैज और पहचान", "工牌与身份标识", "名札・IDカード"
    ),
    "Sacola e delivery 55 mm": (
        "Delivery & bag 55 mm", "Bolsa y delivery 55 mm", "Пакет и доставка 55 мм",
        "حقيبة وتوصيل 55 مم", "Sac et livraison 55 mm", "Beutel & Lieferung 55 mm",
        "बैग और डिलीवरी 55 मिमी", "55mm 外卖袋标签", "55mm 配達・袋ラベル"
    ),
    "Preço rápido corredor 55 mm": (
        "Quick aisle price 55 mm", "Precio rápido pasillo 55 mm", "Быстрый ценник 55 мм",
        "سعر سريع للممر 55 مم", "Prix rapide rayon 55 mm", "Schnellpreis Regal 55 mm",
        "त्वरित मूल्य 55 मिमी", "55mm 货架快价签", "55mm 店頭価格ラベル"
    ),
    "Comanda resumida 55 mm": (
        "Compact order 55 mm", "Comanda resumida 55 mm", "Компактный чек 55 мм",
        "طلب مختصر 55 مم", "Commande compacte 55 mm", "Kurzbon 55 mm",
        "संक्षिप्त ऑर्डर 55 मिमी", "55mm 简版点菜单", "55mm 簡易伝票"
    ),
    "Senha / ticket portátil 55 mm": (
        "Portable queue ticket 55 mm", "Turno portátil 55 mm", "Мобильный талон 55 мм",
        "تذكرة محمولة 55 مم", "Ticket portable 55 mm", "Tragbare Wartemarke 55 mm",
        "पोर्टेबल टिकट 55 मिमी", "55mm 便携叫号单", "55mm モバイル整理券"
    ),

    # === Calendário (calendario.pas) ===
    "Janeiro": ("January", "Enero", "Январь", "يناير", "Janvier", "Januar", "जनवरी", "一月", "1月"),
    "Fevereiro": ("February", "Febrero", "Февраль", "فبراير", "Février", "Februar", "फ़रवरी", "二月", "2月"),
    "Março": ("March", "Marzo", "Март", "مارس", "Mars", "März", "मार्च", "三月", "3月"),
    "Abril": ("April", "Abril", "Апрель", "أبريل", "Avril", "April", "अप्रैल", "四月", "4月"),
    "Maio": ("May", "Mayo", "Май", "مايو", "Mai", "Mai", "मई", "五月", "5月"),
    "Junho": ("June", "Junio", "Июнь", "يونيو", "Juin", "Juni", "जून", "六月", "6月"),
    "Julho": ("July", "Julio", "Июль", "يوليو", "Juillet", "Juli", "जुलाई", "七月", "7月"),
    "Agosto": ("August", "Agosto", "Август", "أغسطس", "Août", "August", "अगस्त", "八月", "8月"),
    "Setembro": ("September", "Septiembre", "Сентябрь", "سبتمبر", "Septembre", "September", "सितंबर", "九月", "9月"),
    "Outubro": ("October", "Octubre", "Октябрь", "أكتوبر", "Octobre", "Oktober", "अक्टूबर", "十月", "10月"),
    "Novembro": ("November", "Noviembre", "Ноябрь", "نوفمبر", "Novembre", "November", "नवंबर", "十一月", "11月"),
    "Dezembro": ("December", "Diciembre", "Декабрь", "ديسمبر", "Décembre", "Dezember", "दिसंबर", "十二月", "12月"),
    "DOMINGO": ("SUNDAY", "DOMINGO", "ВОСКРЕСЕНЬЕ", "الأحد", "DIMANCHE", "SONNTAG", "रविवार", "星期日", "日曜日"),
    "SEGUNDA": ("MONDAY", "LUNES", "ПОНЕДЕЛЬНИК", "الاثنين", "LUNDI", "MONTAG", "सोमवार", "星期一", "月曜日"),
    "TERÇA": ("TUESDAY", "MARTES", "ВТОРНИК", "الثلاثاء", "MARDI", "DIENSTAG", "मंगलवार", "星期二", "火曜日"),
    "QUARTA": ("WEDNESDAY", "MIÉRCOLES", "СРЕДА", "الأربعاء", "MERCREDI", "MITTWOCH", "बुधवार", "星期三", "水曜日"),
    "QUINTA": ("THURSDAY", "JUEVES", "ЧЕТВЕРГ", "الخميس", "JEUDI", "DONNERSTAG", "गुरुवार", "星期四", "木曜日"),
    "SEXTA": ("FRIDAY", "VIERNES", "ПЯТНИЦА", "الجمعة", "VENDREDI", "FREITAG", "शुक्रवार", "星期五", "金曜日"),
    "SÁBADO": ("SATURDAY", "SÁBADO", "СУББОТА", "السبت", "SAMEDI", "SAMSTAG", "शनिवार", "星期六", "土曜日"),
    "1. Visual & Empresa": (
        "1. Visual & Company", "1. Visual y Empresa", "1. Вид и компания",
        "1. المظهر والشركة", "1. Visuel & Entreprise", "1. Optik & Firma",
        "1. विज़ुअल और कंपनी", "1. 外观与公司", "1. デザイン・会社"
    ),
    "2. Eventos do Calendário": (
        "2. Calendar Events", "2. Eventos del calendario", "2. События календаря",
        "2. أحداث التقويم", "2. Événements du calendrier", "2. Kalendertermine",
        "2. कैलेंडर इवेंट्स", "2. 日历日程", "2. カレンダーイベント"
    ),
    "Calendário %s %d": (
        "Calendar %s %d", "Calendario %s %d", "Календарь %s %d",
        "تقويم %s %d", "Calendrier %s %d", "Kalender %s %d",
        "कैलेंडर %s %d", "%s %d 日历", "%s %d カレンダー"
    ),
    "Calendário de Atividades e Eventos": (
        "Activities and Events Calendar", "Calendario de Actividades y Eventos", "Календарь событий и мероприятий",
        "تقويم الأنشطة والأحداث", "Calendrier d'activités et d'événements", "Aktivitäts- und Veranstaltungskalender",
        "गतिविधियों और कार्यक्रमों का कैलेंडर", "活动与日程日历", "活動・イベントカレンダー"
    ),
    "Background (Imagem de Fundo):": (
        "Background (Image):", "Fondo (Imagen):", "Фон (изображение):",
        "الخلفية (صورة):", "Arrière-plan (Image) :", "Hintergrund (Bild):",
        "पृष्ठभूमि (छवि):", "背景图片：", "背景画像："
    ),
    "Nenhum logo carregado.": (
        "No logo loaded.", "Ningún logo cargado.", "Логотип не загружен.",
        "لم يتم تحميل شعار.", "Aucun logo chargé.", "Kein Logo geladen.",
        "कोई लोगो लोड नहीं है।", "未加载徽标。", "ロゴ未読み込み"
    ),
    "Informe a descrição do evento.": (
        "Please enter the event description.", "Ingrese la descripción del evento.", "Введите описание события.",
        "أدخل وصف الحدث.", "Veuillez saisir la description de l'événement.", "Bitte geben Sie eine Terminbeschreibung ein.",
        "कृपया ईवेंट का विवरण दर्ज करें।", "请输入日程描述。", "イベント内容を入力してください。"
    ),
    "Mostrar apenas eventos do mês/ano selecionado": (
        "Show only events for selected month/year", "Mostrar solo eventos del mes/año seleccionado", "Показать только события выбранного месяца/года",
        "إظهار أحداث الشهر/السنة المحددة فقط", "Afficher uniquement le mois/année sélectionné", "Nur Termine des gewählten Monats/Jahres anzeigen",
        "केवल चयनित माह/वर्ष के इवेंट दिखाएं", "仅显示所选年月的日程", "選択した年月のイベントのみ表示"
    ),
    "Escolher logo...": (
        "Choose logo...", "Elegir logo...", "Выбрать логотип...",
        "اختر الشعار...", "Choisir un logo...", "Logo wählen...",
        "लोगो चुनें...", "选择徽标...", "ロゴを選択..."
    ),
    "Remover logo": (
        "Remove logo", "Quitar logo", "Удалить логотип",
        "إزالة الشعار", "Supprimer le logo", "Logo entfernen",
        "लोगो हटाएं", "移除徽标", "ロゴを削除"
    ),
    "Novo Evento": (
        "New Event", "Nuevo Evento", "Новое событие",
        "حدث جديد", "Nouvel événement", "Neues Ereignis",
        "नया ईवेंट", "新建日程", "新規イベント"
    ),
    "Salvar": (
        "Save", "Guardar", "Сохранить",
        "حفظ", "Enregistrer", "Speichern",
        "सहेजें", "保存", "保存"
    ),
    "Excluir": (
        "Delete", "Eliminar", "Удалить",
        "حذف", "Supprimer", "Löschen",
        "हटाएं", "删除", "削除"
    ),
    "Prévia A4 (Report)": (
        "A4 Preview (Report)", "Vista previa A4", "Предпросмотр A4",
        "معاينة A4", "Aperçu A4", "A4-Vorschau",
        "A4 पूर्वावलोकन", "A4 预览", "A4 プレビュー"
    ),
    "Imprimir A4": (
        "Print A4", "Imprimir A4", "Печать A4",
        "طباعة A4", "Imprimer A4", "A4 drucken",
        "A4 प्रिंट करें", "打印 A4", "A4 印刷"
    ),
    "Salvar PNG": (
        "Save PNG", "Guardar PNG", "Сохранить PNG",
        "حفظ PNG", "Enregistrer PNG", "PNG speichern",
        "PNG सहेजें", "保存 PNG", "PNG 保存"
    ),

    # === Gerador de Recibos e Modelos HTML (notarecibo.pas) ===
    "0. Modelos": (
        "0. Templates", "0. Plantillas", "0. Шаблоны",
        "0. القوالب", "0. Modèles", "0. Vorlagen",
        "0. टेम्पलेट", "0. 模板", "0. テンプレート"
    ),
    "1. Editor Visual (Layout HTML)": (
        "1. Visual Editor (HTML Layout)", "1. Editor Visual (Diseño HTML)", "1. Визуальный редактор (HTML)",
        "1. المحرر المرئي (HTML)", "1. Éditeur Visuel (HTML)", "1. Visueller Editor (HTML)",
        "1. विज़ुअल संपादक (HTML)", "1. 可视化编辑器 (HTML)", "1. ビジュアルエディター (HTML)"
    ),
    "2. Máscara de Campos (Rótulos)": (
        "2. Field Mask (Labels)", "2. Máscara de Campos (Etiquetas)", "2. Маска полей (метки)",
        "2. قناع الحقول (التسميات)", "2. Masque de champs (Libellés)", "2. Feldmaske (Bezeichnungen)",
        "2. फ़ील्ड मास्क (लेबल)", "2. 字段掩码（标签）", "2. フィールド定義（ラベル）"
    ),
    "3. Dados do Modelo (CRUD)": (
        "3. Template Data (CRUD)", "3. Datos de la Plantilla (CRUD)", "3. Данные шаблона (CRUD)",
        "3. بيانات القالب (CRUD)", "3. Données du modèle (CRUD)", "3. Vorlagendaten (CRUD)",
        "3. टेम्पलेट डेटा (CRUD)", "3. 模板数据 (CRUD)", "3. テンプレートデータ (CRUD)"
    ),
    "Buscar modelo...": (
        "Search template...", "Buscar plantilla...", "Поиск шаблона...",
        "ابحث عن قالب...", "Rechercher un modèle...", "Vorlage suchen...",
        "टेम्पलेट खोजें...", "搜索模板...", "テンプレートを検索..."
    ),
    "Novo Modelo": (
        "New Template", "Nueva Plantilla", "Новый шаблон",
        "قالب جديد", "Nouveau modèle", "Neue Vorlage",
        "नया टेम्पलेट", "新建模板", "新規テンプレート"
    ),
    "Editar Modelo": (
        "Edit Template", "Editar Plantilla", "Редактировать шаблон",
        "تعديل القالب", "Modifier le modèle", "Vorlage bearbeiten",
        "टेम्पलेट संपादित करें", "编辑模板", "テンプレート編集"
    ),
    "Selecionar Dados": (
        "Select Data", "Seleccionar Datos", "Выбрать данные",
        "اختر البيانات", "Sélectionner données", "Daten auswählen",
        "डेटा चुनें", "选择数据", "データ選択"
    ),
    "Renomear": (
        "Rename", "Renombrar", "Переименовать",
        "إعادة تسمية", "Renommer", "Umbenennen",
        "नाम बदलें", "重命名", "名前変更"
    ),
    "Nome do Modelo": (
        "Template Name", "Nombre de la Plantilla", "Название шаблона",
        "اسم القالب", "Nom du modèle", "Vorlagenname",
        "टेम्पलेट नाम", "模板名称", "テンプレート名"
    ),
    "Rótulos Configurados": (
        "Configured Labels", "Etiquetas Configuradas", "Настроенные поля",
        "الحقول المكوّنة", "Champs configurés", "Konfigurierte Felder",
        "कॉन्फ़िगर किए गए लेबल", "已配置字段", "設定済みラベル"
    ),
    "Registros": (
        "Records", "Registros", "Записи",
        "السجلات", "Enregistrements", "Datensätze",
        "रिकॉर्ड", "记录数", "件数"
    ),
    "Cadastro": (
        "Created", "Registro", "Создан",
        "التسجيل", "Création", "Erstellt",
        "पंजीकरण", "创建时间", "登録日時"
    ),
    "Salvar Modelo": (
        "Save Template", "Guardar Plantilla", "Сохранить шаблон",
        "حفظ القالب", "Enregistrer modèle", "Vorlage speichern",
        "टेम्पलेट सहेजें", "保存模板", "テンプレート保存"
    ),
    "Salvar Máscara e Atualizar": (
        "Save Mask & Update", "Guardar Máscara y Actualizar", "Сохранить маску и обновить",
        "حفظ القناع وتحديث", "Enregistrer masque et actualiser", "Maske speichern & aktualisieren",
        "मास्क सहेजें और अपडेट करें", "保存掩码并更新", "定義を保存して更新"
    ),
    "Máscara de rótulos salva e tags atualizadas.": (
        "Label mask saved and tags updated.", "Máscara de etiquetas guardada y tags actualizados.",
        "Маска меток сохранена и теги обновлены.", "تم حفظ قناع التسميات وتحديث الوسوم.",
        "Masque enregistré et balises mises à jour.", "Feldmaske gespeichert und Tags aktualisiert.",
        "लेबल मास्क सहेजा गया और टैग अपडेट किए गए।", "字段掩码已保存，标签已更新。",
        "ラベル定義を保存しタグを更新しました。"
    ),
    "+ Abrir Outro": (
        "+ Open Another", "+ Abrir Otro", "+ Открыть ещё",
        "+ فتح آخر", "+ Ouvrir un autre", "+ Weiteres öffnen",
        "+ अन्य खोलें", "+ 打开另一个", "+ 別ウィンドウ"
    ),
    "Buscar nos registros...": (
        "Search in records...", "Buscar en los registros...", "Поиск по записям...",
        "ابحث في السجلات...", "Rechercher dans les données...", "In Datensätzen suchen...",
        "रिकॉर्ड में खोजें...", "在记录中搜索...", "レコード内を検索..."
    ),
    "Novo Registro": (
        "New Record", "Nuevo Registro", "Новая запись",
        "سجل جديد", "Nouvel enregistrement", "Neuer Datensatz",
        "नया रिकॉर्ड", "新建记录", "新規レコード"
    ),
    "Salvar Registro": (
        "Save Record", "Guardar Registro", "Сохранить запись",
        "حفظ السجل", "Enregistrer", "Datensatz speichern",
        "रिकॉर्ड सहेजें", "保存记录", "レコード保存"
    ),
    "Pré-visualizar": (
        "Preview", "Vista previa", "Предпросмотр",
        "معاينة", "Aperçu", "Vorschau",
        "पूर्वावलोकन", "预览", "プレビュー"
    ),

    # === Configurações (config.pas / config.lfm / dmbase.pas) ===
    "Configuration": (
        "Settings", "Configuración", "Настройки",
        "الإعدادات", "Configuration", "Einstellungen",
        "सेटिंग्स", "设置", "設定"
    ),
    "Data Base Connection Parameters\n\n\n\n\n ": (
        "Database Connection Parameters", "Parámetros de Conexión a la Base de Datos", "Параметры подключения к БД",
        "معلمات اتصال قاعدة البيانات", "Paramètres de connexion à la base de données", "Datenbank-Verbindungsparameter",
        "डेटाबेस कनेक्शन पैरामीटर", "数据库连接参数", "データベース接続設定"
    ),
    "DLL Library:": (
        "DLL Library:", "Biblioteca DLL:", "Библиотека DLL:",
        "مكتبة DLL:", "Bibliothèque DLL :", "DLL-Bibliothek:",
        "DLL लाइब्रेरी:", "DLL 库：", "DLL ライブラリ："
    ),
    "Data Base:": (
        "Database:", "Base de Datos:", "База данных:",
        "قاعدة البيانات:", "Base de données :", "Datenbank:",
        "डेटाबेस:", "数据库：", "データベース："
    ),
    "DEL DB": (
        "DEL DB", "BORRAR BD", "УДАЛИТЬ БД",
        "حذف القاعدة", "SUPPR. BD", "DB LÖSCHEN",
        "DB हटाएं", "删除数据库", "DB 削除"
    ),
    "Database Operations:": (
        "Database Operations:", "Operaciones de Base de Datos:", "Операции с БД:",
        "عمليات قاعدة البيانات:", "Opérations base de données :", "Datenbankaktionen:",
        "डेटाबेस क्रियाएं:", "数据库操作：", "データベース操作："
    ),
    "Print Setup:": (
        "Print Setup:", "Configuración de Impresión:", "Настройка печати:",
        "إعداد الطباعة:", "Configuration d'impression :", "Druckereinrichtung:",
        "प्रिंट सेटअप:", "打印设置：", "印刷設定："
    ),
    "Print Setup": (
        "Print Setup", "Configurar Impresión", "Настройка печати",
        "إعداد الطباعة", "Configurer l'impression", "Drucker einrichten",
        "प्रिंट सेटअप", "打印设置", "印刷設定"
    ),
    "Sender": (
        "Sender", "Remitente", "Отправитель",
        "المرسل", "Expéditeur", "Absender",
        "प्रेषक", "发件人", "差出人"
    ),
    "Company or Person:": (
        "Company or Person:", "Empresa o Persona:", "Компания или лицо:",
        "الشركة أو الشخص:", "Entreprise ou personne :", "Firma oder Person:",
        "कंपनी या व्यक्ति:", "公司或个人：", "会社名または氏名："
    ),
    "Address:": (
        "Address:", "Dirección:", "Адрес:",
        "العنوان:", "Adresse :", "Adresse:",
        "पता:", "地址：", "住所："
    ),
    "Save": (
        "Save", "Guardar", "Сохранить",
        "حفظ", "Enregistrer", "Speichern",
        "सहेजें", "保存", "保存"
    ),
    "Close": (
        "Close", "Cerrar", "Закрыть",
        "إغلاق", "Fermer", "Schließen",
        "बंद करें", "关闭", "閉じる"
    ),
    "Database deleted": (
        "Database deleted", "Base de datos eliminada", "База данных удалена",
        "تم حذف قاعدة البيانات", "Base de données supprimée", "Datenbank gelöscht",
        "डेटाबेस हटाया गया", "数据库已删除", "データベースを削除しました"
    ),
    "Database not exist!": (
        "Database does not exist!", "¡La base de datos no existe!", "База данных не существует!",
        "قاعدة البيانات غير موجودة!", "La base de données n'existe pas !", "Datenbank existiert nicht!",
        "डेटाबेस मौजूद नहीं है!", "数据库不存在！", "データベースが存在しません！"
    ),
    "Não foi possível criar a pasta do banco de dados": (
        "Could not create database folder", "No se pudo crear la carpeta de la base de datos", "Не удалось создать папку базы данных",
        "تعذر إنشاء مجلد قاعدة البيانات", "Impossible de créer le dossier de la base de données", "Datenbankordner konnte nicht erstellt werden",
        "डेटाबेस फ़ोल्डर नहीं बनाया जा सका", "无法创建数据库文件夹", "データベースフォルダを作成できませんでした"
    ),
    "Configurando...": (
        "Configuring...", "Configurando...", "Настройка...",
        "جارٍ التكوين...", "Configuration...", "Wird konfiguriert...",
        "कॉन्फ़िगर किया जा रहा है...", "正在配置...", "設定中..."
    ),
    "Biblioteca SQLite não encontrada. Configurando...": (
        "SQLite library not found. Configuring...", "Biblioteca SQLite no encontrada. Configurando...",
        "Библиотека SQLite не найдена. Настройка...", "لم يتم العثور على مكتبة SQLite. جارٍ التكوين...",
        "Bibliothèque SQLite introuvable. Configuration...", "SQLite-Bibliothek nicht gefunden. Konfiguration...",
        "SQLite लाइब्रेरी नहीं मिली। कॉन्फ़िगर किया जा रहा है...", "未找到 SQLite 库，正在配置...",
        "SQLiteライブラリが見つかりません。設定画面を開きます..."
    ),
    "Falha ao conectar ao banco de dados": (
        "Failed to connect to database", "Error al conectar con la base de datos", "Ошибка подключения к базе данных",
        "فشل الاتصال بقاعدة البيانات", "Échec de connexion à la base de données", "Verbindung zur Datenbank fehlgeschlagen",
        "डेटाबेस से कनेक्ट करने में विफल", "连接数据库失败", "データベースへの接続に失敗しました"
    ),
    "Falha ao conectar ao banco de dados: ": (
        "Failed to connect to database: ", "Error al conectar con la base de datos: ", "Ошибка подключения к БД: ",
        "فشل الاتصال بقاعدة البيانات: ", "Échec de connexion à la base : ", "Datenbankverbindungsfehler: ",
        "डेटाबेस से कनेक्ट करने में विफल: ", "连接数据库失败：", "データベース接続エラー: "
    ),
    "Importação do CSV de produtos concluída com sucesso.": (
        "Product CSV import completed successfully.", "Importación del CSV de productos completada con éxito.",
        "Импорт CSV товаров успешно завершён.", "تم استيراد ملف CSV للمنتجات بنجاح.",
        "Importation CSV des produits terminée avec succès.", "CSV-Produktimport erfolgreich abgeschlossen.",
        "उत्पाद CSV आयात सफलतापूर्वक पूर्ण हुआ।", "产品 CSV 导入成功。", "商品CSVのインポートが完了しました。"
    ),
    "Importação do CSV realizada com sucesso.": (
        "CSV import completed successfully.", "Importación del CSV realizada con éxito.",
        "Импорт CSV выполнен успешно.", "تم استيراد ملف CSV بنجاح.",
        "Importation CSV réussie.", "CSV-Import erfolgreich.",
        "CSV आयात सफलतापूर्वक संपन्न हुआ।", "CSV 导入成功。", "CSVインポートが完了しました。"
    ),
    "A importação do CSV terminou com erros em alguns registros.": (
        "CSV import finished with errors on some records.", "La importación del CSV terminó con errores en algunos registros.",
        "Импорт CSV завершён с ошибками в некоторых записях.", "انتهى استيراد CSV مع أخطاء في بعض السجلات.",
        "L'importation CSV s'est terminée avec des erreurs sur certains enregistrements.", "CSV-Import mit Fehlern bei einigen Datensätzen beendet.",
        "CSV आयात कुछ रिकॉर्ड में त्रुटियों के साथ समाप्त हुआ।", "CSV 导入完成，但部分记录出错。", "CSVインポート完了（一部レコードにエラーあり）。"
    ),
    "Layout CSV not valid!": (
        "Invalid CSV layout!", "¡Diseño de CSV no válido!", "Недопустимый формат CSV!",
        "تنسيق CSV غير صالح!", "Format CSV invalide !", "Ungültiges CSV-Layout!",
        "अमान्य CSV लेआउट!", "CSV 格式无效！", "CSVレイアウトが無効です！"
    ),
    "Fail in Import CSV": (
        "Failed to import CSV", "Error al importar CSV", "Ошибка импорта CSV",
        "فشل استيراد CSV", "Échec de l'importation CSV", "CSV-Import fehlgeschlagen",
        "CSV आयात विफल", "CSV 导入失败", "CSVインポートに失敗しました"
    ),

    # === Gerenciador de Tabelas & CRUD (tabelafinalidade / crudfinalidade) ===
    "Cadastros — Tabelas de apoio das etiquetas": (
        "Records — Label Support Tables", "Registros — Tablas de apoyo", "Справочники — Таблицы этикеток",
        "السجلات — الجداول الداعمة للملصقات", "Données — Tables des étiquettes", "Stammdaten — Etiketten-Tabellen",
        "रिकॉर्ड — लेबल सहायक तालिकाएं", "数据管理 — 标签支持表", "データ管理 — ラベル用テーブル"
    ),
    "As tabelas guardam os registros usados na emissão de cada modelo de etiqueta.": (
        "Tables store the records used when printing each label template.",
        "Las tablas guardan los registros usados en cada modelo de etiqueta.",
        "В таблицах хранятся записи, используемые для печати каждого шаблона этикеток.",
        "تحتفظ الجداول بالسجلات المستخدمة عند طباعة كل قالب ملصق.",
        "Les tables stockent les données utilisées pour chaque modèle d'étiquette.",
        "Die Tabellen speichern die Datensätze für jedes Etikettenmodell.",
        "तालिकाएं प्रत्येक लेबल टेम्पलेट को प्रिंट करने के लिए उपयोग किए जाने वाले रिकॉर्ड सहेजती हैं।",
        "数据表保存用于打印各类标签模板的记录。",
        "テーブルには各ラベルテンプレートで使用するレコードが保存されます。"
    ),
    "Localizar tabela:": (
        "Find table:", "Buscar tabla:", "Найти таблицу:",
        "بحث عن جدول:", "Rechercher table :", "Tabelle suchen:",
        "तालिका खोजें:", "查找数据表：", "テーブル検索："
    ),
    "Abrir registros": (
        "Open records", "Abrir registros", "Открыть записи",
        "فتح السجلات", "Ouvrir les données", "Datensätze öffnen",
        "रिकॉर्ड खोलें", "打开记录", "レコードを開く"
    ),
    "Importar CSV...": (
        "Import CSV...", "Importar CSV...", "Импорт CSV...",
        "استيراد CSV...", "Importer CSV...", "CSV importieren...",
        "CSV आयात करें...", "导入 CSV...", "CSV インポート..."
    ),
    "Exportar CSV...": (
        "Export CSV...", "Exportar CSV...", "Экспорт CSV...",
        "تصدير CSV...", "Exporter CSV...", "CSV exportieren...",
        "CSV निर्यात करें...", "导出 CSV...", "CSV エクスポート..."
    ),
    "Supermercado / Varejo": (
        "Supermarket / Retail", "Supermercado / Comercio", "Супермаркет / Розница",
        "السوبرماركت / التجزئة", "Supermarché / Commerce", "Supermarkt / Einzelhandel",
        "सुपरमार्केट / खुदरा", "超市 / 零售", "スーパー・小売"
    ),
    "Laboratório": (
        "Laboratory", "Laboratorio", "Лаборатория",
        "المختبر", "Laboratoire", "Labor",
        "प्रयोगशाला", "实验室", "検査室・ラボ"
    ),
    "Hospital & Farmácia": (
        "Hospital & Pharmacy", "Hospital y Farmacia", "Больница и аптека",
        "المستشفى والصيدلية", "Hôpital & Pharmacie", "Klinik & Apotheke",
        "अस्पताल और फ़ार्मेसी", "医院与药房", "病院・薬局"
    ),
    "Logística / Envio": (
        "Logistics / Shipping", "Logística / Envío", "Логистика / Доставка",
        "اللوجستيات / الشحن", "Logistique / Expédition", "Logistik / Versand",
        "लॉजिस्टिक्स / शिपिंग", "物流 / 发货", "物流・発送"
    ),
    "Crachás": (
        "Badges", "Credenciales", "Бейджи",
        "البطاقات", "Badges", "Ausweise",
        "बैज", "工牌 / 证件", "名札・IDカード"
    ),
    "Atendimento (Comanda / Senha)": (
        "Service (Orders / Queue)", "Atención (Comandas / Turnos)", "Обслуживание (заказы / очередь)",
        "الخدمة (الطلبات / الدور)", "Service (Commandes / Tickets)", "Service (Bestellungen / Marken)",
        "सेवा (ऑर्डर / कतार)", "服务（点单 / 叫号）", "接客（注文・整理券）"
    ),
    "QR Code e PIX": (
        "QR Code & PIX", "QR Code y PIX", "QR-код и PIX",
        "رمز QR و PIX", "QR Code et PIX", "QR-Code & PIX",
        "QR कोड और PIX", "二维码与 PIX", "QRコード・PIX"
    ),
    "Outros": (
        "Others", "Otros", "Прочее",
        "أخرى", "Autres", "Sonstiges",
        "अन्य", "其他", "その他"
    ),
    "Clássicos": (
        "Classic", "Clásicos", "Классические",
        "الكلاسيكية", "Classiques", "Klassisch",
        "क्लासिक", "经典", "クラシック"
    ),
    "Gerenciar registros — ": (
        "Manage records — ", "Gestionar registros — ", "Управление записями — ",
        "إدارة السجلات — ", "Gérer les données — ", "Datensätze verwalten — ",
        "रिकॉर्ड प्रबंधित करें — ", "管理记录 — ", "レコード管理 — "
    ),
    "Novo": ("New", "Nuevo", "Создать", "جديد", "Nouveau", "Neu", "नया", "新建", "新規"),
    "Cancelar": ("Cancel", "Cancelar", "Отмена", "إلغاء", "Annuler", "Abbrechen", "रद्द करें", "取消", "キャンセル"),
    "Fechar": ("Close", "Cerrar", "Закрыть", "إغلاق", "Fermer", "Schließen", "बंद करें", "關閉", "閉じる"),
    "Buscar": ("Search", "Buscar", "Поиск", "بحث", "Rechercher", "Suchen", "खोजें", "搜索", "検索"),
    "Limpar": ("Clear", "Limpiar", "Очистить", "مسح", "Effacer", "Leeren", "साफ़ करें", "清空", "クリア"),
    "Pesquisar:": ("Search:", "Buscar:", "Поиск:", "بحث:", "Rechercher :", "Suchen:", "खोजें:", "搜索：", "検索："),
    "Mais ▾": ("More ▾", "Más ▾", "Ещё ▾", "المزيد ▾", "Plus ▾", "Mehr ▾", "अधिक ▾", "更多 ▾", "その他 ▾"),
    "Importar CSV": ("Import CSV", "Importar CSV", "Импорт CSV", "استيراد CSV", "Importer CSV", "CSV importieren", "CSV आयात", "导入 CSV", "CSV取込"),
    "Exportar CSV": ("Export CSV", "Exportar CSV", "Экспорт CSV", "تصدير CSV", "Exporter CSV", "CSV exportieren", "CSV निर्यात", "导出 CSV", "CSV出力"),
    "Limpar tabela": ("Clear table", "Vaciar tabla", "Очистить таблицу", "مسح الجدول", "Vider la table", "Tabelle leeren", "तालिका साफ़ करें", "清空表", "テーブルを空にする"),
    "Usar na Emissão": ("Use in Label", "Usar en Emisión", "Использовать в печати", "استخدام في الطباعة", "Utiliser pour imprimer", "Zum Drucken verwenden", "लेबल में उपयोग करें", "用于打印", "印刷に使用"),
    "Registro salvo com sucesso!": (
        "Record saved successfully!", "¡Registro guardado con éxito!", "Запись успешно сохранена!",
        "تم حفظ السجل بنجاح!", "Enregistrement sauvegardé !", "Datensatz erfolgreich gespeichert!",
        "रिकॉर्ड सफलतापूर्वक सहेजा गया!", "记录保存成功！", "レコードを保存しました！"
    ),
    "Registro excluido com sucesso.": (
        "Record deleted successfully.", "Registro eliminado con éxito.", "Запись успешно удалена.",
        "تم حذف السجل بنجاح.", "Enregistrement supprimé.", "Datensatz gelöscht.",
        "रिकॉर्ड सफलतापूर्वक हटाया गया।", "记录已删除。", "レコードを削除しました。"
    ),
    "Confirmar Exclusão": ("Confirm Deletion", "Confirmar Eliminación", "Подтвердить удаление", "تأكيد الحذف", "Confirmer la suppression", "Löschen bestätigen", "हटाने की पुष्टि करें", "确认删除", "削除の確認"),
    "Confirmar exclusão": ("Confirm deletion", "Confirmar eliminación", "Подтвердить удаление", "تأكيد الحذف", "Confirmer la suppression", "Löschen bestätigen", "हटाने की पुष्टि करें", "确认删除", "削除の確認"),
    "Atenção": ("Attention", "Atención", "Внимание", "تنبيه", "Attention", "Achtung", "ध्यान दें", "注意", "注意"),

    # === Wizard e Saída de Impressão (wizardimpressao / saidaimpressora) ===
    "Wizard de Impressão": (
        "Print Wizard", "Asistente de Impresión", "Мастер печати",
        "معالج الطباعة", "Assistant d'impression", "Druckassistent",
        "प्रिंट विज़ार्ड", "打印向导", "印刷ウィザード"
    ),
    "Emissão de Etiquetas — Assistente em 3 Etapas": (
        "Label Printing — 3-Step Wizard", "Emisión de Etiquetas — Asistente en 3 Pasos", "Печать этикеток — мастер из 3 шагов",
        "طباعة الملصقات — معالج من 3 خطوات", "Impression d'étiquettes — Assistant en 3 étapes", "Etikettendruck — 3-Schritte-Assistent",
        "लेबल प्रिंटिंग — 3-चरणीय विज़ार्ड", "标签打印 — 3步向导", "ラベル印刷 — 3ステップウィザード"
    ),
    "Passo 1": ("Step 1", "Paso 1", "Шаг 1", "الخطوة 1", "Étape 1", "Schritt 1", "चरण 1", "第 1 步", "ステップ 1"),
    "Passo 2": ("Step 2", "Paso 2", "Шаг 2", "الخطوة 2", "Étape 2", "Schritt 2", "चरण 2", "第 2 步", "ステップ 2"),
    "Passo 3": ("Step 3", "Paso 3", "Шаг 3", "الخطوة 3", "Étape 3", "Schritt 3", "चरण 3", "第 3 步", "ステップ 3"),
    "< Voltar": ("< Back", "< Atrás", "< Назад", "< رجوع", "< Précédent", "< Zurück", "< पीछे", "< 上一步", "< 戻る"),
    "Avançar >": ("Next >", "Siguiente >", "Далее >", "التالي >", "Suivant >", "Weiter >", "आगे >", "下一步 >", "次へ >"),
    "Imprimir": ("Print", "Imprimir", "Печать", "طباعة", "Imprimer", "Drucken", "प्रिंट करें", "打印", "印刷"),
    "Marcar Todos": ("Select All", "Marcar Todos", "Выбрать все", "تحديد الكل", "Tout cocher", "Alle auswählen", "सभी चुनें", "全选", "すべて選択"),
    "Marcar todos": ("Select all", "Marcar todos", "Выбрать все", "تحديد الكل", "Tout cocher", "Alle auswählen", "सभी चुनें", "全选", "すべて選択"),
    "Desmarcar Todos": ("Unselect All", "Desmarcar Todos", "Снять выделение", "إلغاء تحديد الكل", "Tout décocher", "Alle abwählen", "सभी अचयनित करें", "取消全选", "すべて解除"),
    "Desmarcar todos": ("Unselect all", "Desmarcar todos", "Снять выделение", "إلغاء تحديد الكل", "Tout décocher", "Alle abwählen", "सभी अचयनित करें", "取消全选", "すべて解除"),
    "Inverter seleção": ("Invert selection", "Invertir selección", "Инвертировать выбор", "عكس التحديد", "Inverser la sélection", "Auswahl umkehren", "चयन उलटें", "反选", "選択を反転"),
    "Filtrar": ("Filter", "Filtrar", "Фильтр", "تصفية", "Filtrer", "Filtern", "फ़िल्टर", "筛选", "絞り込み"),
    "Limpar filtro": ("Clear filter", "Limpiar filtro", "Сбросить фильтр", "مسح التصفية", "Effacer le filtre", "Filter löschen", "फ़िल्टर साफ़ करें", "清除筛选", "フィルター解除"),
    "Padrão Windows (driver instalado)": (
        "Windows Default (installed driver)", "Predeterminado Windows (controlador)", "Стандартный Windows (драйвер)",
        "افتراضي Windows (برنامج التشغيل)", "Windows par défaut (pilote installé)", "Windows-Standard (installierter Treiber)",
        "Windows डिफ़ॉल्ट (इंस्टॉल ड्राइवर)", "Windows 默认（已安装驱动）", "Windows標準（インストール済みドライバ）"
    ),
    "ESC/POS (térmica de bobina)": (
        "ESC/POS (thermal roll)", "ESC/POS (térmica de rollo)", "ESC/POS (рулонный термо)",
        "ESC/POS (لفة حرارية)", "ESC/POS (thermique bobine)", "ESC/POS (Thermorolle)",
        "ESC/POS (थर्मल रोल)", "ESC/POS（热敏纸卷）", "ESC/POS（サーマルロール）"
    ),
    "ZPL (Zebra)": ("ZPL (Zebra)", "ZPL (Zebra)", "ZPL (Zebra)", "ZPL (Zebra)", "ZPL (Zebra)", "ZPL (Zebra)", "ZPL (Zebra)", "ZPL (Zebra)", "ZPL (Zebra)"),
    "EPL (Zebra / Eltron)": ("EPL (Zebra / Eltron)", "EPL (Zebra / Eltron)", "EPL (Zebra / Eltron)", "EPL (Zebra / Eltron)", "EPL (Zebra / Eltron)", "EPL (Zebra / Eltron)", "EPL (Zebra / Eltron)", "EPL (Zebra / Eltron)", "EPL (Zebra / Eltron)"),
    "TSPL (TSC / Argox / Elgin)": ("TSPL (TSC / Argox / Elgin)", "TSPL (TSC / Argox / Elgin)", "TSPL (TSC / Argox / Elgin)", "TSPL (TSC / Argox / Elgin)", "TSPL (TSC / Argox / Elgin)", "TSPL (TSC / Argox / Elgin)", "TSPL (TSC / Argox / Elgin)", "TSPL (TSC / Argox / Elgin)", "TSPL (TSC / Argox / Elgin)"),
    "Serial / USB-Serial": ("Serial / USB-Serial", "Serie / USB-Serie", "Последовательный / USB-Serial", "تسلسلي / USB-Serial", "Série / USB-Série", "Seriell / USB-Seriell", "सीरियल / USB-सीरियल", "串口 / USB转串口", "シリアル / USBシリアル"),
    "Rede TCP/IP": ("TCP/IP Network", "Red TCP/IP", "Сеть TCP/IP", "شبكة TCP/IP", "Réseau TCP/IP", "TCP/IP-Netzwerk", "TCP/IP नेटवर्क", "TCP/IP 网络", "TCP/IP ネットワーク"),

    # === QR Code e Mercado Livre e Etiquetas ===
    "Conteúdo Digital: QR Code (Manuais e Vídeos)": (
        "Digital Content: QR Code (Manuals & Videos)", "Contenido Digital: QR Code (Manuales y Vídeos)",
        "Цифровой контент: QR-код (инструкции и видео)", "محتوى رقمي: رمز QR (أدلة وفيديو)",
        "Contenu Numérique : QR Code (Manuels et Vidéos)", "Digitale Inhalte: QR-Code (Handbücher & Videos)",
        "डिजिटल सामग्री: QR कोड (मैनुअल और वीडियो)", "数字内容：二维码（手册与视频）", "デジタルコンテンツ：QRコード（マニュアル・動画）"
    ),
    "Salvar imagem PNG": (
        "Save PNG image", "Guardar imagen PNG", "Сохранить PNG",
        "حفظ صورة PNG", "Enregistrer image PNG", "PNG-Bild speichern",
        "PNG छवि सहेजें", "保存 PNG 图片", "PNG画像を保存"
    ),
    "Imprimir Gráfico (Windows)": (
        "Print Graphics (Windows)", "Imprimir Gráfico (Windows)", "Графическая печать (Windows)",
        "طباعة رسومية (Windows)", "Impression graphique (Windows)", "Grafikdruck (Windows)",
        "ग्राफ़िक्स प्रिंट (Windows)", "图形打印 (Windows)", "グラフィック印刷 (Windows)"
    ),
    "Imprimir Direto (POS / ZPL)": (
        "Direct Print (POS / ZPL)", "Imprimir Directo (POS / ZPL)", "Прямая печать (POS / ZPL)",
        "طباعة مباشرة (POS / ZPL)", "Impression directe (POS / ZPL)", "Direktdruck (POS / ZPL)",
        "डायरेक्ट प्रिंट (POS / ZPL)", "直接打印 (POS / ZPL)", "ダイレクト印刷 (POS / ZPL)"
    ),
    "Pré-visualizar / Imprimir Folha Pimaco": (
        "Preview / Print Pimaco Sheet", "Previsualizar / Imprimir Hoja Pimaco", "Предпросмотр / Печать листа Pimaco",
        "معاينة / طباعة ورقة Pimaco", "Aperçu / Imprimer Feuille Pimaco", "Vorschau / Pimaco-Bogen drucken",
        "Pimaco शीट पूर्वावलोकन / प्रिंट", "预览 / 打印 Pimaco 整页标签", "Pimaco用紙プレビュー / 印刷"
    ),
    "Pré-visualizar (FortesReport)": (
        "Preview (FortesReport)", "Vista previa (FortesReport)", "Предпросмотр (FortesReport)",
        "معاينة (FortesReport)", "Aperçu (FortesReport)", "Vorschau (FortesReport)",
        "पूर्वावलोकन (FortesReport)", "预览 (FortesReport)", "プレビュー (FortesReport)"
    ),
    "Mercado Livre · importar etiqueta de envio": (
        "Mercado Livre · import shipping label", "Mercado Libre · importar etiqueta de envío",
        "Mercado Livre · импорт транспортной этикетки", "Mercado Livre · استيراد ملصق الشحن",
        "Mercado Livre · importer étiquette d'envoi", "Mercado Livre · Versandetikett importieren",
        "Mercado Livre · शिपिंग लेबल आयात करें", "Mercado Livre · 导入发货标签", "Mercado Livre · 配送ラベル取込"
    ),
    "Importar arquivo de etiqueta": (
        "Import label file", "Importar archivo de etiqueta", "Импортировать файл этикетки",
        "استيراد ملف الملصق", "Importer fichier d'étiquette", "Etikettendatei importieren",
        "लेबल फ़ाइल आयात करें", "导入标签文件", "ラベルファイルを取込"
    ),
    "Abrir PDF para conferir e imprimir": (
        "Open PDF to check and print", "Abrir PDF para revisar e imprimir", "Открыть PDF для проверки и печати",
        "فتح PDF للمراجعة والطباعة", "Ouvrir le PDF pour vérifier et imprimer", "PDF zum Prüfen und Drucken öffnen",
        "जांचने और प्रिंट करने के लिए PDF खोलें", "打开 PDF 核对并打印", "PDFを開いて確認・印刷"
    ),
    "Enviar ZPL à impressora Zebra": (
        "Send ZPL to Zebra printer", "Enviar ZPL a impresora Zebra", "Отправить ZPL на принтер Zebra",
        "إرسال ZPL إلى طابعة Zebra", "Envoyer ZPL à l'imprimante Zebra", "ZPL an Zebra-Drucker senden",
        "Zebra प्रिंटर पर ZPL भेजें", "发送 ZPL 到 Zebra 打印机", "ZebraプリンターへZPL送信"
    ),
    "Pulseira de bebê — Zebra — 25 × 285,03 mm": (
        "Baby wristband — Zebra — 25 × 285.03 mm", "Pulsera de bebé — Zebra — 25 × 285,03 mm",
        "Браслет для младенца — Zebra — 25 × 285,03 мм", "سوار مولود — Zebra — 25 × 285.03 مم",
        "Bracelet bébé — Zebra — 25 × 285,03 mm", "Baby-Armband — Zebra — 25 × 285,03 mm",
        "शिशु रिस्टबैंड — Zebra — 25 × 285.03 मिमी", "婴儿腕带 — Zebra — 25 × 285.03 mm",
        "新生児リストバンド — Zebra — 25 × 285.03 mm"
    ),
    "Despacho médico e laboratorial — 100 × 150 mm": (
        "Medical & lab dispatch — 100 × 150 mm", "Despacho médico y laboratorio — 100 × 150 mm",
        "Медицинская отправка — 100 × 150 мм", "إرسال طبي ومختبري — 100 × 150 مم",
        "Expédition médicale et labo — 100 × 150 mm", "Medizinischer & Labor-Versand — 100 × 150 mm",
        "चिकित्सा और लैब प्रेषण — 100 × 150 मिमी", "医疗与实验室发货 — 100 × 150 mm",
        "医療・検査出荷ラベル — 100 × 150 mm"
    ),
    "Exame laboratorial — 51 × 25 mm": (
        "Laboratory test — 51 × 25 mm", "Examen de laboratorio — 51 × 25 mm",
        "Лабораторный анализ — 51 × 25 мм", "فحص مختبري — 51 × 25 مم",
        "Examen de laboratoire — 51 × 25 mm", "Labortest — 51 × 25 mm",
        "प्रयोगशाला परीक्षण — 51 × 25 मिमी", "实验室检验 — 51 × 25 mm",
        "臨床検査ラベル — 51 × 25 mm"
    ),
    "Passo 1 de 3 — Impressora e Tamanho da Etiqueta": (
        "Step 1 of 3 — Printer & Label Size", "Paso 1 de 3 — Impresora y Tamaño",
        "Шаг 1 из 3 — Принтер и размер этикетки", "الخطوة 1 من 3 — الطابعة وحجم الملصق",
        "Étape 1 sur 3 — Imprimante et taille", "Schritt 1 von 3 — Drucker & Etikettengröße",
        "चरण 1 / 3 — प्रिंटर और लेबल आकार", "第 1 步（共 3 步）— 打印机与标签尺寸", "ステップ 1 / 3 — プリンターとラベルサイズ"
    ),
    "Passo 2 de 3 — Dados, Cadastro (CRUD) e Seleção de Itens": (
        "Step 2 of 3 — Data, Records (CRUD) & Selection", "Paso 2 de 3 — Datos, Registro (CRUD) y Selección",
        "Шаг 2 из 3 — Данные, справочник (CRUD) и выбор", "الخطوة 2 من 3 — البيانات والسجلات والاختيار",
        "Étape 2 sur 3 — Données, gestion (CRUD) et sélection", "Schritt 2 von 3 — Daten, Verwaltung & Auswahl",
        "चरण 2 / 3 — डेटा, रिकॉर्ड (CRUD) और चयन", "第 2 步（共 3 步）— 数据、管理与选择", "ステップ 2 / 3 — データ登録と項目選択"
    ),
    "Passo 3 de 3 — Pré-visualização e Impressão": (
        "Step 3 of 3 — Preview & Print", "Paso 3 de 3 — Vista previa e Impresión",
        "Шаг 3 из 3 — Предпросмотр и печать", "الخطوة 3 من 3 — المعاينة والطباعة",
        "Étape 3 sur 3 — Aperçu et impression", "Schritt 3 von 3 — Vorschau & Druck",
        "चरण 3 / 3 — पूर्वावलोकन और प्रिंट", "第 3 步（共 3 步）— 预览与打印", "ステップ 3 / 3 — プレビューと印刷"
    ),
    "1. Tipo de Impressora:": (
        "1. Printer Type:", "1. Tipo de Impresora:", "1. Тип принтера:",
        "1. نوع الطابعة:", "1. Type d'imprimante :", "1. Druckertyp:",
        "1. प्रिंटर प्रकार:", "1. 打印机类型：", "1. プリンターの種類："
    ),
    "2. Modelo e Tamanho da Etiqueta:": (
        "2. Label Model & Size:", "2. Modelo y Tamaño de Etiqueta:", "2. Модель и размер этикетки:",
        "2. نموذج وحجم الملصق:", "2. Modèle et taille de l'étiquette :", "2. Etikettenmodell & -größe:",
        "2. लेबल मॉडल और आकार:", "2. 标签型号与尺寸：", "2. ラベルモデルとサイズ："
    ),
    "3. Configurações de Saída e Cópias:": (
        "3. Output Settings & Copies:", "3. Configuración de Salida y Copias:", "3. Настройки вывода и копии:",
        "3. إعدادات الإخراج والنسخ:", "3. Paramètres de sortie et copies :", "3. Ausgabe & Kopien:",
        "3. आउटपुट सेटिंग्स और प्रतियां:", "3. 输出设置与份数：", "3. 出力設定と部数："
    ),
    "Atualizar Lista": (
        "Refresh List", "Actualizar Lista", "Обновить список",
        "تحديث القائمة", "Actualiser la liste", "Liste aktualisieren",
        "सूची ताज़ा करें", "刷新列表", "リスト更新"
    ),
    "Salva no banco": ("Saved to DB", "Guardar en BD", "Сохранить в БД", "حفظ في القاعدة", "Enregistrer en BD", "In DB speichern", "DB में सहेजें", "保存到数据库", "DBに保存"),
    "Salvar na tabela": (
        "Save to table", "Guardar en tabla", "Сохранить в таблицу",
        "حفظ في الجدول", "Enregistrer dans la table", "In Tabelle speichern",
        "तालिका में सहेजें", "保存到数据表", "テーブルに保存"
    ),
    "Novo registro": (
        "New record", "Nuevo registro", "Новая запись",
        "سجل جديد", "Nouvel enregistrement", "Neuer Datensatz",
        "नया रिकॉर्ड", "新建记录", "新規レコード"
    ),
    "Linha inicial na folha:": (
        "Start row on sheet:", "Fila inicial en hoja:", "Начальная строка на листе:",
        "الصف الأول في الورقة:", "Ligne de départ :", "Startzeile auf Bogen:",
        "शीट पर प्रारंभ पंक्ति:", "纸张起始行：", "用紙の開始行："
    ),
    "Coluna inicial:": (
        "Start column:", "Columna inicial:", "Начальный столбец:",
        "العمود الأول:", "Colonne de départ :", "Startspalte:",
        "प्रारंभ स्तंभ:", "起始列：", "開始列："
    ),
    "Qtd. de etiquetas:": (
        "Label count:", "Cant. de etiquetas:", "Кол-во этикеток:",
        "عدد الملصقات:", "Nb d'étiquettes :", "Anzahl Etiketten:",
        "लेबल की संख्या:", "标签数量：", "ラベル枚数："
    ),
    "Nenhuma": ("None", "Ninguna", "Нет", "لا شيء", "Aucune", "Keine", "कोई नहीं", "无", "なし"),
    "Nenhum (branco)": ("None (white)", "Ninguno (blanco)", "Нет (белый)", "بدون (أبيض)", "Aucun (blanc)", "Keiner (weiß)", "कोई नहीं (सफ़ेद)", "无（白色）", "なし（白）"),
    "Escolher imagem...": ("Choose image...", "Elegir imagen...", "Выбрать картинку...", "اختر صورة...", "Choisir une image...", "Bild wählen...", "छवि चुनें...", "选择图片...", "画像を選択..."),
    "Nenhum registro cadastrado": ("No records registered", "No hay registros", "Записей нет", "لا توجد سجلات", "Aucun enregistrement", "Keine Datensätze", "कोई रिकॉर्ड नहीं", "暂无记录", "レコードがありません"),
    "Não há registros cadastrados para imprimir.": (
        "There are no saved records to print.", "No hay registros guardados para imprimir.", "Нет сохранённых записей для печати.",
        "لا توجد سجلات محفوظة للطباعة.", "Aucun enregistrement à imprimer.", "Keine gespeicherten Datensätze zum Drucken vorhanden.",
        "प्रिंट करने के लिए कोई रिकॉर्ड सहेजा नहीं गया है।", "没有可打印的记录。", "印刷できる登録レコードがありません。"
    ),
    "Exportação concluída": ("Export complete", "Exportación completada", "Экспорт завершён", "اكتمل التصدير", "Exportation terminée", "Export abgeschlossen", "निर्यात पूर्ण", "导出完成", "エクスポート完了"),
    "Importação concluída": ("Import complete", "Importación completada", "Импорт завершён", "اكتمل الاستيراد", "Importation terminée", "Import abgeschlossen", "आयात पूर्ण", "导入完成", "インポート完了"),
    "Tabela limpa": ("Table cleared", "Tabla vaciada", "Таблица очищена", "تم مسح الجدول", "Table vidée", "Tabelle geleert", "तालिका साफ़ हो गई", "表已清空", "テーブルをクリアしました"),
    "Confirme a troca do idioma do banco de dados para o novo idioma selecionado?": (
        "Switch the active database to the selected language?",
        "¿Cambiar la base de datos activa al idioma seleccionado?",
        "Переключить активную базу данных на выбранный язык?",
        "هل تريد تبديل قاعدة البيانات النشطة إلى اللغة المحددة؟",
        "Basculer la base de données active vers la langue sélectionnée ?",
        "Aktive Datenbank auf die gewählte Sprache umstellen?",
        "क्या सक्रिय डेटाबेस को चयनित भाषा में बदलें?",
        "是否将当前数据库切换为所选语言版本？",
        "使用中のデータベースを選択した言語版に切り替えますか？"
    ),

    # === Sufixos e títulos completos do catálogo em inicio.pas ===
    "Rolo adesivo / Ribbon": (
        "Adhesive roll / Ribbon", "Rollo adhesivo / Ribbon", "Самоклеящаяся лента / Риббон",
        "لفة لاصقة / ريبون", "Rouleau adhésif / Ruban", "Kleberolle / Farbband",
        "चिपकने वाला रोल / रिबन", "不干胶卷 / 碳带", "粘着ロール / リボン"
    ),
    " · preço por kg / litro": (
        " · price per kg / liter", " · precio por kg / litro", " · цена за кг / литр",
        " · السعر لكل كغ / لتر", " · prix au kg / litre", " · Preis pro kg / Liter",
        " · मूल्य प्रति किग्रा / लीटर", " · 每公斤/升价格", " · kg/L単価"
    ),
    " · código EAN-13": (
        " · EAN-13 barcode", " · código EAN-13", " · штрихкод EAN-13",
        " · رمز EAN-13", " · code EAN-13", " · EAN-13-Code",
        " · EAN-13 कोड", " · EAN-13 条码", " · EAN-13コード"
    ),
    " · lote e conservação": (
        " · batch & storage", " · lote y conservación", " · партия и хранение",
        " · التشغيلة والحفظ", " · lot et conservation", " · Charge & Lagerung",
        " · बैच और भंडारण", " · 批次与保存", " · ロット・保存方法"
    ),
    " · identificação de amostras": (
        " · sample identification", " · identificación de muestras", " · маркировка образцов",
        " · تعريف العينات", " · identification d'échantillons", " · Probenkennzeichnung",
        " · नमूना पहचान", " · 样本标识", " · 検体識別"
    ),
    " · posologia": (
        " · dosage", " · posología", " · дозировка",
        " · الجرعة", " · posologie", " · Dosierung",
        " · खुराक", " · 用法用量", " · 用法・用量"
    ),
    " · fracionamento": (
        " · unit dose", " · fraccionamiento", " · фасовка",
        " · التجزئة", " · fractionnement", " · Einzelabfüllung",
        " · विभाजन", " · 分装", " · 分包・小分け"
    ),
    " · identificação hospitalar": (
        " · hospital identification", " · identificación hospitalaria", " · больничная маркировка",
        " · تعريف المستشفى", " · identification hospitalière", " · Klinikkennzeichnung",
        " · अस्पताल पहचान", " · 医院标识", " · 院内識別"
    ),
    " · volumes e destinatário (100×150 mm)": (
        " · packages & recipient (100×150 mm)", " · bultos y destinatario (100×150 mm)", " · места и получатель (100×150 мм)",
        " · الطرود والمستلم (100×150 مم)", " · colis et destinataire (100×150 mm)", " · Pakete & Empfänger (100×150 mm)",
        " · पैकेज और प्राप्तकर्ता (100×150 मिमी)", " · 包裹与收件人 (100×150 mm)", " · 荷物・受取人 (100×150 mm)"
    ),
    " · 150 mm comprimento × 100 mm altura": (
        " · 150 mm length × 100 mm height", " · 150 mm largo × 100 mm alto", " · 150 мм длина × 100 мм высота",
        " · 150 مم طول × 100 مم ارتفاع", " · 150 mm long. × 100 mm haut.", " · 150 mm Länge × 100 mm Höhe",
        " · 150 मिमी लंबाई × 100 मिमी ऊंचाई", " · 150 mm 长 × 100 mm 高", " · 幅150 mm × 高さ100 mm"
    ),
    " · visitante / acompanhante": (
        " · visitor / companion", " · visitante / acompañante", " · посетитель / сопровождающий",
        " · زائر / مرافق", " · visiteur / accompagnant", " · Besucher / Begleitung",
        " · विज़िटर / अटेंडेंट", " · 访客 / 陪护", " · 来訪者・付添人"
    ),
    " · funcionário / operador": (
        " · employee / operator", " · empleado / operador", " · сотрудник / оператор",
        " · موظف / مشغّل", " · employé / opérateur", " · Mitarbeiter / Bediener",
        " · कर्मचारी / ऑपरेटर", " · 员工 / 操作员", " · 社員・担当者"
    ),
    " · identificação UN 3373": (
        " · UN 3373 identification", " · identificación UN 3373", " · маркировка UN 3373",
        " · تعريف UN 3373", " · identification UN 3373", " · Kennzeichnung UN 3373",
        " · UN 3373 पहचान", " · UN 3373 标识", " · UN 3373 識別"
    ),
    " · volumes e destinatário": (
        " · packages & recipient", " · bultos y destinatario", " · места и получатель",
        " · الطرود والمستلم", " · colis et destinataire", " · Pakete & Empfänger",
        " · पैकेज और प्राप्तकर्ता", " · 包裹与收件人", " · 荷物・受取人"
    ),
    " · expedição em bobina 80 col": (
        " · shipping on 80-col roll", " · envío en rollo 80 col", " · отправка на ленте 80 кол.",
        " · الشحن على لفة 80 عمود", " · expédition sur bobine 80 col", " · Versand auf 80-Sp.-Rolle",
        " · 80 कॉलम रोल पर शिपिंग", " · 80列热敏卷发货", " · 80桁ロール出荷"
    ),
    " · portaria / funcionário": (
        " · reception / employee", " · portería / empleado", " · проходная / сотрудник",
        " · الاستقبال / موظف", " · accueil / employé", " · Pforte / Mitarbeiter",
        " · रिसेप्शन / कर्मचारी", " · 门卫 / 员工", " · 受付・社員"
    ),
    " · amostra portátil": (
        " · portable specimen", " · muestra portátil", " · мобильный образец",
        " · عينة محمولة", " · échantillon portable", " · mobile Probe",
        " · पोर्टेबल नमूना", " · 便携样本", " · モバイル検体"
    ),
    " · beira-leito": (
        " · bedside", " · cabecera de cama", " · у постели больного",
        " · بجانب السرير", " · au chevet du patient", " · am Krankenbett",
        " · बेडसाइड", " · 床旁", " · ベッドサイド"
    ),
    " · despacho compacto": (
        " · compact dispatch", " · envío compacto", " · компактная отправка",
        " · إرسال مدمج", " · envoi compact", " · Kompaktversand",
        " · कॉम्पैक्ट प्रेषण", " · 紧凑发货", " · コンパクト発送"
    ),
    " · passe rápido": (
        " · quick pass", " · pase rápido", " · быстрый пропуск",
        " · تصريح سريع", " · passe rapide", " · Schnellausweis",
        " · त्वरित पास", " · 快速通行证", " · クイックパス"
    ),
    " · identificação compacta": (
        " · compact ID", " · identificación compacta", " · компактный бейдж",
        " · تعريف مدمج", " · identification compacte", " · kompakte Kennung",
        " · कॉम्पैक्ट पहचान", " · 紧凑标识", " · コンパクトID"
    ),
    "Tubos / comprovante coleta": (
        "Tubes / collection slip", "Tubos / comprobante", "Пробирки / квитанция",
        "أنابيب / إيصال سحب", "Tubes / reçu prélèvement", "Röhrchen / Beleg",
        "ट्यूब / संग्रह पर्ची", "采血管 / 采集凭证", "採血管・採取票"
    ),
    "Etiqueta tipo ML (80 mm)": (
        "ML-style label (80 mm)", "Etiqueta tipo ML (80 mm)", "Этикетка ML (80 мм)",
        "ملصق نوع ML (80 مم)", "Étiquette ML (80 mm)", "ML-Etikett (80 mm)",
        "ML लेबल (80 मिमी)", "ML 标签 (80 mm)", "ML型ラベル (80 mm)"
    ),
    "Crachá de operador": (
        "Operator badge", "Credencial de operador", "Бейдж оператора",
        "بطاقة المشغّل", "Badge opérateur", "Bedienungsausweis",
        "ऑपरेटर बैज", "操作员证", "オペレーター証"
    ),
    "Coleta domiciliar": (
        "Home collection", "Toma a domicilio", "Выездной забор",
        "سحب منزلي", "Prélèvement à domicile", "Hausbesuch-Entnahme",
        "होम कलेक्शन", "上门采样", "訪問採血"
    ),
    "Envio / sacola logística": (
        "Shipping / logistics bag", "Envío / bolsa logística", "Отправка / пакет",
        "شحن / حقيبة لوجستية", "Envoi / sac logistique", "Versand / Logistikbeutel",
        "शिपिंग / लॉजिस्टिक्स बैग", "发货 / 物流袋", "発送・物流袋"
    ),
    "Crachá operador": (
        "Operator badge", "Credencial operador", "Бейдж оператора",
        "بطاقة مشغّل", "Badge opérateur", "Bediener-Ausweis",
        "ऑपरेटर बैज", "操作员证", "担当者証"
    ),
    "Exclusivo Ribbon · biópsia e citologia (25×15 mm)": (
        "Ribbon Only · biopsy & cytology (25×15 mm)", "Exclusivo Ribbon · biopsia y citología (25×15 mm)", "Только Ribbon · биопсия и цитология (25×15 мм)",
        "ريبون فقط · الخزعة والخلايا (25×15 مم)", "Ruban uniquement · biopsie et cytologie (25×15 mm)", "Nur Farbband · Biopsie & Zytologie (25×15 mm)",
        "केवल रिबन · बायोप्सी और साइटोलॉजी (25×15 मिमी)", "仅碳带 · 活检与细胞学 (25×15 mm)", "リボンのみ · 生検・細胞診 (25×15 mm)"
    ),
    "Exclusivo Ribbon · hemoterapia (100×70 mm)": (
        "Ribbon Only · hemotherapy (100×70 mm)", "Exclusivo Ribbon · hemoterapia (100×70 mm)", "Только Ribbon · гемотерапия (100×70 мм)",
        "ريبون فقط · نقل الدم (100×70 مم)", "Ruban uniquement · hémothérapie (100×70 mm)", "Nur Farbband · Hämotherapie (100×70 mm)",
        "केवल रिबन · हीमोथेरेपी (100×70 मिमी)", "仅碳带 · 输血科 (100×70 mm)", "リボンのみ · 輸血 (100×70 mm)"
    ),
    "Exclusivo Ribbon · UN 3373 (100×100 mm)": (
        "Ribbon Only · UN 3373 (100×100 mm)", "Exclusivo Ribbon · UN 3373 (100×100 mm)", "Только Ribbon · UN 3373 (100×100 мм)",
        "ريبون فقط · UN 3373 (100×100 مم)", "Ruban uniquement · UN 3373 (100×100 mm)", "Nur Farbband · UN 3373 (100×100 mm)",
        "केवल रिबन · UN 3373 (100×100 मिमी)", "仅碳带 · UN 3373 (100×100 mm)", "リボンのみ · UN 3373 (100×100 mm)"
    ),
    "Exclusivo Ribbon · etiqueta durável (50×25 mm)": (
        "Ribbon Only · durable label (50×25 mm)", "Exclusivo Ribbon · etiqueta duradera (50×25 mm)", "Только Ribbon · прочная этикетка (50×25 мм)",
        "ريبون فقط · ملصق متين (50×25 مم)", "Ruban uniquement · étiquette durable (50×25 mm)", "Nur Farbband · langlebiges Etikett (50×25 mm)",
        "केवल रिबन · टिकाऊ लेबल (50×25 मिमी)", "仅碳带 · 耐用标签 (50×25 mm)", "リボンのみ · 耐久ラベル (50×25 mm)"
    ),
    "Exclusivo Ribbon/Zebra · neonatal 25 × 285 mm": (
        "Ribbon/Zebra Only · neonatal 25 × 285 mm", "Exclusivo Ribbon/Zebra · neonatal 25 × 285 mm", "Только Ribbon/Zebra · неонатальный 25 × 285 мм",
        "ريبون/زيبرا فقط · حديثي الولادة 25 × 285 مم", "Ruban/Zebra · néonatal 25 × 285 mm", "Nur Farbband/Zebra · Neugeborene 25 × 285 mm",
        "केवल रिबन/ज़ेबरा · नवजात 25 × 285 मिमी", "仅碳带/Zebra · 新生儿 25 × 285 mm", "リボン/Zebraのみ · 新生児 25 × 285 mm"
    ),
    "Exclusivo Térmica 80 col · cozinha e balcão": (
        "Thermal 80 col Only · kitchen & counter", "Exclusivo Térmica 80 col · cocina y barra", "Только Термо 80 кол. · кухня и стойка",
        "حرارية 80 عمود فقط · المطبخ", "Thermique 80 col · cuisine et comptoir", "Nur Thermo 80 Sp. · Küche & Theke",
        "केवल थर्मल 80 कॉलम · किचन और काउंटर", "仅80列热敏 · 厨房与柜台", "サーマル80桁のみ · 厨房・カウンター"
    ),
    "Exclusivo Térmica 80 col · recepção e fila": (
        "Thermal 80 col Only · reception & queue", "Exclusivo Térmica 80 col · recepción y fila", "Только Термо 80 кол. · приём и очередь",
        "حرارية 80 عمود فقط · الاستقبال والدور", "Thermique 80 col · accueil et file", "Nur Thermo 80 Sp. · Empfang & Warteschlange",
        "केवल थर्मल 80 कॉलम · रिसेप्शन और कतार", "仅80列热敏 · 接待与排队", "サーマル80桁のみ · 受付・順番待ち"
    ),
    "Exclusivo 55/58 mm · entrega compacta": (
        "55/58 mm Only · compact delivery", "Exclusivo 55/58 mm · entrega compacta", "Только 55/58 мм · компактная доставка",
        "55/58 مم فقط · توصيل مدمج", "55/58 mm uniquement · livraison compacte", "Nur 55/58 mm · Kompaktlieferung",
        "केवल 55/58 मिमी · कॉम्पैक्ट डिलीवरी", "仅55/58mm · 紧凑配送", "55/58mmのみ · コンパクト配達"
    ),
    "Exclusivo 55/58 mm · gôndola móvel": (
        "55/58 mm Only · mobile shelf", "Exclusivo 55/58 mm · góndola móvil", "Только 55/58 мм · мобильный ценник",
        "55/58 مم فقط · رف متنقل", "55/58 mm uniquement · rayon mobile", "Nur 55/58 mm · mobiles Regal",
        "केवल 55/58 मिमी · मोबाइल शेल्फ", "仅55/58mm · 移动货架", "55/58mmのみ · モバイル棚札"
    ),
    "Exclusivo 55/58 mm · pedido portátil": (
        "55/58 mm Only · portable order", "Exclusivo 55/58 mm · pedido portátil", "Только 55/58 мм · мобильный заказ",
        "55/58 مم فقط · طلب محمول", "55/58 mm uniquement · commande portable", "Nur 55/58 mm · mobile Bestellung",
        "केवल 55/58 मिमी · पोर्टेबल ऑर्डर", "仅55/58mm · 便携点单", "55/58mmのみ · 携帯注文"
    ),
    "Exclusivo 55/58 mm · portaria e fila": (
        "55/58 mm Only · gate & queue", "Exclusivo 55/58 mm · portería y fila", "Только 55/58 мм · проходная и очередь",
        "55/58 مم فقط · البوابة والدور", "55/58 mm uniquement · accueil et file", "Nur 55/58 mm · Pforte & Warteschlange",
        "केवल 55/58 मिमी · गेट और कतार", "仅55/58mm · 门卫与排队", "55/58mmのみ · 受付・順番待ち"
    ),
    "Exclusivo Papel A4 · 2 por folha (150 × 100 mm)": (
        "A4 Paper Only · 2 per sheet (150 × 100 mm)", "Exclusivo Papel A4 · 2 por hoja (150 × 100 mm)", "Только бумага A4 · 2 на листе (150 × 100 мм)",
        "ورق A4 فقط · 2 بالورقة (150 × 100 مم)", "Papier A4 uniquement · 2 par feuille (150 × 100 mm)", "Nur A4-Papier · 2 pro Blatt (150 × 100 mm)",
        "केवल A4 पेपर · प्रति शीट 2 (150 × 100 मिमी)", "仅A4纸 · 每页2张 (150 × 100 mm)", "A4用紙のみ · 1枚に2面 (150 × 100 mm)"
    ),
    "Exclusivo Papel A4 · folha A4 inteira para caixa/setor": (
        "A4 Paper Only · full A4 sheet for box/sector", "Exclusivo Papel A4 · hoja A4 entera para caja/sector", "Только бумага A4 · целый лист для ящика/отдела",
        "ورق A4 فقط · ورقة كاملة للصندوق/القسم", "Papier A4 uniquement · feuille entière boîte/service", "Nur A4-Papier · ganzes A4-Blatt für Box/Bereich",
        "केवल A4 पेपर · बॉक्स/विभाग के लिए पूरी A4 शीट", "仅A4纸 · 整页A4箱体/部门标识", "A4用紙のみ · 箱/部門向けA4全面表示"
    ),
    "Exclusivo Papel A4 · folha inteira de oferta": (
        "A4 Paper Only · full-page offer poster", "Exclusivo Papel A4 · hoja entera de oferta", "Только бумага A4 · целый лист акции",
        "ورق A4 فقط · ملصق عرض كامل", "Papier A4 uniquement · affiche promo pleine page", "Nur A4-Papier · ganzseitiges Angebotsplakat",
        "केवल A4 पेपर · पूर्ण पृष्ठ ऑफर पोस्टर", "仅A4纸 · 整页促销海报", "A4用紙のみ · 全面特価ポスター"
    ),
    "Pimaco A4255 · 27 por folha A4": ("Pimaco A4255 · 27 per A4 sheet", "Pimaco A4255 · 27 por hoja A4", "Pimaco A4255 · 27 на листе A4", "Pimaco A4255 · 27 في ورقة A4", "Pimaco A4255 · 27 par feuille A4", "Pimaco A4255 · 27 pro A4-Blatt", "Pimaco A4255 · प्रति A4 शीट 27", "Pimaco A4255 · 每张A4纸27枚", "Pimaco A4255 · A4 27面"),
    "Pimaco A4251 · 65 por folha A4": ("Pimaco A4251 · 65 per A4 sheet", "Pimaco A4251 · 65 por hoja A4", "Pimaco A4251 · 65 на листе A4", "Pimaco A4251 · 65 في ورقة A4", "Pimaco A4251 · 65 par feuille A4", "Pimaco A4251 · 65 pro A4-Blatt", "Pimaco A4251 · प्रति A4 शीट 65", "Pimaco A4251 · 每张A4纸65枚", "Pimaco A4251 · A4 65面"),
    "Pimaco 6180 · 30 por folha": ("Pimaco 6180 · 30 per sheet", "Pimaco 6180 · 30 por hoja", "Pimaco 6180 · 30 на листе", "Pimaco 6180 · 30 في الورقة", "Pimaco 6180 · 30 par feuille", "Pimaco 6180 · 30 pro Blatt", "Pimaco 6180 · प्रति शीट 30", "Pimaco 6180 · 每页30枚", "Pimaco 6180 · 1シート30面"),
    "Pimaco A4248 · 96 por folha A4": ("Pimaco A4248 · 96 per A4 sheet", "Pimaco A4248 · 96 por hoja A4", "Pimaco A4248 · 96 на листе A4", "Pimaco A4248 · 96 في ورقة A4", "Pimaco A4248 · 96 par feuille A4", "Pimaco A4248 · 96 pro A4-Blatt", "Pimaco A4248 · प्रति A4 शीट 96", "Pimaco A4248 · 每张A4纸96枚", "Pimaco A4248 · A4 96面"),
    "Pimaco A4260 · 21 por folha A4": ("Pimaco A4260 · 21 per A4 sheet", "Pimaco A4260 · 21 por hoja A4", "Pimaco A4260 · 21 на листе A4", "Pimaco A4260 · 21 في ورقة A4", "Pimaco A4260 · 21 par feuille A4", "Pimaco A4260 · 21 pro A4-Blatt", "Pimaco A4260 · प्रति A4 शीट 21", "Pimaco A4260 · 每张A4纸21枚", "Pimaco A4260 · A4 21面"),
    "Pimaco A4262 · 14 por folha A4": ("Pimaco A4262 · 14 per A4 sheet", "Pimaco A4262 · 14 por hoja A4", "Pimaco A4262 · 14 на листе A4", "Pimaco A4262 · 14 في ورقة A4", "Pimaco A4262 · 14 par feuille A4", "Pimaco A4262 · 14 pro A4-Blatt", "Pimaco A4262 · प्रति A4 शीट 14", "Pimaco A4262 · 每张A4纸14枚", "Pimaco A4262 · A4 14面"),
    "Pimaco A4268 · 4 por folha A4": ("Pimaco A4268 · 4 per A4 sheet", "Pimaco A4268 · 4 por hoja A4", "Pimaco A4268 · 4 на листе A4", "Pimaco A4268 · 4 في ورقة A4", "Pimaco A4268 · 4 par feuille A4", "Pimaco A4268 · 4 pro A4-Blatt", "Pimaco A4268 · प्रति A4 शीट 4", "Pimaco A4268 · 每张A4纸4枚", "Pimaco A4268 · A4 4面"),
    "Pimaco Carta 6182 · 14 por folha": ("Pimaco Letter 6182 · 14 per sheet", "Pimaco Carta 6182 · 14 por hoja", "Pimaco Letter 6182 · 14 на листе", "Pimaco Letter 6182 · 14 في الورقة", "Pimaco Lettre 6182 · 14 par feuille", "Pimaco Letter 6182 · 14 pro Blatt", "Pimaco लेटर 6182 · प्रति शीट 14", "Pimaco Letter 6182 · 每页14枚", "Pimaco レター 6182 · 1シート14面"),
    "Pimaco A4263 · 10 por folha A4": ("Pimaco A4263 · 10 per A4 sheet", "Pimaco A4263 · 10 por hoja A4", "Pimaco A4263 · 10 на листе A4", "Pimaco A4263 · 10 في ورقة A4", "Pimaco A4263 · 10 par feuille A4", "Pimaco A4263 · 10 pro A4-Blatt", "Pimaco A4263 · प्रति A4 शीट 10", "Pimaco A4263 · 每张A4纸10枚", "Pimaco A4263 · A4 10面"),

    # === Telas clássicas (LFM) ===
    "Cadastro de Enderecos (Direct Mail)": (
        "Address Book (Direct Mail)", "Registro de Direcciones (Correo Directo)", "Адресная книга (Direct Mail)",
        "دفتر العناوين (البريد المباشر)", "Carnet d'adresses (Publipostage)", "Adressbuch (Serienbrief)",
        "पता पुस्तिका (डायरेक्ट मेल)", "地址簿（直邮）", "住所録（ダイレクトメール）"
    ),
    "Cadastro de Rotulos / Farmacia": (
        "Labels / Pharmacy Registry", "Registro de Etiquetas / Farmacia", "Справочник этикеток / Аптека",
        "سجل الملصقات / الصيدلية", "Registre d'étiquettes / Pharmacie", "Etiketten- / Apothekenregister",
        "लेबल / फ़ार्मेसी पंजीकरण", "标签 / 药房管理", "ラベル・薬局登録"
    ),
    "Print Direct Mail": ("Print Direct Mail", "Imprimir Correo Directo", "Печать рассылки", "طباعة البريد المباشر", "Imprimer Publipostage", "Serienbrief drucken", "डायरेक्ट मेल प्रिंट करें", "打印直邮标签", "宛名印刷"),
    "Import Database Options": ("Import Database Options", "Opciones de Importación", "Параметры импорта БД", "خيارات استيراد قاعدة البيانات", "Options d'importation", "Datenbank-Importoptionen", "डेटाबेस आयात विकल्प", "导入数据库选项", "データベース取込設定"),
    "Registro": ("Registration", "Registro", "Регистрация", "التسجيل", "Enregistrement", "Registrierung", "पंजीकरण", "注册", "登録"),
    "Registrar": ("Register", "Registrar", "Зарегистрировать", "تسجيل", "Enregistrer", "Registrieren", "पंजीकृत करें", "注册", "登録"),
    "PIX Brazil": ("PIX Brazil", "PIX Brasil", "PIX Бразилия", "PIX البرازيل", "PIX Brésil", "PIX Brasilien", "PIX ब्राज़ील", "PIX 巴西", "PIX ブラジル"),
    "Tickets": ("Tickets", "Etiquetas / Tickets", "Ценники / Этикетки", "التذاكر / الملصقات", "Étiquettes / Tickets", "Etiketten / Tickets", "टिकट / लेबल", "价签 / 小票", "チケット・値札"),
    "&Novo": ("&New", "&Nuevo", "&Создать", "&جديد", "&Nouveau", "&Neu", "नया (&N)", "新建(&N)", "新規(&N)"),
    "&Editar": ("&Edit", "&Editar", "&Изменить", "&تعديل", "&Modifier", "&Bearbeiten", "संपादित (&E)", "编辑(&E)", "編集(&E)"),
    "&Salvar": ("&Save", "&Guardar", "&Сохранить", "&حفظ", "&Enregistrer", "&Speichern", "सहेजें (&S)", "保存(&S)", "保存(&S)"),
    "&Cancelar": ("&Cancel", "&Cancelar", "&Отмена", "&إلغاء", "&Annuler", "&Abbrechen", "रद्द करें (&C)", "取消(&C)", "キャンセル(&C)"),
    "&Excluir": ("&Delete", "&Eliminar", "&Удалить", "&حذف", "&Supprimer", "&Löschen", "हटाएं (&D)", "删除(&D)", "削除(&D)"),
    "&Fechar": ("&Close", "&Cerrar", "&Закрыть", "&إغلاق", "&Fermer", "&Schließen", "बंद करें (&C)", "关闭(&C)", "閉じる(&C)"),
    "Todos": ("All", "Todos", "Все", "الكل", "Tous", "Alle", "सभी", "全部", "すべて"),
    "Setup de Impressao": ("Print Setup", "Configurar Impresión", "Настройка печати", "إعداد الطباعة", "Configuration d'impression", "Druckereinrichtung", "प्रिंट सेटअप", "打印设置", "印刷設定"),
    "CONFIRMAR E IMPRIMIR": ("CONFIRM & PRINT", "CONFIRMAR E IMPRIMIR", "ПОДТВЕРДИТЬ И ПЕЧАТЬ", "تأكيد وطباعة", "CONFIRMER & IMPRIMER", "BESTÄTIGEN & DRUCKEN", "पुष्टि करें और प्रिंट करें", "确认并打印", "確定して印刷"),
    "VOLTAR": ("BACK", "VOLVER", "НАЗАД", "رجوع", "RETOUR", "ZURÜCK", "वापस", "返回", "戻る"),
}

# Adiciona strings de tabelafinalidade / menus / etiquetasnovas / etiquetaspimaco
EXTRA_TRANSLATIONS = {
    "Laboratório: Tubo de Coleta / Vacutainer": (
        "Laboratory: Collection Tube / Vacutainer", "Laboratorio: Tubo de Muestra / Vacutainer", "Лаборатория: пробирка / вакутейнер",
        "المختبر: أنبوب العينة", "Laboratoire : Tube de prélèvement", "Labor: Probenröhrchen / Vacutainer",
        "प्रयोगशाला: कलेक्शन ट्यूब", "实验室：采血管", "検査室：採血管"
    ),
    "Laboratório: Lâmina de Biópsia / Citologia": (
        "Laboratory: Biopsy / Cytology Slide", "Laboratorio: Lámina de Biopsia / Citología", "Лаборатория: стекло биопсии / цитологии",
        "المختبر: شريحة الخزعة", "Laboratoire : Lame de biopsie / cytologie", "Labor: Biopsie- / Zytologie-Objektträger",
        "प्रयोगशाला: बायोप्सी स्लाइड", "实验室：活检/细胞学载玻片", "検査室：生検・細胞診スライド"
    ),
    "Laboratório: Bolsa de Sangue / Hemoterapia": (
        "Laboratory: Blood Bag / Hemotherapy", "Laboratorio: Bolsa de Sangre / Hemoterapia", "Лаборатория: пакет крови / гемотерапия",
        "المختبر: كيس الدم", "Laboratoire : Poche de sang / Hémothérapie", "Labor: Blutbeutel / Hämotherapie",
        "प्रयोगशाला: ब्लड बैग", "实验室：血袋 / 输血科", "検査室：血液バッグ"
    ),
    "Laboratório: Transporte Biológico UN 3373": (
        "Laboratory: Biological Transport UN 3373", "Laboratorio: Transporte Biológico UN 3373", "Лаборатория: биотранспорт UN 3373",
        "المختبر: النقل البيولوجي UN 3373", "Laboratoire : Transport biologique UN 3373", "Labor: Biologischer Transport UN 3373",
        "प्रयोगशाला: जैविक परिवहन UN 3373", "实验室：生物样本运输 UN 3373", "検査室：生物学的輸送 UN 3373"
    ),
    "Farmácia: Medicamento Avulso / Posologia": (
        "Pharmacy: Medication / Dosage", "Farmacia: Medicamento / Posología", "Аптека: препарат / дозировка",
        "الصيدلية: دواء / جرعة", "Pharmacie : Médicament / Posologie", "Apotheke: Medikament / Dosierung",
        "फ़ार्मेसी: दवा / खुराक", "药房：单药 / 用法用量", "薬局：医薬品・用法"
    ),
    "Farmácia Hospitalar: Dose Unitária / Fracionamento": (
        "Hospital Pharmacy: Unit Dose", "Farmacia Hospitalaria: Dosis Unitaria", "Больничная аптека: единичная доза",
        "صيدلية المستشفى: الجرعة الموحدة", "Pharmacie hospitalière : Dose unitaire", "Krankenhausapotheke: Einzeldosis",
        "अस्पताल फ़ार्मेसी: यूनिट खुराक", "医院药房：单剂量分装", "病院薬局：単回投与"
    ),
    "Hospitalar: Rótulo de Soro / Infusão EV": (
        "Hospital: IV / Infusion Label", "Hospital: Etiqueta de Suero / Infusión", "Больница: этикетка для инфузии",
        "المستشفى: ملصق المحلول الوريدي", "Hôpital : Étiquette de perfusion IV", "Klinik: Infusionsetikett",
        "अस्पताल: IV / इन्फ्यूजन लेबल", "医院：输液标签", "病院：点滴・輸液ラベル"
    ),
    "Supermercado: Gôndola Preço + Kg/Litro": (
        "Supermarket: Shelf Price + Kg/Liter", "Supermercado: Góndola Precio + Kg/Litro", "Супермаркет: ценник + за кг/л",
        "السوبرماركت: سعر الرف + كغ/لتر", "Supermarché : Prix rayon + Kg/Litre", "Supermarkt: Regalpreis + kg/Liter",
        "सुपरमार्केट: शेल्फ मूल्य + किग्रा/लीटर", "超市：货架价签 + 每公斤/升", "スーパー：棚札価格 + kg/L"
    ),
    "Supermercado: Balança Padaria/Açougue (EAN-13)": (
        "Supermarket: Bakery/Butcher Scale (EAN-13)", "Supermercado: Balanza Panadería/Carnicería (EAN-13)", "Супермаркет: весы пекарни/мясной (EAN-13)",
        "السوبرماركت: ميزان المخبز/الملحمة (EAN-13)", "Supermarché : Balance boulangerie/boucherie (EAN-13)", "Supermarkt: Bäckerei-/Metzgereiwaage (EAN-13)",
        "सुपरमार्केट: बेकरी/मीट स्केल (EAN-13)", "超市：烘焙/肉类秤签 (EAN-13)", "スーパー：ベーカリー・精肉計量 (EAN-13)"
    ),
    "Supermercado/Saúde: Validade ANVISA RDC 216": (
        "Supermarket/Health: Food Safety Expiration", "Supermercado/Salud: Caducidad sanitaria", "Срок годности / санитарный контроль",
        "السوبرماركت/الصحة: تاريخ الصلاحية", "Commerce/Santé : Date limite sanitaire", "Einzelhandel/Gesundheit: Haltbarkeit",
        "सुपरमार्केट/स्वास्थ्य: समाप्ति तिथि", "超市/卫生：保质期标签", "食品衛生：消費期限ラベル"
    ),
    "Logística: Envio e Despacho de Produtos (Volumes)": (
        "Logistics: Shipping & Packages", "Logística: Envío y Despacho de Bultos", "Логистика: отправка и грузовые места",
        "اللوجستيات: الشحن والطرود", "Logistique : Expédition et colis", "Logistik: Versand & Pakete",
        "लॉजिस्टिक्स: शिपिंग और पैकेज", "物流：发货与包裹标签", "物流：出荷・荷物ラベル"
    ),
    "Logística: Etiqueta Tipo ML (150 x 100 mm)": (
        "Logistics: ML-style Label (150 x 100 mm)", "Logística: Etiqueta Tipo ML (150 x 100 mm)", "Логистика: этикетка ML (150 x 100 мм)",
        "اللوجستيات: ملصق ML (150 × 100 مم)", "Logistique : Étiquette ML (150 x 100 mm)", "Logistik: ML-Etikett (150 x 100 mm)",
        "लॉजिस्टिक्स: ML लेबल (150 x 100 मिमी)", "物流：ML 快递标签 (150 x 100 mm)", "物流：ML型ラベル (150 x 100 mm)"
    ),
    "Ribbon / Zebra: Patrimônio e Ativo Fixo (50 x 25 mm)": (
        "Ribbon / Zebra: Asset Tag (50 x 25 mm)", "Ribbon / Zebra: Patrimonio y Activo Fijo (50 x 25 mm)", "Ribbon / Zebra: инвентарная бирка (50 x 25 мм)",
        "ريبون / زيبرا: بطاقة الأصول (50 × 25 مم)", "Ribbon / Zebra : Étiquette d'actif (50 x 25 mm)", "Farbband / Zebra: Inventaretikett (50 x 25 mm)",
        "रिबन / ज़ेबरा: संपत्ति टैग (50 x 25 मिमी)", "碳带/Zebra：固定资产标签 (50 x 25 mm)", "リボン/Zebra：固定資産ラベル (50 x 25 mm)"
    ),
    "Crachá: Visitante / Acompanhante Hospitalar": (
        "Badge: Visitor / Companion", "Credencial: Visitante / Acompañante", "Бейдж: посетитель / сопровождающий",
        "بطاقة: زائر / مرافق", "Badge : Visiteur / Accompagnant", "Ausweis: Besucher / Begleitperson",
        "बैज: विज़िटर / अटेंडेंट", "工牌：访客 / 陪护证", "名札：来訪者・付添人"
    ),
    "Crachá: Funcionário / Operador c/ Foto IA": (
        "Badge: Employee / Staff with Photo", "Credencial: Empleado / Operador con Foto", "Бейдж: сотрудник с фото",
        "بطاقة: موظف بصورة", "Badge : Employé avec photo", "Ausweis: Mitarbeiter mit Foto",
        "बैज: फोटो सहित कर्मचारी", "工牌：带照片员工证", "名札：顔写真入り社員証"
    ),
    "Térmica 80 col: Comanda / Pedido de Cozinha e Balcão": (
        "Thermal 80 col: Kitchen / Counter Order", "Térmica 80 col: Comanda de Cocina", "Термо 80 кол.: заказ кухни/стойки",
        "حرارية 80 عمود: طلب المطبخ", "Thermique 80 col : Commande cuisine", "Thermo 80 Sp.: Küchenbestellung",
        "थर्मल 80 कॉलम: किचन ऑर्डर", "80列热敏：厨房/柜台点菜单", "サーマル80桁：キッチン注文伝票"
    ),
    "Térmica 80 col: Senha / Ficha de Atendimento": (
        "Thermal 80 col: Queue Ticket", "Térmica 80 col: Turno de Atención", "Термо 80 кол.: талон очереди",
        "حرارية 80 عمود: تذكرة انتظار", "Thermique 80 col : Ticket d'attente", "Thermo 80 Sp.: Wartemarke",
        "थर्मल 80 कॉलम: कतार टिकट", "80列热敏：叫号单", "サーマル80桁：受付整理券"
    ),
    "Térmica 55/58 mm: Sacola / Delivery Compacta": (
        "Thermal 55/58 mm: Bag / Delivery", "Térmica 55/58 mm: Bolsa / Delivery", "Термо 55/58 мм: пакет / доставка",
        "حرارية 55/58 مم: توصيل", "Thermique 55/58 mm : Sac / Livraison", "Thermo 55/58 mm: Beutel / Lieferung",
        "थर्मल 55/58 मिमी: बैग / डिलीवरी", "55/58mm 热敏：外卖包装袋", "サーマル55/58mm：袋・配達"
    ),
    "Térmica 55/58 mm: Preço Rápido de Corredor": (
        "Thermal 55/58 mm: Quick Shelf Price", "Térmica 55/58 mm: Precio Rápido", "Термо 55/58 мм: быстрый ценник",
        "حرارية 55/58 مم: سعر سريع", "Thermique 55/58 mm : Prix rapide", "Thermo 55/58 mm: Schnellpreis",
        "थर्मल 55/58 मिमी: त्वरित मूल्य", "55/58mm 热敏：快速价签", "サーマル55/58mm：クイック値札"
    ),
    "Térmica 55/58 mm: Comanda Resumida Portátil": (
        "Thermal 55/58 mm: Compact Order", "Térmica 55/58 mm: Comanda Portátil", "Термо 55/58 мм: компактный чек",
        "حرارية 55/58 مم: طلب مختصر", "Thermique 55/58 mm : Commande compacte", "Thermo 55/58 mm: Kompaktbon",
        "थर्मल 55/58 मिमी: संक्षिप्त ऑर्डर", "55/58mm 热敏：便携点菜单", "サーマル55/58mm：携帯注文伝票"
    ),
    "Térmica 55/58 mm: Senha / Ticket Portátil": (
        "Thermal 55/58 mm: Portable Queue Ticket", "Térmica 55/58 mm: Turno Portátil", "Термо 55/58 мм: мобильный талон",
        "حرارية 55/58 مم: تذكرة محمولة", "Thermique 55/58 mm : Ticket portable", "Thermo 55/58 mm: Mobile Wartemarke",
        "थर्मल 55/58 मिमी: पोर्टेबल टिकट", "55/58mm 热敏：便携叫号单", "サーマル55/58mm：携帯整理券"
    ),
    "Nome do Paciente": ("Patient Name", "Nombre del Paciente", "Имя пациента", "اسم المريض", "Nom du patient", "Patientenname", "रोगी का नाम", "患者姓名", "患者氏名"),
    "Nome do Paciente *": ("Patient Name *", "Nombre del Paciente *", "Имя пациента *", "اسم المريض *", "Nom du patient *", "Patientenname *", "रोगी का नाम *", "患者姓名 *", "患者氏名 *"),
    "Data Nasc. / Idade / Sexo": ("DOB / Age / Sex", "Fecha Nac. / Edad / Sexo", "Дата рожд. / Возраст / Пол", "تاريخ الميلاد / العمر / الجنس", "Date naiss. / Âge / Sexe", "Geburtsdatum / Alter / Geschl.", "जन्म तिथि / आयु / लिंग", "出生日期 / 年龄 / 性别", "生年月日 / 年齢 / 性別"),
    "Exame / Material": ("Exam / Specimen", "Examen / Material", "Анализ / Материал", "الفحص / العينة", "Examen / Matériel", "Untersuchung / Material", "परीक्षण / नमूना", "检验项目 / 样本", "検査項目 / 検体"),
    "Código de Barras": ("Barcode", "Código de Barras", "Штрихкод", "الباركود", "Code-barres", "Barcode", "बारकोड", "条形码", "バーコード"),
    "Código de Barras *": ("Barcode *", "Código de Barras *", "Штрихкод *", "الباركود *", "Code-barres *", "Barcode *", "बारकोड *", "条形码 *", "バーコード *"),
    "Código de Barras EAN-13": ("EAN-13 Barcode", "Código de Barras EAN-13", "Штрихкод EAN-13", "باركود EAN-13", "Code-barres EAN-13", "EAN-13 Barcode", "EAN-13 बारकोड", "EAN-13 条形码", "EAN-13 バーコード"),
    "Código de Barras EAN-13 *": ("EAN-13 Barcode *", "Código de Barras EAN-13 *", "Штрихкод EAN-13 *", "باركود EAN-13 *", "Code-barres EAN-13 *", "EAN-13 Barcode *", "EAN-13 बारकोड *", "EAN-13 条形码 *", "EAN-13 バーコード *"),
    "Descrição do Produto": ("Product Description", "Descripción del Producto", "Описание товара", "وصف المنتج", "Description du produit", "Produktbeschreibung", "उत्पाद विवरण", "产品描述", "商品名・説明"),
    "Descrição do Produto *": ("Product Description *", "Descripción del Producto *", "Описание товара *", "وصف المنتج *", "Description du produit *", "Produktbeschreibung *", "उत्पाद विवरण *", "产品描述 *", "商品名・説明 *"),
    "Preço de Venda": ("Sale Price", "Precio de Venta", "Цена продажи", "سعر البيع", "Prix de vente", "Verkaufspreis", "विक्रय मूल्य", "销售价格", "販売価格"),
    "Preço de Venda *": ("Sale Price *", "Precio de Venta *", "Цена продажи *", "سعر البيع *", "Prix de vente *", "Verkaufspreis *", "विक्रय मूल्य *", "销售价格 *", "販売価格 *"),
    "Remetente": ("Sender", "Remitente", "Отправитель", "المرسل", "Expéditeur", "Absender", "प्रेषक", "发件人", "差出人"),
    "Destinatário": ("Recipient", "Destinatario", "Получатель", "المستلم", "Destinataire", "Empfänger", "प्राप्तकर्ता", "收件人", "受取人"),
    "Endereço de Entrega": ("Delivery Address", "Dirección de Entrega", "Адрес доставки", "عنوان التسليم", "Adresse de livraison", "Lieferadresse", "डिलीवरी पता", "收货地址", "配送先住所"),
    "Cidade": ("City", "Ciudad", "Город", "المدينة", "Ville", "Stadt", "शहर", "城市", "市区町村"),
    "Bairro": ("Neighborhood", "Barrio", "Район", "الحي", "Quartier", "Stadtteil", "मोहल्ला", "区/街道", "地域"),
    "Nome": ("Name", "Nombre", "Имя", "الاسم", "Nom", "Name", "नाम", "名称", "氏名"),
    "Documento": ("Document / ID", "Documento", "Документ", "المستند", "Document", "Dokument", "दस्तावेज़", "证件号", "身分証番号"),
    "Título": ("Title", "Título", "Заголовок", "العنوان", "Titre", "Titel", "शीर्षक", "标题", "タイトル"),
    "Texto de Apoio": ("Supporting Text", "Texto de Apoyo", "Доп. текст", "نص داعم", "Texte d'accompagnement", "Begleittext", "सहायक पाठ", "辅助说明", "補足テキスト"),
    "Largura (mm)": ("Width (mm)", "Ancho (mm)", "Ширина (мм)", "العرض (مم)", "Largeur (mm)", "Breite (mm)", "चौड़ाई (मिमी)", "宽度 (mm)", "幅 (mm)"),
    "Altura (mm)": ("Height (mm)", "Alto (mm)", "Высота (мм)", "الارتفاع (مم)", "Hauteur (mm)", "Höhe (mm)", "ऊंचाई (मिमी)", "高度 (mm)", "高さ (mm)"),
    "Cor": ("Color", "Color", "Цвет", "اللون", "Couleur", "Farbe", "रंग", "颜色", "色"),
    "Evento": ("Event", "Evento", "Событие", "الحدث", "Événement", "Ereignis", "ईवेंट", "事件", "イベント"),
    "Data": ("Date", "Fecha", "Дата", "التاريخ", "Date", "Datum", "दिनांक", "日期", "日付"),
    "Observação": ("Note", "Observación", "Примечание", "ملاحظة", "Remarque", "Hinweis", "टिप्पणी", "备注", "備考"),
    "Validade": ("Expiration", "Caducidad", "Срок годности", "تاريخ الانتهاء", "Expiration", "Haltbarkeit", "समाप्ति", "有效期", "有効期限"),
    "Setor": ("Department", "Sector", "Отдел", "القسم", "Service", "Abteilung", "विभाग", "部门", "部門"),
    "Responsável / Setor": ("Responsible / Dept", "Responsable / Sector", "Ответственный / Отдел", "المسؤول / القسم", "Responsable / Service", "Verantwortlich / Abt.", "जिम्मेदार / विभाग", "负责人 / 部门", "担当者・部門"),
    "Grupo Sanguíneo ABO / Fator Rh": ("Blood Type ABO / Rh", "Grupo Sanguíneo ABO / Rh", "Группа крови ABO / Rh", "فصيلة الدم ABO / Rh", "Groupe sanguin ABO / Rh", "Blutgruppe ABO / Rh", "रक्त समूह ABO / Rh", "ABO血型 / Rh因子", "血液型 ABO / Rh"),
    "Hemocomponente": ("Blood Component", "Hemocomponente", "Компонент крови", "مكون الدم", "Composant sanguin", "Blutkomponente", "रक्त घटक", "血液成分", "血液製剤"),
    "Medicamento + Concentração": ("Medication + Strength", "Medicamento + Concentración", "Препарат + дозировка", "الدواء + التركيز", "Médicament + Dosage", "Medikament + Stärke", "दवा + सांद्रता", "药品与规格", "薬剤名・含量"),
    "Posologia / Instrução de Uso": ("Dosage / Instructions", "Posología / Instrucciones", "Дозировка / Применение", "الجرعة / التعليمات", "Posologie / Mode d'emploi", "Dosierung / Anwendung", "खुराक / उपयोग निर्देश", "用法用量", "用法・用量"),
    # === Configurações: Serial e IA de Imagem ===
    "Porta Serial:": (
        "Serial Port:", "Puerto Serial:", "Последовательный порт:", "المنفذ التسلسلي:", "Port série :",
        "Serieller Port:", "सीरियल पोर्ट:", "串口：", "シリアルポート："
    ),
    "Atualizar": (
        "Refresh", "Actualizar", "Обновить", "تحديث", "Actualiser",
        "Aktualisieren", "ताज़ा करें", "刷新", "更新"
    ),
    "%d porta(s) serial(is) detectada(s).": (
        "%d serial port(s) detected.", "%d puerto(s) serial(es) detectado(s).", "Обнаружено последовательных портов: %d.",
        "تم اكتشاف %d منفذ(منافذ) تسلسلي.", "%d port(s) série détecté(s).", "%d serielle(r) Port(s) erkannt.",
        "%d सीरियल पोर्ट मिले।", "检测到 %d 个串口。", "%d 個のシリアルポートを検出しました。"
    ),
    "Nenhuma porta serial detectada. Você pode digitar manualmente (ex: COM3).": (
        "No serial port detected. You can type it manually (e.g. COM3).",
        "No se detectó ningún puerto serial. Puede escribirlo manualmente (ej: COM3).",
        "Последовательные порты не обнаружены. Можно ввести вручную (напр., COM3).",
        "لم يتم اكتشاف أي منفذ تسلسلي. يمكنك الكتابة يدوياً (مثل COM3).",
        "Aucun port série détecté. Vous pouvez saisir manuellement (ex : COM3).",
        "Kein serieller Port erkannt. Sie können ihn manuell eingeben (z. B. COM3).",
        "कोई सीरियल पोर्ट नहीं मिला। आप मैन्युअल रूप से लिख सकते हैं (जैसे COM3)।",
        "未检测到串口。您可以手动输入（例如 COM3）。",
        "シリアルポートが検出されませんでした。手動入力できます（例: COM3）。"
    ),
    "IA de Imagem": (
        "AI Image", "IA de Imagen", "ИИ изображений", "ذكاء الصور", "IA Image",
        "Bild-KI", "एआई इमेज", "AI 图像", "画像生成AI"
    ),
    "Provedor:": (
        "Provider:", "Proveedor:", "Провайдер:", "المزود:", "Fournisseur :",
        "Anbieter:", "प्रदाता:", "提供商：", "プロバイダー："
    ),
    "Qualidade:": (
        "Quality:", "Calidad:", "Качество:", "الجودة:", "Qualité :",
        "Qualität:", "गुणवत्ता:", "质量：", "品質："
    ),
    "Dimensão:": (
        "Size:", "Dimensión:", "Размер:", "الحجم:", "Dimension :",
        "Größe:", "आकार:", "尺寸：", "サイズ："
    ),
    "Modelo (selecione ou digite):": (
        "Model (select or type):", "Modelo (seleccione o escriba):", "Модель (выберите или введите):",
        "النموذج (اختر أو اكتب):", "Modèle (sélectionnez ou saisissez) :", "Modell (auswählen oder eingeben):",
        "मॉडल (चुनें या लिखें):", "模型（选择或输入）：", "モデル（選択または入力）："
    ),
    "URL / Endpoint:": (
        "URL / Endpoint:", "URL / Endpoint:", "URL / Конечная точка:", "الرابط / نقطة النهاية:", "URL / Point de terminaison :",
        "URL / Endpunkt:", "URL / एंडपॉइंट:", "URL / 接口地址：", "URL / エンドポイント："
    ),
    "URL Padrão": (
        "Default URL", "URL Predeterminada", "URL по ум.", "الرابط الافتراضي", "URL par défaut",
        "Standard-URL", "डिफ़ॉल्ट URL", "默认 URL", "既定URL"
    ),
    "Token / Chave API:": (
        "Token / API Key:", "Token / Clave API:", "Токен / API-ключ:", "الرمز / مفتاح API:", "Jeton / Clé API :",
        "Token / API-Schlüssel:", "टोकन / API कुंजी:", "令牌 / API 密钥：", "トークン / APIキー："
    ),
    "Mostrar token": (
        "Show token", "Mostrar token", "Показать токен", "إظهار الرمز", "Afficher le jeton",
        "Token anzeigen", "टोकन दिखाएं", "显示令牌", "トークンを表示"
    ),
    "Validar configuração": (
        "Validate settings", "Validar configuración", "Проверить настройки", "التحقق من الإعدادات", "Valider la configuration",
        "Einstellungen prüfen", "सेटिंग्स सत्यापित करें", "验证配置", "設定を検証"
    ),
    "Requer Token/API Key": (
        "Requires Token/API Key", "Requiere Token/Clave API", "Требуется токен/API-ключ", "يتطلب رمز/مفتاح API", "Nécessite jeton/clé API",
        "Erfordert Token/API-Key", "टोकन/API कुंजी आवश्यक", "需要令牌/API密钥", "トークン/APIキーが必要"
    ),
    "Servidor local / sem API Key obrigatória": (
        "Local server / API Key optional", "Servidor local / API Key opcional", "Локальный сервер / API-ключ не обязателен",
        "خادم محلي / مفتاح API اختياري", "Serveur local / Clé API facultative", "Lokaler Server / API-Key optional",
        "स्थानीय सर्वर / API कुंजी वैकल्पिक", "本地服务器 / 无需必填API密钥", "ローカルサーバー / APIキー任意"
    ),
    'Modelo personalizado "%s" no provedor %s.': (
        'Custom model "%s" on provider %s.',
        'Modelo personalizado "%s" en el proveedor %s.',
        'Пользовательская модель "%s" у провайдера %s.',
        'نموذج مخصص "%s" لدى المزود %s.',
        'Modèle personnalisé « %s » sur le fournisseur %s.',
        'Benutzerdefiniertes Modell "%s" bei Anbieter %s.',
        'प्रदाता %s पर कस्टम मॉडल "%s"।',
        '提供商 %s 上的自定义模型 "%s"。',
        'プロバイダー %s のカスタムモデル "%s"。'
    ),
    "Selecione um modelo da lista ou digite o identificador desejado.": (
        "Select a model from the list or type the desired model ID.",
        "Seleccione un modelo de la lista o escriba el identificador deseado.",
        "Выберите модель из списка или введите идентификатор вручную.",
        "اختر نموذجاً من القائمة أو اكتب المعرّف المطلوب.",
        "Sélectionnez un modèle dans la liste ou saisissez l'identifiant souhaité.",
        "Wählen Sie ein Modell aus der Liste oder geben Sie die Modell-ID ein.",
        "सूची से मॉडल चुनें या वांछित मॉडल आईडी लिखें।",
        "请从列表中选择模型或输入所需的模型标识符。",
        "一覧からモデルを選択するか、希望のモデルIDを入力してください。"
    ),
    "Informe ou selecione um modelo de IA de Imagem.": (
        "Enter or select an AI Image model.",
        "Ingrese o seleccione un modelo de IA de Imagen.",
        "Укажите или выберите модель ИИ изображений.",
        "أدخل أو اختر نموذج ذكاء الصور.",
        "Saisissez ou sélectionnez un modèle d'IA d'image.",
        "Geben Sie ein Bild-KI-Modell ein oder wählen Sie eines aus.",
        "एआई इमेज मॉडल दर्ज करें या चुनें।",
        "请输入或选择一个 AI 图像模型。",
        "画像生成AIモデルを入力または選択してください。"
    ),
    "A URL / Endpoint deve começar com http:// ou https://.": (
        "URL / Endpoint must start with http:// or https://.",
        "La URL / Endpoint debe comenzar con http:// o https://.",
        "URL / Конечная точка должна начинаться с http:// или https://.",
        "يجب أن يبدأ الرابط / نقطة النهاية بـ http:// أو https://.",
        "L'URL / point de terminaison doit commencer par http:// ou https://.",
        "Die URL / der Endpunkt muss mit http:// oder https:// beginnen.",
        "URL / एंडपॉइंट http:// या https:// से शुरू होना चाहिए।",
        "URL / 接口地址必须以 http:// 或 https:// 开头。",
        "URL / エンドポイントは http:// または https:// で始まる必要があります。"
    ),
    "O provedor %s exige Token / Chave API.": (
        "Provider %s requires a Token / API Key.",
        "El proveedor %s requiere Token / Clave API.",
        "Провайдер %s требует токен / API-ключ.",
        "يتطلب المزود %s رمزاً / مفتاح API.",
        "Le fournisseur %s nécessite un jeton / une clé API.",
        "Der Anbieter %s erfordert ein Token / einen API-Schlüssel.",
        "प्रदाता %s के लिए टोकन / API कुंजी आवश्यक है।",
        "提供商 %s 需要令牌 / API 密钥。",
        "プロバイダー %s にはトークン / APIキーが必要です。"
    ),
    "Configuração de IA de Imagem válida (%s / %s).": (
        "AI Image configuration is valid (%s / %s).",
        "Configuración de IA de Imagen válida (%s / %s).",
        "Настройка ИИ изображений корректна (%s / %s).",
        "إعدادات ذكاء الصور صالحة (%s / %s).",
        "Configuration IA Image valide (%s / %s).",
        "Bild-KI-Konfiguration gültig (%s / %s).",
        "एआई इमेज कॉन्फ़िगरेशन मान्य है (%s / %s)।",
        "AI 图像配置有效（%s / %s）。",
        "画像生成AI設定は有効です（%s / %s）。"
    ),
    # === Menu Ajuda / Sobre nós ===
    "Ajuda": (
        "Help", "Ayuda", "Справка", "مساعدة", "Aide",
        "Hilfe", "सहायता", "帮助", "ヘルプ"
    ),
    "Sobre nós...": (
        "About Us...", "Sobre nosotros...", "О нас...", "من نحن...", "À propos de nous...",
        "Über uns...", "हमारे बारे में...", "关于我们...", "私たちについて..."
    ),
    "Sobre nós": (
        "About Us", "Sobre nosotros", "О нас", "من نحن", "À propos de nous",
        "Über uns", "हमारे बारे में", "关于我们", "私たちについて"
    ),
    "Sistema para gerenciamento e impressão de etiquetas": (
        "Label management and printing system",
        "Sistema de gestión e impresión de etiquetas",
        "Система управления и печати этикеток",
        "نظام إدارة وطباعة الملصقات",
        "Système de gestion et d'impression d'étiquettes",
        "System zur Verwaltung und zum Drucken von Etiketten",
        "लेबल प्रबंधन और मुद्रण प्रणाली",
        "标签管理与打印系统",
        "ラベル管理・印刷システム"
    ),
    "Desenvolvedor e Contato": (
        "Developer & Contact",
        "Desarrollador y Contacto",
        "Разработчик и контакты",
        "المطور والتواصل",
        "Développeur et Contact",
        "Entwickler & Kontakt",
        "डेवलपर और संपर्क",
        "开发者与联系方式",
        "開発者・お問い合わせ"
    ),
    "Desenvolvido por:": (
        "Developed by:",
        "Desarrollado por:",
        "Разработчик:",
        "تم التطوير بواسطة:",
        "Développé par :",
        "Entwickelt von:",
        "द्वारा विकसित:",
        "开发者：",
        "開発者："
    ),
    "E-mail:": (
        "E-mail:", "Correo:", "Эл. почта:", "البريد الإلكتروني:", "E-mail :",
        "E-Mail:", "ईमेल:", "电子邮箱：", "メール："
    ),
    "WhatsApp:": (
        "WhatsApp:", "WhatsApp:", "WhatsApp:", "واتساب:", "WhatsApp :",
        "WhatsApp:", "व्हाट्सऐप:", "WhatsApp：", "WhatsApp："
    ),
    "Todos os direitos reservados a Marcelo Maurin Martins": (
        "All rights reserved to Marcelo Maurin Martins",
        "Todos los derechos reservados a Marcelo Maurin Martins",
        "Все права защищены — Marcelo Maurin Martins",
        "جميع الحقوق محفوظة لـ Marcelo Maurin Martins",
        "Tous droits réservés à Marcelo Maurin Martins",
        "Alle Rechte vorbehalten: Marcelo Maurin Martins",
        "सर्वाधिकार सुरक्षित: Marcelo Maurin Martins",
        "版权所有 © Marcelo Maurin Martins",
        "無断転載を禁ず © Marcelo Maurin Martins"
    ),
    "Copiar contato": (
        "Copy contact",
        "Copiar contacto",
        "Копировать контакты",
        "نسخ جهة الاتصال",
        "Copier le contact",
        "Kontakt kopieren",
        "संपर्क कॉपी करें",
        "复制联系方式",
        "連絡先をコピー"
    ),
    "Dados de contato copiados.": (
        "Contact details copied.",
        "Datos de contacto copiados.",
        "Контактные данные скопированы.",
        "تم نسخ بيانات الاتصال.",
        "Coordonnées copiées.",
        "Kontaktdaten kopiert.",
        "संपर्क विवरण कॉपी किया गया।",
        "联系方式已复制。",
        "連絡先をコピーしました。"
    ),
}


def escape_lang_str(s: str) -> str:
    return (
        s.replace("\\", "\\\\")
        .replace("\t", "\\t")
        .replace("\r", "\\r")
        .replace("\n", "\\n")
    )


def main() -> None:
    os.makedirs(LANG_DIR, exist_ok=True)
    combined = {}
    combined.update(TRANSLATIONS)
    combined.update(EXTRA_TRANSLATIONS)
    combined.update(RECIBOS_TRANSLATIONS)

    for idx_lang, lang in enumerate(LANGS):
        out_path = os.path.join(LANG_DIR, f"{lang}.lang")
        lines = [f"# Etiquetas language pack: {lang}\n"]
        for pt_key in sorted(combined.keys()):
            if lang == "pt":
                val = pt_key
            else:
                tup = combined[pt_key]
                val = tup[idx_lang - 1]
            lines.append(f"{escape_lang_str(pt_key)}\t{escape_lang_str(val)}\n")
        with open(out_path, "w", encoding="utf-8") as f:
            f.writelines(lines)
        print(f"Gerado lang/{lang}.lang ({len(combined)} entradas)")


if __name__ == "__main__":
    main()
