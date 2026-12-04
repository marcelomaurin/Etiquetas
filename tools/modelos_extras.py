#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Modelos extras do Gerador de Recibos A4 (tabela "nota" + exemplo em "nota_dados"),
traduzidos para os 10 idiomas suportados pelo Etiquetas.

Cada modelo tem uma lista de CHAVES fixa. Em cada idioma informamos:
  nome, rotulos (mesma ordem das chaves), valores de exemplo e o HTML.
No HTML, {Chave} é trocado pela tag do rótulo traduzido, ex.: {Aluno} -> [Aluno].

Uso:
  - tools/gerar_bancos_idiomas.py importa EXTRAS e acrescenta estes modelos;
  - tools/adicionar_modelos_extras.py insere os modelos nos bancos já existentes.
"""

LANGS = ["pt", "en", "es", "ru", "ar", "fr", "de", "hi", "zh", "ja"]

SIG = "________________________________________"

# --------------------------------------------------------------------------
# 1. Certificado de conclusão de curso
# --------------------------------------------------------------------------
CERT_KEYS = ["Aluno", "Documento", "Curso", "Instituicao", "DataInicio", "DataFim",
             "CargaHoraria", "Cidade", "Data", "Responsavel", "Cargo"]

CERT = {
    "pt": ("Certificado de Conclusão de Curso",
           ["Aluno", "Documento", "Curso", "Instituicao", "DataInicio", "DataFim",
            "CargaHoraria", "Cidade", "Data", "Responsavel", "Cargo"],
           ["Ana Beatriz Souza", "123.456.789-00", "Excel Avançado", "Escola Saber Mais",
            "06/10/2026", "28/11/2026", "40", "São Paulo", "02/12/2026", "Paulo Henrique Lima", "Diretor Pedagógico"],
           "<center><h1>CERTIFICADO</h1><h3>de Conclusão de Curso</h3></center>\n<br/>\n"
           "<center><p>Certificamos que <b>{Aluno}</b>, documento {Documento}, concluiu com êxito o curso "
           "<b>{Curso}</b>, promovido por <b>{Instituicao}</b>, realizado de {DataInicio} a {DataFim}, "
           "com carga horária de <b>{CargaHoraria} horas</b>.</p></center>\n<br/><br/>\n"
           "<right>{Cidade}, {Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "en": ("Course Completion Certificate",
           ["Student", "Document", "Course", "Institution", "StartDate", "EndDate",
            "Hours", "City", "Date", "Signatory", "Position"],
           ["Emily Johnson", "ID 98765432", "Advanced Excel", "Learn More School",
            "10/06/2026", "11/28/2026", "40", "New York", "12/02/2026", "Paul Henry Lee", "Academic Director"],
           "<center><h1>CERTIFICATE</h1><h3>of Course Completion</h3></center>\n<br/>\n"
           "<center><p>This is to certify that <b>{Aluno}</b>, ID {Documento}, has successfully completed the course "
           "<b>{Curso}</b>, offered by <b>{Instituicao}</b>, held from {DataInicio} to {DataFim}, "
           "with a workload of <b>{CargaHoraria} hours</b>.</p></center>\n<br/><br/>\n"
           "<right>{Cidade}, {Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "es": ("Certificado de Finalización de Curso",
           ["Alumno", "Documento", "Curso", "Institucion", "FechaInicio", "FechaFin",
            "Horas", "Ciudad", "Fecha", "Responsable", "Cargo"],
           ["Ana Belén Sánchez", "DNI 12345678A", "Excel Avanzado", "Escuela Saber Más",
            "06/10/2026", "28/11/2026", "40", "Madrid", "02/12/2026", "Pablo Herrera", "Director Académico"],
           "<center><h1>CERTIFICADO</h1><h3>de Finalización de Curso</h3></center>\n<br/>\n"
           "<center><p>Certificamos que <b>{Aluno}</b>, documento {Documento}, ha completado con éxito el curso "
           "<b>{Curso}</b>, impartido por <b>{Instituicao}</b>, realizado del {DataInicio} al {DataFim}, "
           "con una carga horaria de <b>{CargaHoraria} horas</b>.</p></center>\n<br/><br/>\n"
           "<right>{Cidade}, {Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "ru": ("Сертификат об окончании курса",
           ["Слушатель", "Документ", "Курс", "Организация", "ДатаНачала", "ДатаОкончания",
            "Часы", "Город", "Дата", "Руководитель", "Должность"],
           ["Анна Смирнова", "Паспорт 4510 123456", "Excel для профессионалов", "Учебный центр «Знание»",
            "06.10.2026", "28.11.2026", "40", "Москва", "02.12.2026", "Павел Лебедев", "Директор по обучению"],
           "<center><h1>СЕРТИФИКАТ</h1><h3>об окончании курса</h3></center>\n<br/>\n"
           "<center><p>Настоящим подтверждается, что <b>{Aluno}</b> (документ: {Documento}) успешно завершил(а) курс "
           "<b>{Curso}</b>, проведённый организацией <b>{Instituicao}</b> с {DataInicio} по {DataFim}, "
           "в объёме <b>{CargaHoraria} академических часов</b>.</p></center>\n<br/><br/>\n"
           "<right>{Cidade}, {Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "ar": ("شهادة إتمام دورة",
           ["المتدرب", "الهوية", "الدورة", "الجهة", "تاريخالبدء", "تاريخالانتهاء",
            "عددالساعات", "المدينة", "التاريخ", "المسؤول", "المنصب"],
           ["سارة أحمد", "1023456789", "إكسل المتقدم", "مركز المعرفة للتدريب",
            "2026/10/06", "2026/11/28", "40", "الرياض", "2026/12/02", "خالد العتيبي", "مدير التدريب"],
           "<center><h1>شهادة</h1><h3>إتمام دورة تدريبية</h3></center>\n<br/>\n"
           "<center><p>نشهد بأن <b>{Aluno}</b>، رقم الهوية {Documento}، قد أتم بنجاح دورة "
           "<b>{Curso}</b> المقدمة من <b>{Instituicao}</b> خلال الفترة من {DataInicio} إلى {DataFim}، "
           "بإجمالي <b>{CargaHoraria} ساعة</b> تدريبية.</p></center>\n<br/><br/>\n"
           "<right>{Cidade}، {Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "fr": ("Certificat de Fin de Formation",
           ["Stagiaire", "Document", "Formation", "Organisme", "DateDebut", "DateFin",
            "Heures", "Ville", "Date", "Responsable", "Fonction"],
           ["Camille Martin", "CNI 123456789012", "Excel Avancé", "École Savoir Plus",
            "06/10/2026", "28/11/2026", "40", "Paris", "02/12/2026", "Paul Lefèvre", "Directeur Pédagogique"],
           "<center><h1>CERTIFICAT</h1><h3>de Fin de Formation</h3></center>\n<br/>\n"
           "<center><p>Nous certifions que <b>{Aluno}</b>, pièce d'identité {Documento}, a suivi avec succès la formation "
           "<b>{Curso}</b>, dispensée par <b>{Instituicao}</b> du {DataInicio} au {DataFim}, "
           "d'une durée de <b>{CargaHoraria} heures</b>.</p></center>\n<br/><br/>\n"
           "<right>{Cidade}, le {Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "de": ("Teilnahmezertifikat (Kursabschluss)",
           ["Teilnehmer", "Ausweis", "Kurs", "Institut", "Beginn", "Ende",
            "Stunden", "Ort", "Datum", "Unterzeichner", "Funktion"],
           ["Anna Schneider", "Ausweis L01X00T47", "Excel für Fortgeschrittene", "Lernzentrum Wissen Plus",
            "06.10.2026", "28.11.2026", "40", "Berlin", "02.12.2026", "Paul Hoffmann", "Studienleiter"],
           "<center><h1>ZERTIFIKAT</h1><h3>über den erfolgreichen Kursabschluss</h3></center>\n<br/>\n"
           "<center><p>Hiermit wird bestätigt, dass <b>{Aluno}</b>, Ausweis {Documento}, den Kurs "
           "<b>{Curso}</b> des <b>{Instituicao}</b> vom {DataInicio} bis {DataFim} "
           "im Umfang von <b>{CargaHoraria} Stunden</b> erfolgreich abgeschlossen hat.</p></center>\n<br/><br/>\n"
           "<right>{Cidade}, den {Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "hi": ("पाठ्यक्रम पूर्णता प्रमाण पत्र",
           ["प्रशिक्षु", "दस्तावेज़", "पाठ्यक्रम", "संस्थान", "आरंभतिथि", "समाप्तितिथि",
            "घंटे", "शहर", "दिनांक", "हस्ताक्षरकर्ता", "पद"],
           ["प्रिया शर्मा", "आधार 1234 5678 9012", "एडवांस्ड एक्सेल", "ज्ञान प्लस प्रशिक्षण केंद्र",
            "06/10/2026", "28/11/2026", "40", "नई दिल्ली", "02/12/2026", "राजेश वर्मा", "प्रशिक्षण निदेशक"],
           "<center><h1>प्रमाण पत्र</h1><h3>पाठ्यक्रम पूर्णता</h3></center>\n<br/>\n"
           "<center><p>प्रमाणित किया जाता है कि <b>{Aluno}</b> (दस्तावेज़: {Documento}) ने <b>{Instituicao}</b> द्वारा "
           "{DataInicio} से {DataFim} तक आयोजित <b>{Curso}</b> पाठ्यक्रम <b>{CargaHoraria} घंटे</b> की अवधि में "
           "सफलतापूर्वक पूरा किया है।</p></center>\n<br/><br/>\n"
           "<right>{Cidade}, {Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "zh": ("课程结业证书",
           ["学员", "证件号", "课程", "培训机构", "开始日期", "结束日期",
            "学时", "城市", "日期", "负责人", "职务"],
           ["王丽", "110101199001011234", "Excel 高级应用", "知行培训中心",
            "2026-10-06", "2026-11-28", "40", "北京", "2026-12-02", "李明", "教学总监"],
           "<center><h1>结业证书</h1></center>\n<br/>\n"
           "<center><p>兹证明 <b>{Aluno}</b>（证件号：{Documento}）于 {DataInicio} 至 {DataFim} 参加由 "
           "<b>{Instituicao}</b> 举办的 <b>{Curso}</b> 课程，共计 <b>{CargaHoraria} 学时</b>，"
           "成绩合格，准予结业。</p></center>\n<br/><br/>\n"
           "<right>{Cidade}，{Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "ja": ("修了証書",
           ["受講者", "番号", "講座", "主催", "開始日", "終了日",
            "時間数", "都市", "日付", "代表者", "役職"],
           ["佐藤花子", "ID 12345678", "Excel 上級講座", "まなびプラス研修センター",
            "2026/10/06", "2026/11/28", "40", "東京", "2026/12/02", "山本健一", "研修部長"],
           "<center><h1>修了証書</h1></center>\n<br/>\n"
           "<center><p><b>{Aluno}</b> 殿（{Documento}）<br/>あなたは <b>{Instituicao}</b> が {DataInicio} から {DataFim} まで実施した "
           "<b>{Curso}</b>（全 <b>{CargaHoraria} 時間</b>）の全課程を修了したことをここに証します。</p></center>\n<br/><br/>\n"
           "<right>{Cidade}、{Data}</right>\n<br/><br/><br/>\n"
           "<center>" + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
}

# --------------------------------------------------------------------------
# 2. Convite de casamento
# --------------------------------------------------------------------------
CASA_KEYS = ["Noiva", "Noivo", "Mensagem", "PaisNoiva", "PaisNoivo", "Data", "Hora",
             "LocalCerimonia", "EnderecoCerimonia", "LocalRecepcao", "DataRSVP", "ContatoRSVP"]

CASA = {
    "pt": ("Convite de Casamento",
           ["Noiva", "Noivo", "Mensagem", "PaisNoiva", "PaisNoivo", "Data", "Hora",
            "LocalCerimonia", "EnderecoCerimonia", "LocalRecepcao", "DataRSVP", "ContatoRSVP"],
           ["Juliana", "Ricardo", "O amor é paciente, o amor é bondoso.", "Carlos e Marta Oliveira",
            "Antônio e Lúcia Ferreira", "12 de setembro de 2027", "16h30", "Igreja Nossa Senhora do Brasil",
            "Praça Nossa Senhora do Brasil, 1 - São Paulo", "Espaço Jardim das Flores", "10/08/2027",
            "(11) 99999-1234"],
           "<center><h2>{Noiva} e {Noivo}</h2>\n<p><i>\"{Mensagem}\"</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>e<br/>{PaisNoivo}</p>\n"
           "<p>convidam para a cerimônia religiosa do casamento de seus filhos</p>\n<br/>\n"
           "<h3>{Data} às {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>Após a cerimônia, os noivos receberão os convidados no <b>{LocalRecepcao}</b>.</p>\n<br/>\n"
           "<p><small>Por favor, confirme sua presença até {DataRSVP}: {ContatoRSVP}</small></p></center>"),
    "en": ("Wedding Invitation",
           ["Bride", "Groom", "Quote", "BrideParents", "GroomParents", "Date", "Time",
            "CeremonyVenue", "CeremonyAddress", "ReceptionVenue", "RSVPDate", "RSVPContact"],
           ["Julia", "Richard", "Love is patient, love is kind.", "Mr. and Mrs. Charles Oliver",
            "Mr. and Mrs. Anthony Ferris", "September 12, 2027", "4:30 PM", "St. Mary's Church",
            "1 Church Square, New York, NY", "Garden of Flowers Hall", "08/10/2027", "(212) 555-0101"],
           "<center><h2>{Noiva} and {Noivo}</h2>\n<p><i>\"{Mensagem}\"</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>and<br/>{PaisNoivo}</p>\n"
           "<p>request the honour of your presence at the marriage of their children</p>\n<br/>\n"
           "<h3>{Data} at {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>Reception to follow at <b>{LocalRecepcao}</b>.</p>\n<br/>\n"
           "<p><small>Kindly RSVP by {DataRSVP}: {ContatoRSVP}</small></p></center>"),
    "es": ("Invitación de Boda",
           ["Novia", "Novio", "Frase", "PadresNovia", "PadresNovio", "Fecha", "Hora",
            "LugarCeremonia", "DireccionCeremonia", "LugarBanquete", "FechaRSVP", "ContactoRSVP"],
           ["Lucía", "Javier", "El amor es paciente, el amor es bondadoso.", "Carlos y Marta Ortega",
            "Antonio y Luisa Fernández", "12 de septiembre de 2027", "17:30", "Iglesia de San Jerónimo",
            "Calle Moreto, 4 - Madrid", "Finca Jardín de las Flores", "10/08/2027", "+34 600 123 456"],
           "<center><h2>{Noiva} y {Noivo}</h2>\n<p><i>\"{Mensagem}\"</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>y<br/>{PaisNoivo}</p>\n"
           "<p>tienen el placer de invitarle a la boda de sus hijos</p>\n<br/>\n"
           "<h3>{Data} a las {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>Después de la ceremonia, los novios les esperan en <b>{LocalRecepcao}</b>.</p>\n<br/>\n"
           "<p><small>Se ruega confirmar asistencia antes del {DataRSVP}: {ContatoRSVP}</small></p></center>"),
    "ru": ("Свадебное приглашение",
           ["Невеста", "Жених", "Цитата", "РодителиНевесты", "РодителиЖениха", "Дата", "Время",
            "МестоЦеремонии", "АдресЦеремонии", "МестоБанкета", "ДатаОтвета", "Контакт"],
           ["Екатерина", "Дмитрий", "Любовь долготерпит, милосердствует.", "Сергей и Ольга Иванова",
            "Андрей и Людмила Петровы", "12 сентября 2027 г.", "16:30", "Дворец бракосочетания № 1",
            "Английская наб., 28 - Санкт-Петербург", "Ресторан «Сад цветов»", "10.08.2027", "+7 900 123-45-67"],
           "<center><h2>{Noiva} и {Noivo}</h2>\n<p><i>«{Mensagem}»</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>и<br/>{PaisNoivo}</p>\n"
           "<p>приглашают Вас на свадьбу своих детей</p>\n<br/>\n"
           "<h3>{Data} в {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>После церемонии ждём вас на праздничном банкете: <b>{LocalRecepcao}</b>.</p>\n<br/>\n"
           "<p><small>Просим подтвердить присутствие до {DataRSVP}: {ContatoRSVP}</small></p></center>"),
    "ar": ("دعوة زفاف",
           ["العروس", "العريس", "عبارة", "أهلالعروس", "أهلالعريس", "التاريخ", "الوقت",
            "مكانالحفل", "عنوانالحفل", "مكانالاستقبال", "آخرموعدللرد", "رقمالتواصل"],
           ["ليلى", "عمر", "وجعل بينكم مودة ورحمة", "عائلة السيد أحمد الخالدي",
            "عائلة السيد محمود الشمري", "12 سبتمبر 2027", "7:30 مساءً", "قاعة الياسمين",
            "طريق الملك فهد - الرياض", "حديقة الورود", "2027/08/10", "+966 50 123 4567"],
           "<center><h2>{Noiva} و {Noivo}</h2>\n<p><i>\"{Mensagem}\"</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>و<br/>{PaisNoivo}</p>\n"
           "<p>يتشرفون بدعوتكم لحضور حفل زفاف أبنائهم</p>\n<br/>\n"
           "<h3>{Data} الساعة {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>يلي الحفل استقبال المدعوين في <b>{LocalRecepcao}</b>.</p>\n<br/>\n"
           "<p><small>يرجى تأكيد الحضور قبل {DataRSVP}: {ContatoRSVP}</small></p></center>"),
    "fr": ("Faire-part de Mariage",
           ["Mariee", "Marie", "Citation", "ParentsMariee", "ParentsMarie", "Date", "Heure",
            "LieuCeremonie", "AdresseCeremonie", "LieuReception", "DateReponse", "ContactReponse"],
           ["Juliette", "Antoine", "L'amour est patient, l'amour est bienveillant.", "M. et Mme Charles Olivier",
            "M. et Mme Henri Fournier", "12 septembre 2027", "16h30", "Église Saint-Sulpice",
            "2 rue Palatine, 75006 Paris", "Domaine du Jardin Fleuri", "10/08/2027", "06 12 34 56 78"],
           "<center><h2>{Noiva} et {Noivo}</h2>\n<p><i>« {Mensagem} »</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>et<br/>{PaisNoivo}</p>\n"
           "<p>ont la joie de vous convier au mariage de leurs enfants</p>\n<br/>\n"
           "<h3>le {Data} à {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>La cérémonie sera suivie d'une réception au <b>{LocalRecepcao}</b>.</p>\n<br/>\n"
           "<p><small>Merci de confirmer votre présence avant le {DataRSVP} : {ContatoRSVP}</small></p></center>"),
    "de": ("Hochzeitseinladung",
           ["Braut", "Braeutigam", "Spruch", "ElternBraut", "ElternBraeutigam", "Datum", "Uhrzeit",
            "OrtTrauung", "AdresseTrauung", "OrtFeier", "AntwortBis", "Kontakt"],
           ["Julia", "Markus", "Die Liebe ist langmütig und freundlich.", "Familie Karl und Martha Ohlsen",
            "Familie Anton und Lucia Fischer", "12. September 2027", "16:30 Uhr", "St.-Marien-Kirche",
            "Karl-Liebknecht-Str. 8, 10178 Berlin", "Gut Blumengarten", "10.08.2027", "+49 170 1234567"],
           "<center><h2>{Noiva} und {Noivo}</h2>\n<p><i>„{Mensagem}“</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>und<br/>{PaisNoivo}</p>\n"
           "<p>laden Sie herzlich zur Hochzeit ihrer Kinder ein</p>\n<br/>\n"
           "<h3>am {Data} um {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>Im Anschluss feiern wir gemeinsam im <b>{LocalRecepcao}</b>.</p>\n<br/>\n"
           "<p><small>Wir bitten um Antwort bis zum {DataRSVP}: {ContatoRSVP}</small></p></center>"),
    "hi": ("विवाह निमंत्रण पत्र",
           ["वधू", "वर", "संदेश", "वधूकेमातापिता", "वरकेमातापिता", "तिथि", "समय",
            "समारोहस्थल", "समारोहपता", "स्वागतस्थल", "पुष्टितिथि", "संपर्क"],
           ["अनन्या", "रोहित", "दो दिल, एक धड़कन।", "श्री सुरेश एवं श्रीमती मीना गुप्ता",
            "श्री अशोक एवं श्रीमती लता मेहरा", "12 सितंबर 2027", "शाम 7:00 बजे", "गुलमोहर बैंक्वेट हॉल",
            "एम.जी. रोड, नई दिल्ली", "रोज़ गार्डन लॉन", "10/08/2027", "+91 98765 43210"],
           "<center><h2>{Noiva} संग {Noivo}</h2>\n<p><i>\"{Mensagem}\"</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>एवं<br/>{PaisNoivo}</p>\n"
           "<p>अपने बच्चों के शुभ विवाह के अवसर पर आपको सादर आमंत्रित करते हैं</p>\n<br/>\n"
           "<h3>{Data}, {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>विवाह के पश्चात स्वागत समारोह: <b>{LocalRecepcao}</b></p>\n<br/>\n"
           "<p><small>कृपया {DataRSVP} तक अपनी उपस्थिति की पुष्टि करें: {ContatoRSVP}</small></p></center>"),
    "zh": ("婚礼请柬",
           ["新娘", "新郎", "寄语", "新娘父母", "新郎父母", "日期", "时间",
            "仪式地点", "仪式地址", "宴会地点", "回复日期", "联系方式"],
           ["林晓雨", "张浩然", "执子之手，与子偕老", "林建国、王秀英",
            "张志强、李美华", "2027年9月12日", "17:30", "花园酒店宴会厅",
            "北京市朝阳区建国路88号", "花园酒店宴会厅", "2027年8月10日", "138 0000 1234"],
           "<center><h1>囍</h1><h2>{Noiva} 与 {Noivo}</h2>\n<p><i>“{Mensagem}”</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>与<br/>{PaisNoivo}</p>\n"
           "<p>谨定于下列时间为儿女举行婚礼，敬备喜宴，恭请光临</p>\n<br/>\n"
           "<h3>{Data} {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>婚宴地点：<b>{LocalRecepcao}</b></p>\n<br/>\n"
           "<p><small>请于 {DataRSVP} 前回复是否出席：{ContatoRSVP}</small></p></center>"),
    "ja": ("結婚式招待状",
           ["新婦", "新郎", "メッセージ", "新婦両親", "新郎両親", "日付", "時刻",
            "挙式会場", "会場住所", "披露宴会場", "返信期限", "連絡先"],
           ["美咲", "翔太", "愛は寛容であり、愛は親切です。", "佐藤 健一・由美",
            "鈴木 浩・恵子", "2027年9月12日（日）", "午後4時30分", "ガーデンチャペル青山",
            "東京都港区南青山1-2-3", "レストラン フルール", "2027年8月10日", "03-1234-5678"],
           "<center><h2>{Noiva} ＆ {Noivo}</h2>\n<p><i>「{Mensagem}」</i></p>\n<br/>\n"
           "<p>{PaisNoiva}<br/>{PaisNoivo}</p>\n"
           "<p>謹んで皆様を私どもの子供たちの結婚式にご招待申し上げます</p>\n<br/>\n"
           "<h3>{Data} {Hora}</h3>\n<p><b>{LocalCerimonia}</b><br/>{EnderecoCerimonia}</p>\n<br/>\n"
           "<p>挙式後、<b>{LocalRecepcao}</b> にて披露宴を催します。</p>\n<br/>\n"
           "<p><small>お手数ながら {DataRSVP} までにご返信ください：{ContatoRSVP}</small></p></center>"),
}

# --------------------------------------------------------------------------
# 3. Convite de evento
# --------------------------------------------------------------------------
EVT_KEYS = ["Evento", "Organizador", "Convidado", "Descricao", "Data", "Hora",
            "Local", "Endereco", "Traje", "Contato"]

EVT = {
    "pt": ("Convite de Evento",
           ["Evento", "Organizador", "Convidado", "Descricao", "Data", "Hora",
            "Local", "Endereco", "Traje", "Contato"],
           ["Lançamento da Coleção Verão 2027", "Loja Bella Moda", "Sra. Fernanda Costa",
            "um coquetel de lançamento com desfile e música ao vivo", "15/01/2027", "19h00",
            "Salão Nobre Bella Moda", "Av. Paulista, 1000 - São Paulo", "Esporte fino", "(11) 3333-4444"],
           "<center><h1>CONVITE</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p><b>{Organizador}</b> tem o prazer de convidar <b>{Convidado}</b> para {Descricao}.</p>\n<br/>\n"
           "<ul>\n<li><b>Data:</b> {Data}</li>\n<li><b>Horário:</b> {Hora}</li>\n"
           "<li><b>Local:</b> {Local} — {Endereco}</li>\n<li><b>Traje:</b> {Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>Sua presença é muito importante para nós!</i></p>\n"
           "<p><small>Confirmação de presença: {Contato}</small></p></center>"),
    "en": ("Event Invitation",
           ["Event", "Host", "Guest", "Description", "Date", "Time",
            "Venue", "Address", "DressCode", "Contact"],
           ["Summer 2027 Collection Launch", "Bella Fashion Store", "Ms. Fernanda Costa",
            "a launch cocktail with a fashion show and live music", "01/15/2027", "7:00 PM",
            "Bella Fashion Grand Hall", "1000 5th Ave, New York, NY", "Smart casual", "(212) 555-0188"],
           "<center><h1>INVITATION</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p><b>{Organizador}</b> is pleased to invite <b>{Convidado}</b> to {Descricao}.</p>\n<br/>\n"
           "<ul>\n<li><b>Date:</b> {Data}</li>\n<li><b>Time:</b> {Hora}</li>\n"
           "<li><b>Venue:</b> {Local} — {Endereco}</li>\n<li><b>Dress code:</b> {Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>We look forward to seeing you!</i></p>\n"
           "<p><small>RSVP: {Contato}</small></p></center>"),
    "es": ("Invitación a Evento",
           ["Evento", "Anfitrion", "Invitado", "Descripcion", "Fecha", "Hora",
            "Lugar", "Direccion", "Vestimenta", "Contacto"],
           ["Lanzamiento Colección Verano 2027", "Tienda Bella Moda", "Sra. Fernanda Costa",
            "un cóctel de lanzamiento con desfile y música en vivo", "15/01/2027", "19:00",
            "Salón Noble Bella Moda", "Calle Serrano, 100 - Madrid", "Elegante informal", "+34 911 234 567"],
           "<center><h1>INVITACIÓN</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p><b>{Organizador}</b> tiene el placer de invitar a <b>{Convidado}</b> a {Descricao}.</p>\n<br/>\n"
           "<ul>\n<li><b>Fecha:</b> {Data}</li>\n<li><b>Hora:</b> {Hora}</li>\n"
           "<li><b>Lugar:</b> {Local} — {Endereco}</li>\n<li><b>Vestimenta:</b> {Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>¡Su presencia es muy importante para nosotros!</i></p>\n"
           "<p><small>Confirmación de asistencia: {Contato}</small></p></center>"),
    "ru": ("Приглашение на мероприятие",
           ["Мероприятие", "Организатор", "Гость", "Описание", "Дата", "Время",
            "Место", "Адрес", "ДрессКод", "Контакт"],
           ["Презентация коллекции «Лето 2027»", "Магазин «Белла Мода»", "г-жа Анна Козлова",
            "коктейль-презентацию с показом мод и живой музыкой", "15.01.2027", "19:00",
            "Большой зал «Белла Мода»", "Тверская ул., 10 - Москва", "Smart casual", "+7 495 123-45-67"],
           "<center><h1>ПРИГЛАШЕНИЕ</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p><b>{Organizador}</b> имеет честь пригласить <b>{Convidado}</b> на {Descricao}.</p>\n<br/>\n"
           "<ul>\n<li><b>Дата:</b> {Data}</li>\n<li><b>Время:</b> {Hora}</li>\n"
           "<li><b>Место:</b> {Local} — {Endereco}</li>\n<li><b>Дресс-код:</b> {Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>Будем рады видеть Вас!</i></p>\n"
           "<p><small>Подтверждение участия: {Contato}</small></p></center>"),
    "ar": ("دعوة لحضور فعالية",
           ["الفعالية", "المنظم", "الضيف", "الوصف", "التاريخ", "الوقت",
            "المكان", "العنوان", "الزي", "التواصل"],
           ["إطلاق مجموعة صيف 2027", "متجر بيلا للأزياء", "السيدة نورة السالم",
            "حفل استقبال بمناسبة الإطلاق مع عرض أزياء وموسيقى حية", "2027/01/15", "7:00 مساءً",
            "القاعة الكبرى - بيلا", "شارع التحلية - جدة", "رسمي أنيق", "+966 12 123 4567"],
           "<center><h1>دعوة</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p>يسر <b>{Organizador}</b> دعوة <b>{Convidado}</b> لحضور {Descricao}.</p>\n<br/>\n"
           "<ul>\n<li><b>التاريخ:</b> {Data}</li>\n<li><b>الوقت:</b> {Hora}</li>\n"
           "<li><b>المكان:</b> {Local} — {Endereco}</li>\n<li><b>الزي:</b> {Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>حضوركم يسعدنا!</i></p>\n"
           "<p><small>لتأكيد الحضور: {Contato}</small></p></center>"),
    "fr": ("Invitation à un Événement",
           ["Evenement", "Organisateur", "Invite", "Description", "Date", "Heure",
            "Lieu", "Adresse", "Tenue", "Contact"],
           ["Lancement de la Collection Été 2027", "Boutique Bella Mode", "Mme Fernande Costa",
            "un cocktail de lancement avec défilé et musique live", "15/01/2027", "19h00",
            "Grand Salon Bella Mode", "100 av. des Champs-Élysées, Paris", "Tenue de ville", "01 23 45 67 89"],
           "<center><h1>INVITATION</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p><b>{Organizador}</b> a le plaisir d'inviter <b>{Convidado}</b> à {Descricao}.</p>\n<br/>\n"
           "<ul>\n<li><b>Date :</b> {Data}</li>\n<li><b>Heure :</b> {Hora}</li>\n"
           "<li><b>Lieu :</b> {Local} — {Endereco}</li>\n<li><b>Tenue :</b> {Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>Votre présence nous fera grand plaisir !</i></p>\n"
           "<p><small>Confirmation de présence : {Contato}</small></p></center>"),
    "de": ("Einladung zur Veranstaltung",
           ["Veranstaltung", "Gastgeber", "Gast", "Beschreibung", "Datum", "Uhrzeit",
            "Ort", "Adresse", "Dresscode", "Kontakt"],
           ["Launch der Sommerkollektion 2027", "Modehaus Bella", "Frau Fernanda Costa",
            "einem Launch-Cocktail mit Modenschau und Live-Musik", "15.01.2027", "19:00 Uhr",
            "Großer Saal Bella", "Kurfürstendamm 100, Berlin", "Business Casual", "+49 30 1234567"],
           "<center><h1>EINLADUNG</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p><b>{Organizador}</b> freut sich, <b>{Convidado}</b> zu {Descricao} einzuladen.</p>\n<br/>\n"
           "<ul>\n<li><b>Datum:</b> {Data}</li>\n<li><b>Uhrzeit:</b> {Hora}</li>\n"
           "<li><b>Ort:</b> {Local} — {Endereco}</li>\n<li><b>Dresscode:</b> {Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>Wir freuen uns auf Ihr Kommen!</i></p>\n"
           "<p><small>Um Antwort wird gebeten: {Contato}</small></p></center>"),
    "hi": ("कार्यक्रम निमंत्रण",
           ["कार्यक्रम", "आयोजक", "अतिथि", "विवरण", "तिथि", "समय",
            "स्थान", "पता", "पोशाक", "संपर्क"],
           ["समर कलेक्शन 2027 लॉन्च", "बेला फैशन स्टोर", "श्रीमती नेहा कपूर",
            "फैशन शो और लाइव संगीत के साथ लॉन्च समारोह", "15/01/2027", "शाम 7:00 बजे",
            "बेला ग्रैंड हॉल", "कनॉट प्लेस, नई दिल्ली", "स्मार्ट कैज़ुअल", "+91 11 2345 6789"],
           "<center><h1>निमंत्रण</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p><b>{Organizador}</b> की ओर से <b>{Convidado}</b> को {Descricao} में सादर आमंत्रित किया जाता है।</p>\n<br/>\n"
           "<ul>\n<li><b>तिथि:</b> {Data}</li>\n<li><b>समय:</b> {Hora}</li>\n"
           "<li><b>स्थान:</b> {Local} — {Endereco}</li>\n<li><b>पोशाक:</b> {Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>आपकी उपस्थिति प्रार्थनीय है!</i></p>\n"
           "<p><small>उपस्थिति की पुष्टि: {Contato}</small></p></center>"),
    "zh": ("活动邀请函",
           ["活动", "主办方", "嘉宾", "活动内容", "日期", "时间",
            "地点", "地址", "着装", "联系方式"],
           ["2027 夏季新品发布会", "贝拉时装", "陈女士",
            "新品发布酒会（含时装秀与现场音乐）", "2027-01-15", "19:00",
            "贝拉时装大厅", "上海市静安区南京西路1000号", "商务休闲", "021-1234 5678"],
           "<center><h1>邀请函</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p>尊敬的 <b>{Convidado}</b>：</p>\n<p><b>{Organizador}</b> 诚挚邀请您出席{Descricao}。</p>\n<br/>\n"
           "<ul>\n<li><b>日期：</b>{Data}</li>\n<li><b>时间：</b>{Hora}</li>\n"
           "<li><b>地点：</b>{Local} — {Endereco}</li>\n<li><b>着装：</b>{Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>恭候您的光临！</i></p>\n"
           "<p><small>回复确认：{Contato}</small></p></center>"),
    "ja": ("イベント招待状",
           ["イベント", "主催者", "招待者", "内容", "日付", "時刻",
            "会場", "住所", "服装", "連絡先"],
           ["2027 サマーコレクション発表会", "ベラ・ファッション", "高橋 由美 様",
            "ファッションショーと生演奏によるカクテルパーティー", "2027/01/15", "19:00",
            "ベラ グランドホール", "東京都渋谷区神宮前1-1-1", "スマートカジュアル", "03-9876-5432"],
           "<center><h1>ご招待状</h1><h2>{Evento}</h2></center>\n<hr/>\n"
           "<p><b>{Convidado}</b></p>\n<p><b>{Organizador}</b> は、{Descricao}にご招待申し上げます。</p>\n<br/>\n"
           "<ul>\n<li><b>日付：</b>{Data}</li>\n<li><b>時刻：</b>{Hora}</li>\n"
           "<li><b>会場：</b>{Local} — {Endereco}</li>\n<li><b>服装：</b>{Traje}</li>\n</ul>\n<br/>\n"
           "<center><p><i>皆様のご来場を心よりお待ちしております。</i></p>\n"
           "<p><small>出欠のご連絡：{Contato}</small></p></center>"),
}

# --------------------------------------------------------------------------
# 4. Crachá de evento
# --------------------------------------------------------------------------
CRACHA_KEYS = ["Evento", "Nome", "Empresa", "Cargo", "Categoria", "Credencial", "Data"]

CRACHA = {
    "pt": ("Crachá de Evento", ["Evento", "Nome", "Empresa", "Cargo", "Categoria", "Credencial", "Data"],
           ["Congresso Varejo Digital 2027", "Mariana Alves", "Mercado Bom Preço", "Gerente de Compras",
            "PARTICIPANTE", "000123", "20 e 21/03/2027"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>Credencial nº {Credencial} · {Data}</small></center>"),
    "en": ("Event Badge", ["Event", "Name", "Company", "JobTitle", "Category", "BadgeNo", "Date"],
           ["Digital Retail Summit 2027", "Mary Allen", "Good Price Market", "Purchasing Manager",
            "ATTENDEE", "000123", "March 20-21, 2027"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>Badge #{Credencial} · {Data}</small></center>"),
    "es": ("Credencial de Evento", ["Evento", "Nombre", "Empresa", "Cargo", "Categoria", "Credencial", "Fecha"],
           ["Congreso Retail Digital 2027", "Mariana Álvarez", "Mercado Buen Precio", "Jefa de Compras",
            "ASISTENTE", "000123", "20 y 21/03/2027"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>Credencial n.º {Credencial} · {Data}</small></center>"),
    "ru": ("Бейдж участника", ["Мероприятие", "ФИО", "Компания", "Должность", "Категория", "НомерБейджа", "Дата"],
           ["Конгресс «Цифровая розница 2027»", "Марина Алексеева", "Супермаркет «Выгодный»", "Менеджер по закупкам",
            "УЧАСТНИК", "000123", "20–21.03.2027"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>Бейдж № {Credencial} · {Data}</small></center>"),
    "ar": ("بطاقة تعريف للفعالية", ["الفعالية", "الاسم", "الشركة", "الوظيفة", "الفئة", "رقمالبطاقة", "التاريخ"],
           ["مؤتمر التجزئة الرقمية 2027", "مريم العلي", "أسواق السعر الجيد", "مديرة المشتريات",
            "مشارك", "000123", "20-21 مارس 2027"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>بطاقة رقم {Credencial} · {Data}</small></center>"),
    "fr": ("Badge d'Événement", ["Evenement", "Nom", "Entreprise", "Fonction", "Categorie", "NumeroBadge", "Date"],
           ["Congrès Commerce Digital 2027", "Marianne Laurent", "Marché Bon Prix", "Responsable Achats",
            "PARTICIPANT", "000123", "20-21/03/2027"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>Badge n° {Credencial} · {Data}</small></center>"),
    "de": ("Veranstaltungsausweis", ["Veranstaltung", "Name", "Firma", "Position", "Kategorie", "AusweisNr", "Datum"],
           ["Kongress Digitaler Handel 2027", "Marie Albers", "Markt Guter Preis", "Einkaufsleiterin",
            "TEILNEHMER", "000123", "20.–21.03.2027"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>Ausweis Nr. {Credencial} · {Data}</small></center>"),
    "hi": ("कार्यक्रम पहचान पत्र", ["कार्यक्रम", "नाम", "कंपनी", "पद", "श्रेणी", "पासक्रमांक", "तिथि"],
           ["डिजिटल रिटेल सम्मेलन 2027", "मीरा अग्रवाल", "सस्ता बाज़ार", "क्रय प्रबंधक",
            "प्रतिभागी", "000123", "20-21 मार्च 2027"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>पास क्र. {Credencial} · {Data}</small></center>"),
    "zh": ("活动胸卡", ["活动", "姓名", "公司", "职务", "类别", "证件编号", "日期"],
           ["2027 数字零售大会", "刘佳", "好价超市", "采购经理",
            "参会代表", "000123", "2027年3月20-21日"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>证件编号 {Credencial} · {Data}</small></center>"),
    "ja": ("イベント名札", ["イベント", "氏名", "会社", "役職", "区分", "名札番号", "日付"],
           ["デジタル小売カンファレンス 2027", "中村 真理", "グッドプライス・マーケット", "購買マネージャー",
            "参加者", "000123", "2027年3月20日・21日"],
           "<center><h3>{Evento}</h3>\n<hr/>\n<br/>\n<h1>{Nome}</h1>\n<h2>{Empresa}</h2>\n<p>{Cargo}</p>\n<br/>\n"
           "<big><b>{Categoria}</b></big>\n<br/><br/>\n<small>名札番号 {Credencial} · {Data}</small></center>"),
}

# --------------------------------------------------------------------------
# 5. Vale-presente
# --------------------------------------------------------------------------
VALE_KEYS = ["Loja", "Valor", "Para", "De", "Mensagem", "Codigo", "Validade", "Condicoes"]

VALE = {
    "pt": ("Vale-Presente", ["Loja", "Valor", "Para", "De", "Mensagem", "Codigo", "Validade", "Condicoes"],
           ["Bella Moda", "150,00", "Camila", "Tia Rosa", "Feliz aniversário! Escolha algo lindo para você.",
            "VP-2026-0458", "31/03/2027", "Não cumulativo. Não pode ser trocado por dinheiro."],
           "<center><h1>VALE-PRESENTE</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>Este vale-presente dá direito a</p>\n<h1>R$ {Valor}</h1>\n<p>em produtos ou serviços.</p></center>\n<br/>\n"
           "<p><b>Para:</b> {Para}<br/><b>De:</b> {De}<br/><b>Mensagem:</b> <i>{Mensagem}</i></p>\n"
           "<p><b>Código:</b> {Codigo} · <b>Válido até:</b> {Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "en": ("Gift Card", ["Store", "Amount", "To", "From", "Message", "Code", "ValidUntil", "Terms"],
           ["Bella Fashion", "150.00", "Camila", "Aunt Rose", "Happy birthday! Pick something lovely for yourself.",
            "GC-2026-0458", "03/31/2027", "Not combinable with other offers. Not redeemable for cash."],
           "<center><h1>GIFT CARD</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>This gift card is worth</p>\n<h1>$ {Valor}</h1>\n<p>in products or services.</p></center>\n<br/>\n"
           "<p><b>To:</b> {Para}<br/><b>From:</b> {De}<br/><b>Message:</b> <i>{Mensagem}</i></p>\n"
           "<p><b>Code:</b> {Codigo} · <b>Valid until:</b> {Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "es": ("Tarjeta Regalo", ["Tienda", "Importe", "Para", "De", "Mensaje", "Codigo", "Validez", "Condiciones"],
           ["Bella Moda", "150,00", "Camila", "Tía Rosa", "¡Feliz cumpleaños! Elige algo bonito para ti.",
            "TR-2026-0458", "31/03/2027", "No acumulable. No canjeable por dinero."],
           "<center><h1>TARJETA REGALO</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>Esta tarjeta regalo tiene un valor de</p>\n<h1>{Valor} €</h1>\n<p>en productos o servicios.</p></center>\n<br/>\n"
           "<p><b>Para:</b> {Para}<br/><b>De:</b> {De}<br/><b>Mensaje:</b> <i>{Mensagem}</i></p>\n"
           "<p><b>Código:</b> {Codigo} · <b>Válida hasta:</b> {Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "ru": ("Подарочный сертификат", ["Магазин", "Сумма", "Кому", "ОтКого", "Пожелание", "Код", "ДействуетДо", "Условия"],
           ["Белла Мода", "5 000", "Камилле", "от тёти Розы", "С днём рождения! Выбери себе что-нибудь красивое.",
            "ПС-2026-0458", "31.03.2027", "Не суммируется с другими акциями. Не обменивается на деньги."],
           "<center><h1>ПОДАРОЧНЫЙ СЕРТИФИКАТ</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>Сертификат даёт право на покупку товаров или услуг на сумму</p>\n<h1>{Valor} ₽</h1></center>\n<br/>\n"
           "<p><b>Кому:</b> {Para}<br/><b>От кого:</b> {De}<br/><b>Пожелание:</b> <i>{Mensagem}</i></p>\n"
           "<p><b>Код:</b> {Codigo} · <b>Действует до:</b> {Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "ar": ("قسيمة هدية", ["المتجر", "القيمة", "إلى", "من", "الرسالة", "الرمز", "صالحةحتى", "الشروط"],
           ["بيلا للأزياء", "500", "سلمى", "خالتك ريم", "عيد ميلاد سعيد! اختاري ما يعجبك.",
            "GC-2026-0458", "2027/03/31", "لا تُجمع مع عروض أخرى. لا تُستبدل نقداً."],
           "<center><h1>قسيمة هدية</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>تمنح هذه القسيمة حاملها مشتريات بقيمة</p>\n<h1>{Valor} ر.س</h1>\n<p>من المنتجات أو الخدمات.</p></center>\n<br/>\n"
           "<p><b>إلى:</b> {Para}<br/><b>من:</b> {De}<br/><b>الرسالة:</b> <i>{Mensagem}</i></p>\n"
           "<p><b>الرمز:</b> {Codigo} · <b>صالحة حتى:</b> {Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "fr": ("Carte Cadeau", ["Boutique", "Montant", "Pour", "De", "Message", "Code", "ValableJusqu", "Conditions"],
           ["Bella Mode", "150,00", "Camille", "Tante Rose", "Joyeux anniversaire ! Fais-toi plaisir.",
            "CC-2026-0458", "31/03/2027", "Non cumulable. Non remboursable en espèces."],
           "<center><h1>CARTE CADEAU</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>Cette carte cadeau donne droit à</p>\n<h1>{Valor} €</h1>\n<p>en produits ou services.</p></center>\n<br/>\n"
           "<p><b>Pour :</b> {Para}<br/><b>De :</b> {De}<br/><b>Message :</b> <i>{Mensagem}</i></p>\n"
           "<p><b>Code :</b> {Codigo} · <b>Valable jusqu'au :</b> {Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "de": ("Geschenkgutschein", ["Geschaeft", "Betrag", "Fuer", "Von", "Nachricht", "Code", "GueltigBis", "Bedingungen"],
           ["Modehaus Bella", "150,00", "Camilla", "Tante Rosa", "Alles Gute zum Geburtstag! Gönn dir etwas Schönes.",
            "GS-2026-0458", "31.03.2027", "Nicht mit anderen Aktionen kombinierbar. Keine Barauszahlung."],
           "<center><h1>GESCHENKGUTSCHEIN</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>Dieser Gutschein hat einen Wert von</p>\n<h1>{Valor} €</h1>\n<p>für Waren oder Dienstleistungen.</p></center>\n<br/>\n"
           "<p><b>Für:</b> {Para}<br/><b>Von:</b> {De}<br/><b>Nachricht:</b> <i>{Mensagem}</i></p>\n"
           "<p><b>Code:</b> {Codigo} · <b>Gültig bis:</b> {Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "hi": ("उपहार वाउचर", ["दुकान", "राशि", "प्रति", "प्रेषक", "संदेश", "कोड", "वैधता", "शर्तें"],
           ["बेला फैशन", "2,000", "कविता", "रीना मौसी", "जन्मदिन मुबारक! अपनी पसंद का कुछ सुंदर चुनें।",
            "GV-2026-0458", "31/03/2027", "अन्य ऑफ़र के साथ मान्य नहीं। नकद में परिवर्तनीय नहीं।"],
           "<center><h1>उपहार वाउचर</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>यह वाउचर उत्पादों या सेवाओं हेतु</p>\n<h1>₹ {Valor}</h1>\n<p>मूल्य का है।</p></center>\n<br/>\n"
           "<p><b>प्रति:</b> {Para}<br/><b>प्रेषक:</b> {De}<br/><b>संदेश:</b> <i>{Mensagem}</i></p>\n"
           "<p><b>कोड:</b> {Codigo} · <b>वैधता:</b> {Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "zh": ("礼品券", ["商店", "金额", "赠予", "赠送人", "祝福语", "券号", "有效期至", "使用说明"],
           ["贝拉时装", "500", "小雨", "罗阿姨", "生日快乐！挑一件你喜欢的吧。",
            "LP-2026-0458", "2027-03-31", "不与其他优惠同享，不可兑换现金。"],
           "<center><h1>礼品券</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>凭此券可购买商品或服务</p>\n<h1>¥ {Valor}</h1></center>\n<br/>\n"
           "<p><b>赠予：</b>{Para}<br/><b>赠送人：</b>{De}<br/><b>祝福语：</b><i>{Mensagem}</i></p>\n"
           "<p><b>券号：</b>{Codigo} · <b>有效期至：</b>{Validade}</p>\n<p><small>{Condicoes}</small></p>"),
    "ja": ("ギフト券", ["店舗", "金額", "宛名", "贈り主", "メッセージ", "券番号", "有効期限", "ご利用条件"],
           ["ベラ・ファッション", "5,000", "美咲 様", "ローズおばさん", "お誕生日おめでとう！好きなものを選んでね。",
            "GC-2026-0458", "2027/03/31", "他の割引との併用不可。現金とのお引き換えはできません。"],
           "<center><h1>ギフト券</h1><h3>{Loja}</h3></center>\n<hr/>\n"
           "<center><p>本券は商品・サービスに</p>\n<h1>{Valor} 円</h1>\n<p>分ご利用いただけます。</p></center>\n<br/>\n"
           "<p><b>宛名：</b>{Para}<br/><b>贈り主：</b>{De}<br/><b>メッセージ：</b><i>{Mensagem}</i></p>\n"
           "<p><b>券番号：</b>{Codigo} · <b>有効期限：</b>{Validade}</p>\n<p><small>{Condicoes}</small></p>"),
}

# --------------------------------------------------------------------------
# 6. Carta de recomendação
# --------------------------------------------------------------------------
CARTA_KEYS = ["Cidade", "Data", "Recomendado", "Empresa", "Cargo", "Periodo", "Qualidades",
              "Contato", "Recomendante", "CargoRecomendante"]

CARTA = {
    "pt": ("Carta de Recomendação",
           ["Cidade", "Data", "Recomendado", "Empresa", "Cargo", "Periodo", "Qualidades",
            "Contato", "Recomendante", "CargoRecomendante"],
           ["São Paulo", "02/12/2026", "Lucas Martins", "Distribuidora Central Ltda", "Analista de Logística",
            "março de 2021 a novembro de 2026",
            "Durante esse período demonstrou responsabilidade, pontualidade, ótimo relacionamento com a equipe e grande capacidade de resolver problemas.",
            "(11) 98888-7777", "Fernanda Rocha", "Gerente de Operações"],
           "<right>{Cidade}, {Data}</right>\n<br/>\n<center><h2>CARTA DE RECOMENDAÇÃO</h2></center>\n<br/>\n"
           "<p><b>A quem possa interessar,</b></p>\n"
           "<p>Recomendo <b>{Recomendado}</b>, que trabalhou conosco na <b>{Empresa}</b> no cargo de <b>{Cargo}</b>, "
           "no período de {Periodo}.</p>\n<p>{Qualidades}</p>\n"
           "<p>Recomendo-o(a) sem reservas e coloco-me à disposição para outras informações pelo telefone {Contato}.</p>\n<br/>\n"
           "<p>Atenciosamente,</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "en": ("Letter of Recommendation",
           ["City", "Date", "Candidate", "Company", "Position", "Period", "Qualities",
            "Contact", "Referee", "RefereeTitle"],
           ["New York", "12/02/2026", "Lucas Martin", "Central Distributors LLC", "Logistics Analyst",
            "March 2021 to November 2026",
            "During this time, he showed responsibility, punctuality, excellent teamwork and a strong ability to solve problems.",
            "(212) 555-0177", "Frances Rock", "Operations Manager"],
           "<right>{Cidade}, {Data}</right>\n<br/>\n<center><h2>LETTER OF RECOMMENDATION</h2></center>\n<br/>\n"
           "<p><b>To whom it may concern,</b></p>\n"
           "<p>I am pleased to recommend <b>{Recomendado}</b>, who worked with us at <b>{Empresa}</b> as <b>{Cargo}</b> "
           "from {Periodo}.</p>\n<p>{Qualidades}</p>\n"
           "<p>I recommend this person without reservation and remain available for further information at {Contato}.</p>\n<br/>\n"
           "<p>Sincerely,</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "es": ("Carta de Recomendación",
           ["Ciudad", "Fecha", "Recomendado", "Empresa", "Cargo", "Periodo", "Cualidades",
            "Contacto", "Firmante", "CargoFirmante"],
           ["Madrid", "02/12/2026", "Lucas Martín", "Distribuidora Central S.L.", "Analista de Logística",
            "marzo de 2021 a noviembre de 2026",
            "Durante este tiempo demostró responsabilidad, puntualidad, excelente trabajo en equipo y gran capacidad para resolver problemas.",
            "+34 600 777 888", "Fernanda Roca", "Gerente de Operaciones"],
           "<right>{Cidade}, {Data}</right>\n<br/>\n<center><h2>CARTA DE RECOMENDACIÓN</h2></center>\n<br/>\n"
           "<p><b>A quien corresponda:</b></p>\n"
           "<p>Recomiendo a <b>{Recomendado}</b>, que trabajó con nosotros en <b>{Empresa}</b> en el puesto de <b>{Cargo}</b>, "
           "de {Periodo}.</p>\n<p>{Qualidades}</p>\n"
           "<p>Lo/la recomiendo sin reservas y quedo a disposición para cualquier información adicional en el {Contato}.</p>\n<br/>\n"
           "<p>Atentamente,</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "ru": ("Рекомендательное письмо",
           ["Город", "Дата", "Кандидат", "Компания", "Должность", "Период", "Качества",
            "Контакт", "Рекомендатель", "ДолжностьРекоменд"],
           ["Москва", "02.12.2026", "Лука Мартынов", "ООО «Центральный дистрибьютор»", "аналитик по логистике",
            "с марта 2021 по ноябрь 2026 года",
            "За это время он проявил себя как ответственный, пунктуальный сотрудник, отлично работающий в команде и умеющий решать сложные задачи.",
            "+7 916 888-77-77", "Фаина Рокотова", "Руководитель по операциям"],
           "<right>{Cidade}, {Data}</right>\n<br/>\n<center><h2>РЕКОМЕНДАТЕЛЬНОЕ ПИСЬМО</h2></center>\n<br/>\n"
           "<p><b>Всем заинтересованным лицам,</b></p>\n"
           "<p>Рекомендую <b>{Recomendado}</b>, работавшего(-ую) в <b>{Empresa}</b> в должности <b>{Cargo}</b> "
           "{Periodo}.</p>\n<p>{Qualidades}</p>\n"
           "<p>Рекомендую без каких-либо оговорок. Дополнительную информацию можно получить по телефону {Contato}.</p>\n<br/>\n"
           "<p>С уважением,</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "ar": ("خطاب توصية",
           ["المدينة", "التاريخ", "المرشح", "الشركة", "الوظيفة", "الفترة", "الصفات",
            "التواصل", "الموصي", "وظيفةالموصي"],
           ["الرياض", "2026/12/02", "يوسف منصور", "شركة التوزيع المركزية", "محلل لوجستيات",
            "من مارس 2021 حتى نوفمبر 2026",
            "وقد أظهر خلال هذه الفترة حسّاً عالياً بالمسؤولية والالتزام بالمواعيد وروح الفريق وقدرة كبيرة على حل المشكلات.",
            "+966 55 888 7777", "هند الراشد", "مديرة العمليات"],
           "<right>{Cidade}، {Data}</right>\n<br/>\n<center><h2>خطاب توصية</h2></center>\n<br/>\n"
           "<p><b>إلى من يهمه الأمر،</b></p>\n"
           "<p>يسرني أن أوصي بـ <b>{Recomendado}</b> الذي عمل لدينا في <b>{Empresa}</b> بوظيفة <b>{Cargo}</b> "
           "{Periodo}.</p>\n<p>{Qualidades}</p>\n"
           "<p>أوصي به دون تحفظ، وأنا على استعداد لتقديم أي معلومات إضافية عبر {Contato}.</p>\n<br/>\n"
           "<p>وتفضلوا بقبول فائق الاحترام،</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "fr": ("Lettre de Recommandation",
           ["Ville", "Date", "Candidat", "Entreprise", "Poste", "Periode", "Qualites",
            "Contact", "Signataire", "FonctionSignataire"],
           ["Paris", "02/12/2026", "Lucas Martin", "Distribution Centrale SARL", "Analyste Logistique",
            "de mars 2021 à novembre 2026",
            "Durant cette période, il a fait preuve de rigueur, de ponctualité, d'un excellent esprit d'équipe et d'une grande capacité à résoudre les problèmes.",
            "06 88 77 77 77", "Françoise Roche", "Directrice des Opérations"],
           "<right>{Cidade}, le {Data}</right>\n<br/>\n<center><h2>LETTRE DE RECOMMANDATION</h2></center>\n<br/>\n"
           "<p><b>À qui de droit,</b></p>\n"
           "<p>Je recommande <b>{Recomendado}</b>, qui a travaillé au sein de <b>{Empresa}</b> en tant que <b>{Cargo}</b>, "
           "{Periodo}.</p>\n<p>{Qualidades}</p>\n"
           "<p>Je le/la recommande sans réserve et reste à votre disposition pour tout renseignement au {Contato}.</p>\n<br/>\n"
           "<p>Veuillez agréer mes salutations distinguées,</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "de": ("Empfehlungsschreiben",
           ["Ort", "Datum", "Kandidat", "Firma", "Position", "Zeitraum", "Eigenschaften",
            "Kontakt", "Unterzeichner", "FunktionUnterz"],
           ["Berlin", "02.12.2026", "Lukas Martens", "Zentralvertrieb GmbH", "Logistikanalyst",
            "von März 2021 bis November 2026",
            "In dieser Zeit zeigte er großes Verantwortungsbewusstsein, Pünktlichkeit, ausgezeichnete Teamfähigkeit und eine hohe Problemlösungskompetenz.",
            "+49 170 8887777", "Franziska Roth", "Leiterin Operations"],
           "<right>{Cidade}, den {Data}</right>\n<br/>\n<center><h2>EMPFEHLUNGSSCHREIBEN</h2></center>\n<br/>\n"
           "<p><b>Sehr geehrte Damen und Herren,</b></p>\n"
           "<p>hiermit empfehle ich <b>{Recomendado}</b>, der/die bei der <b>{Empresa}</b> als <b>{Cargo}</b> "
           "{Periodo} tätig war.</p>\n<p>{Qualidades}</p>\n"
           "<p>Ich empfehle diese Person uneingeschränkt und stehe für Rückfragen unter {Contato} gerne zur Verfügung.</p>\n<br/>\n"
           "<p>Mit freundlichen Grüßen</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "hi": ("सिफ़ारिश पत्र",
           ["शहर", "दिनांक", "उम्मीदवार", "कंपनी", "पद", "अवधि", "गुण",
            "संपर्क", "अनुशंसक", "अनुशंसकपद"],
           ["नई दिल्ली", "02/12/2026", "अमित सिंह", "सेंट्रल डिस्ट्रीब्यूटर्स प्रा. लि.", "लॉजिस्टिक्स विश्लेषक",
            "मार्च 2021 से नवंबर 2026 तक",
            "इस दौरान उन्होंने ज़िम्मेदारी, समयबद्धता, उत्कृष्ट टीम भावना और समस्याओं को सुलझाने की बेहतरीन क्षमता दिखाई।",
            "+91 98888 77777", "सुनीता राव", "संचालन प्रबंधक"],
           "<right>{Cidade}, {Data}</right>\n<br/>\n<center><h2>सिफ़ारिश पत्र</h2></center>\n<br/>\n"
           "<p><b>जिसे भी यह संबंधित हो,</b></p>\n"
           "<p>मैं <b>{Recomendado}</b> की सिफ़ारिश करता/करती हूँ, जिन्होंने <b>{Empresa}</b> में <b>{Cargo}</b> के पद पर "
           "{Periodo} कार्य किया।</p>\n<p>{Qualidades}</p>\n"
           "<p>मैं बिना किसी संकोच के उनकी सिफ़ारिश करता/करती हूँ। अधिक जानकारी के लिए {Contato} पर संपर्क करें।</p>\n<br/>\n"
           "<p>सादर,</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "zh": ("推荐信",
           ["城市", "日期", "被推荐人", "公司", "职位", "任职期间", "评价",
            "联系方式", "推荐人", "推荐人职务"],
           ["北京", "2026-12-02", "赵磊", "中央分销有限公司", "物流分析师",
            "2021年3月至2026年11月",
            "在职期间，他认真负责、守时守信，具有出色的团队合作精神和很强的解决问题能力。",
            "139 8888 7777", "孙芳", "运营经理"],
           "<right>{Cidade}，{Data}</right>\n<br/>\n<center><h2>推荐信</h2></center>\n<br/>\n"
           "<p><b>敬启者：</b></p>\n"
           "<p>兹推荐 <b>{Recomendado}</b>，其于{Periodo}在 <b>{Empresa}</b> 担任 <b>{Cargo}</b>。</p>\n<p>{Qualidades}</p>\n"
           "<p>本人郑重推荐，如需进一步了解，请通过 {Contato} 与我联系。</p>\n<br/>\n"
           "<p>此致<br/>敬礼</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
    "ja": ("推薦状",
           ["都市", "日付", "被推薦者", "会社", "職種", "在籍期間", "評価",
            "連絡先", "推薦者", "推薦者役職"],
           ["東京", "2026/12/02", "小林 拓也", "セントラル物流株式会社", "物流アナリスト",
            "2021年3月から2026年11月まで",
            "在籍中は責任感が強く、時間を厳守し、チームワークに優れ、問題解決能力にも非常に長けていました。",
            "090-8888-7777", "森 文子", "業務部長"],
           "<right>{Cidade}、{Data}</right>\n<br/>\n<center><h2>推薦状</h2></center>\n<br/>\n"
           "<p><b>関係各位</b></p>\n"
           "<p><b>{Recomendado}</b> 氏は、{Periodo} <b>{Empresa}</b> にて <b>{Cargo}</b> として勤務しました。</p>\n<p>{Qualidades}</p>\n"
           "<p>同氏を自信を持って推薦いたします。詳細につきましては {Contato} までお問い合わせください。</p>\n<br/>\n"
           "<p>敬具</p>\n<br/><br/>\n<p>" + SIG + "<br/><b>{Recomendante}</b><br/>{CargoRecomendante} — {Empresa}</p>"),
}

# --------------------------------------------------------------------------
# 7. Diploma / Menção honrosa
# --------------------------------------------------------------------------
MENCAO_KEYS = ["Instituicao", "Homenageado", "Motivo", "Cidade", "Data", "Responsavel", "Cargo"]

MENCAO = {
    "pt": ("Diploma de Menção Honrosa",
           ["Instituicao", "Homenageado", "Motivo", "Cidade", "Data", "Responsavel", "Cargo"],
           ["Colégio Monteiro Lobato", "Pedro Henrique Santos",
            "ao excelente desempenho na Olimpíada de Matemática 2026", "São Paulo", "02/12/2026",
            "Maria Cristina Duarte", "Diretora"],
           "<center><h1>MENÇÃO HONROSA</h1>\n<br/>\n<p>{Instituicao} concede a</p>\n<h2>{Homenageado}</h2>\n"
           "<p>esta menção honrosa em reconhecimento {Motivo}.</p>\n<br/>\n<p>{Cidade}, {Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "en": ("Honorable Mention Diploma",
           ["Institution", "Honoree", "Reason", "City", "Date", "Signatory", "Position"],
           ["Lincoln High School", "Peter Henry Sanders",
            "for outstanding performance in the 2026 Mathematics Olympiad", "New York", "12/02/2026",
            "Mary Christine Duke", "Principal"],
           "<center><h1>HONORABLE MENTION</h1>\n<br/>\n<p>{Instituicao} proudly presents to</p>\n<h2>{Homenageado}</h2>\n"
           "<p>this honorable mention {Motivo}.</p>\n<br/>\n<p>{Cidade}, {Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "es": ("Diploma de Mención Honorífica",
           ["Institucion", "Homenajeado", "Motivo", "Ciudad", "Fecha", "Responsable", "Cargo"],
           ["Colegio Miguel de Cervantes", "Pedro Enrique Santos",
            "por su excelente desempeño en la Olimpiada de Matemáticas 2026", "Madrid", "02/12/2026",
            "María Cristina Durán", "Directora"],
           "<center><h1>MENCIÓN HONORÍFICA</h1>\n<br/>\n<p>{Instituicao} otorga a</p>\n<h2>{Homenageado}</h2>\n"
           "<p>la presente mención honorífica {Motivo}.</p>\n<br/>\n<p>{Cidade}, {Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "ru": ("Почётная грамота",
           ["Организация", "Награждаемый", "Основание", "Город", "Дата", "Руководитель", "Должность"],
           ["Гимназия № 1", "Пётр Сергеев",
            "за отличное выступление на Математической олимпиаде 2026 года", "Москва", "02.12.2026",
            "Мария Дунаева", "Директор"],
           "<center><h1>ПОЧЁТНАЯ ГРАМОТА</h1>\n<br/>\n<p>{Instituicao} награждает</p>\n<h2>{Homenageado}</h2>\n"
           "<p>{Motivo}.</p>\n<br/>\n<p>{Cidade}, {Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "ar": ("شهادة تقدير",
           ["الجهة", "المكرم", "السبب", "المدينة", "التاريخ", "المسؤول", "المنصب"],
           ["مدارس النخبة الأهلية", "فيصل الحربي",
            "تقديراً لتميزه في أولمبياد الرياضيات 2026", "الرياض", "2026/12/02",
            "د. منى القحطاني", "مديرة المدرسة"],
           "<center><h1>شهادة تقدير</h1>\n<br/>\n<p>تمنح {Instituicao}</p>\n<h2>{Homenageado}</h2>\n"
           "<p>هذه الشهادة {Motivo}.</p>\n<br/>\n<p>{Cidade}، {Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "fr": ("Diplôme de Mention Honorable",
           ["Etablissement", "Laureat", "Motif", "Ville", "Date", "Responsable", "Fonction"],
           ["Lycée Victor Hugo", "Pierre-Henri Simon",
            "pour son excellente performance aux Olympiades de Mathématiques 2026", "Paris", "02/12/2026",
            "Marie-Christine Dupont", "Proviseure"],
           "<center><h1>MENTION HONORABLE</h1>\n<br/>\n<p>{Instituicao} décerne à</p>\n<h2>{Homenageado}</h2>\n"
           "<p>la présente mention honorable {Motivo}.</p>\n<br/>\n<p>{Cidade}, le {Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "de": ("Ehrenurkunde",
           ["Einrichtung", "Geehrter", "Anlass", "Ort", "Datum", "Unterzeichner", "Funktion"],
           ["Goethe-Gymnasium", "Peter Heinrich Sander",
            "für die hervorragende Leistung bei der Mathematik-Olympiade 2026", "Berlin", "02.12.2026",
            "Maria Christine Dürr", "Schulleiterin"],
           "<center><h1>EHRENURKUNDE</h1>\n<br/>\n<p>Das {Instituicao} verleiht</p>\n<h2>{Homenageado}</h2>\n"
           "<p>diese Ehrenurkunde {Motivo}.</p>\n<br/>\n<p>{Cidade}, den {Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "hi": ("सम्मान प्रमाण पत्र",
           ["संस्थान", "सम्मानित", "कारण", "शहर", "दिनांक", "हस्ताक्षरकर्ता", "पद"],
           ["सरस्वती विद्या मंदिर", "आदित्य वर्मा",
            "गणित ओलंपियाड 2026 में उत्कृष्ट प्रदर्शन के लिए", "नई दिल्ली", "02/12/2026",
            "डॉ. सरिता मिश्रा", "प्रधानाचार्या"],
           "<center><h1>सम्मान प्रमाण पत्र</h1>\n<br/>\n<p>{Instituicao} द्वारा</p>\n<h2>{Homenageado}</h2>\n"
           "<p>को {Motivo} यह सम्मान प्रदान किया जाता है।</p>\n<br/>\n<p>{Cidade}, {Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "zh": ("荣誉证书",
           ["颁发单位", "获奖者", "获奖事由", "城市", "日期", "负责人", "职务"],
           ["北京市第一中学", "张子轩",
            "在2026年数学奥林匹克竞赛中表现优异", "北京", "2026-12-02",
            "王丽华", "校长"],
           "<center><h1>荣誉证书</h1>\n<br/>\n<h2>{Homenageado}</h2>\n"
           "<p>同学{Motivo}，特发此证，以资鼓励。</p>\n<br/>\n<p>{Instituicao}</p>\n<p>{Cidade}，{Data}</p>\n<br/><br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
    "ja": ("表彰状",
           ["団体", "受賞者", "表彰理由", "都市", "日付", "代表者", "役職"],
           ["東京第一中学校", "田中 悠斗",
            "あなたは2026年数学オリンピックにおいて優秀な成績を収めました", "東京", "2026/12/02",
            "高橋 真理子", "校長"],
           "<center><h1>表彰状</h1>\n<br/>\n<h2>{Homenageado} 殿</h2>\n"
           "<p>{Motivo}。<br/>よってその栄誉を称えここに表彰します。</p>\n<br/>\n<p>{Cidade}、{Data}</p>\n<p>{Instituicao}</p>\n<br/><br/>\n"
           + SIG + "<br/><b>{Responsavel}</b><br/>{Cargo}</center>"),
}

# --------------------------------------------------------------------------
# 8. Ficha de cadastro de cliente
# --------------------------------------------------------------------------
FICHA_KEYS = ["Empresa", "Codigo", "DataCadastro", "Nome", "Documento", "Nascimento", "Endereco",
              "Bairro", "Cidade", "CEP", "Telefone", "Email", "Observacoes"]

FICHA = {
    "pt": ("Ficha de Cadastro de Cliente",
           ["Empresa", "Codigo", "DataCadastro", "Nome", "Documento", "Nascimento", "Endereco",
            "Bairro", "Cidade", "CEP", "Telefone", "Email", "Observacoes"],
           ["Mercado Bom Preço", "CLI-00087", "02/12/2026", "Roberta Gomes", "234.567.890-11", "15/04/1988",
            "Rua das Acácias, 250", "Jardim Primavera", "Campinas/SP", "13000-000", "(19) 99876-5432",
            "roberta.gomes@exemplo.com", "Prefere contato por WhatsApp."],
           "<center><h1>FICHA DE CADASTRO DE CLIENTE</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>Código:</b> {Codigo} · <b>Data de cadastro:</b> {DataCadastro}</p>\n"
           "<p><b>Nome / Razão social:</b> {Nome}</p>\n<p><b>CPF/CNPJ:</b> {Documento} · <b>Nascimento:</b> {Nascimento}</p>\n"
           "<p><b>Endereço:</b> {Endereco} — {Bairro}</p>\n<p><b>Cidade/UF:</b> {Cidade} · <b>CEP:</b> {CEP}</p>\n"
           "<p><b>Telefone:</b> {Telefone} · <b>E-mail:</b> {Email}</p>\n<p><b>Observações:</b> {Observacoes}</p>\n<hr/>\n"
           "<p><small>Declaro que as informações acima são verdadeiras e autorizo seu uso para fins de cadastro.</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>Assinatura do cliente</center>"),
    "en": ("Customer Registration Form",
           ["Company", "CustomerID", "RegDate", "Name", "TaxID", "BirthDate", "Address",
            "District", "City", "ZipCode", "Phone", "Email", "Notes"],
           ["Good Price Market", "CUS-00087", "12/02/2026", "Roberta Gomez", "234-56-7890", "04/15/1988",
            "250 Acacia St", "Spring Garden", "Boston, MA", "02108", "(617) 555-0143",
            "roberta.gomez@example.com", "Prefers contact by text message."],
           "<center><h1>CUSTOMER REGISTRATION FORM</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>Customer ID:</b> {Codigo} · <b>Registration date:</b> {DataCadastro}</p>\n"
           "<p><b>Name / Company:</b> {Nome}</p>\n<p><b>Tax ID:</b> {Documento} · <b>Date of birth:</b> {Nascimento}</p>\n"
           "<p><b>Address:</b> {Endereco} — {Bairro}</p>\n<p><b>City/State:</b> {Cidade} · <b>ZIP:</b> {CEP}</p>\n"
           "<p><b>Phone:</b> {Telefone} · <b>E-mail:</b> {Email}</p>\n<p><b>Notes:</b> {Observacoes}</p>\n<hr/>\n"
           "<p><small>I declare that the information above is true and authorize its use for registration purposes.</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>Customer signature</center>"),
    "es": ("Ficha de Registro de Cliente",
           ["Empresa", "Codigo", "FechaAlta", "Nombre", "Documento", "Nacimiento", "Direccion",
            "Barrio", "Ciudad", "CP", "Telefono", "Email", "Observaciones"],
           ["Mercado Buen Precio", "CLI-00087", "02/12/2026", "Roberta Gómez", "12345678Z", "15/04/1988",
            "Calle de las Acacias, 25", "Jardín Primavera", "Valencia", "46001", "+34 612 345 678",
            "roberta.gomez@ejemplo.com", "Prefiere contacto por WhatsApp."],
           "<center><h1>FICHA DE REGISTRO DE CLIENTE</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>Código:</b> {Codigo} · <b>Fecha de alta:</b> {DataCadastro}</p>\n"
           "<p><b>Nombre / Razón social:</b> {Nome}</p>\n<p><b>DNI/NIF:</b> {Documento} · <b>Nacimiento:</b> {Nascimento}</p>\n"
           "<p><b>Dirección:</b> {Endereco} — {Bairro}</p>\n<p><b>Ciudad:</b> {Cidade} · <b>C.P.:</b> {CEP}</p>\n"
           "<p><b>Teléfono:</b> {Telefone} · <b>E-mail:</b> {Email}</p>\n<p><b>Observaciones:</b> {Observacoes}</p>\n<hr/>\n"
           "<p><small>Declaro que los datos anteriores son verídicos y autorizo su uso para fines de registro.</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>Firma del cliente</center>"),
    "ru": ("Анкета клиента",
           ["Компания", "КодКлиента", "ДатаРегистрации", "ФИО", "ИНН", "ДатаРождения", "Адрес",
            "Район", "Город", "Индекс", "Телефон", "Email", "Примечания"],
           ["Супермаркет «Выгодный»", "КЛ-00087", "02.12.2026", "Роберта Гомзякова", "771234567890", "15.04.1988",
            "ул. Акациевая, 25", "Весенний", "Казань", "420000", "+7 917 987-65-43",
            "roberta@primer.ru", "Предпочитает связь через мессенджер."],
           "<center><h1>АНКЕТА КЛИЕНТА</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>Код клиента:</b> {Codigo} · <b>Дата регистрации:</b> {DataCadastro}</p>\n"
           "<p><b>ФИО / Наименование:</b> {Nome}</p>\n<p><b>ИНН:</b> {Documento} · <b>Дата рождения:</b> {Nascimento}</p>\n"
           "<p><b>Адрес:</b> {Endereco} — {Bairro}</p>\n<p><b>Город:</b> {Cidade} · <b>Индекс:</b> {CEP}</p>\n"
           "<p><b>Телефон:</b> {Telefone} · <b>E-mail:</b> {Email}</p>\n<p><b>Примечания:</b> {Observacoes}</p>\n<hr/>\n"
           "<p><small>Подтверждаю достоверность указанных данных и даю согласие на их обработку.</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>Подпись клиента</center>"),
    "ar": ("استمارة تسجيل عميل",
           ["الشركة", "رقمالعميل", "تاريخالتسجيل", "الاسم", "الهوية", "تاريخالميلاد", "العنوان",
            "الحي", "المدينة", "الرمزالبريدي", "الهاتف", "البريد", "ملاحظات"],
           ["أسواق السعر الجيد", "CLI-00087", "2026/12/02", "رنا الغامدي", "1098765432", "1988/04/15",
            "شارع الأكاسيا 25", "حي الربيع", "الدمام", "32241", "+966 50 987 6543",
            "rana@example.com", "تفضل التواصل عبر واتساب."],
           "<center><h1>استمارة تسجيل عميل</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>رقم العميل:</b> {Codigo} · <b>تاريخ التسجيل:</b> {DataCadastro}</p>\n"
           "<p><b>الاسم / اسم المنشأة:</b> {Nome}</p>\n<p><b>رقم الهوية:</b> {Documento} · <b>تاريخ الميلاد:</b> {Nascimento}</p>\n"
           "<p><b>العنوان:</b> {Endereco} — {Bairro}</p>\n<p><b>المدينة:</b> {Cidade} · <b>الرمز البريدي:</b> {CEP}</p>\n"
           "<p><b>الهاتف:</b> {Telefone} · <b>البريد الإلكتروني:</b> {Email}</p>\n<p><b>ملاحظات:</b> {Observacoes}</p>\n<hr/>\n"
           "<p><small>أقر بصحة البيانات أعلاه وأوافق على استخدامها لأغراض التسجيل.</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>توقيع العميل</center>"),
    "fr": ("Fiche d'Inscription Client",
           ["Entreprise", "CodeClient", "DateInscription", "Nom", "Identifiant", "Naissance", "Adresse",
            "Quartier", "Ville", "CodePostal", "Telephone", "Email", "Remarques"],
           ["Marché Bon Prix", "CLI-00087", "02/12/2026", "Roberte Gomez", "1 88 04 75 123 456 78", "15/04/1988",
            "25 rue des Acacias", "Les Jardins", "Lyon", "69001", "06 98 76 54 32",
            "roberte.gomez@exemple.fr", "Préfère être contactée par SMS."],
           "<center><h1>FICHE D'INSCRIPTION CLIENT</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>Code client :</b> {Codigo} · <b>Date d'inscription :</b> {DataCadastro}</p>\n"
           "<p><b>Nom / Raison sociale :</b> {Nome}</p>\n<p><b>Identifiant :</b> {Documento} · <b>Date de naissance :</b> {Nascimento}</p>\n"
           "<p><b>Adresse :</b> {Endereco} — {Bairro}</p>\n<p><b>Ville :</b> {Cidade} · <b>Code postal :</b> {CEP}</p>\n"
           "<p><b>Téléphone :</b> {Telefone} · <b>E-mail :</b> {Email}</p>\n<p><b>Remarques :</b> {Observacoes}</p>\n<hr/>\n"
           "<p><small>Je certifie l'exactitude des informations ci-dessus et autorise leur utilisation à des fins d'inscription.</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>Signature du client</center>"),
    "de": ("Kundenstammblatt",
           ["Firma", "KundenNr", "Erfassungsdatum", "Name", "SteuerID", "Geburtsdatum", "Strasse",
            "Ortsteil", "Ort", "PLZ", "Telefon", "Email", "Bemerkungen"],
           ["Markt Guter Preis", "KD-00087", "02.12.2026", "Roberta Gomes", "12 345 678 901", "15.04.1988",
            "Akazienweg 25", "Frühlingsgarten", "Hamburg", "20095", "+49 171 9876543",
            "roberta.gomes@beispiel.de", "Bevorzugt Kontakt per Messenger."],
           "<center><h1>KUNDENSTAMMBLATT</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>Kundennummer:</b> {Codigo} · <b>Erfasst am:</b> {DataCadastro}</p>\n"
           "<p><b>Name / Firma:</b> {Nome}</p>\n<p><b>Steuer-ID:</b> {Documento} · <b>Geburtsdatum:</b> {Nascimento}</p>\n"
           "<p><b>Anschrift:</b> {Endereco} — {Bairro}</p>\n<p><b>Ort:</b> {Cidade} · <b>PLZ:</b> {CEP}</p>\n"
           "<p><b>Telefon:</b> {Telefone} · <b>E-Mail:</b> {Email}</p>\n<p><b>Bemerkungen:</b> {Observacoes}</p>\n<hr/>\n"
           "<p><small>Ich bestätige die Richtigkeit der obigen Angaben und willige in deren Verwendung zu Erfassungszwecken ein.</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>Unterschrift des Kunden</center>"),
    "hi": ("ग्राहक पंजीकरण फ़ॉर्म",
           ["कंपनी", "ग्राहककोड", "पंजीकरणतिथि", "नाम", "पैन", "जन्मतिथि", "पता",
            "मोहल्ला", "शहर", "पिनकोड", "फ़ोन", "ईमेल", "टिप्पणी"],
           ["सस्ता बाज़ार", "CUS-00087", "02/12/2026", "रोहिणी गुप्ता", "ABCDE1234F", "15/04/1988",
            "25, बबूल मार्ग", "बसंत विहार", "जयपुर", "302001", "+91 98765 43210",
            "rohini@example.in", "व्हाट्सऐप पर संपर्क पसंद करती हैं।"],
           "<center><h1>ग्राहक पंजीकरण फ़ॉर्म</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>ग्राहक कोड:</b> {Codigo} · <b>पंजीकरण तिथि:</b> {DataCadastro}</p>\n"
           "<p><b>नाम / फर्म:</b> {Nome}</p>\n<p><b>पैन:</b> {Documento} · <b>जन्मतिथि:</b> {Nascimento}</p>\n"
           "<p><b>पता:</b> {Endereco} — {Bairro}</p>\n<p><b>शहर:</b> {Cidade} · <b>पिन कोड:</b> {CEP}</p>\n"
           "<p><b>फ़ोन:</b> {Telefone} · <b>ईमेल:</b> {Email}</p>\n<p><b>टिप्पणी:</b> {Observacoes}</p>\n<hr/>\n"
           "<p><small>मैं घोषणा करता/करती हूँ कि उपरोक्त जानकारी सत्य है और पंजीकरण हेतु इसके उपयोग की अनुमति देता/देती हूँ।</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>ग्राहक के हस्ताक्षर</center>"),
    "zh": ("客户登记表",
           ["公司", "客户编号", "登记日期", "姓名", "证件号", "出生日期", "地址",
            "街道", "城市", "邮编", "电话", "邮箱", "备注"],
           ["好价超市", "KH-00087", "2026-12-02", "周婷", "310101198804151234", "1988-04-15",
            "槐树路25号", "春园小区", "杭州", "310000", "136 9876 5432",
            "zhouting@example.cn", "优先通过微信联系。"],
           "<center><h1>客户登记表</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>客户编号：</b>{Codigo} · <b>登记日期：</b>{DataCadastro}</p>\n"
           "<p><b>姓名 / 单位：</b>{Nome}</p>\n<p><b>证件号：</b>{Documento} · <b>出生日期：</b>{Nascimento}</p>\n"
           "<p><b>地址：</b>{Endereco} — {Bairro}</p>\n<p><b>城市：</b>{Cidade} · <b>邮编：</b>{CEP}</p>\n"
           "<p><b>电话：</b>{Telefone} · <b>邮箱：</b>{Email}</p>\n<p><b>备注：</b>{Observacoes}</p>\n<hr/>\n"
           "<p><small>本人确认以上信息真实有效，并同意将其用于客户登记。</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>客户签名</center>"),
    "ja": ("顧客登録票",
           ["会社", "顧客番号", "登録日", "氏名", "番号", "生年月日", "住所",
            "地区", "都市", "郵便番号", "電話", "メール", "備考"],
           ["グッドプライス・マーケット", "CUS-00087", "2026/12/02", "後藤 礼子", "ID 87654321", "1988/04/15",
            "アカシア通り25", "春日町", "横浜市", "220-0001", "090-9876-5432",
            "reiko.goto@example.jp", "連絡はLINEを希望。"],
           "<center><h1>顧客登録票</h1><h3>{Empresa}</h3></center>\n<hr/>\n"
           "<p><b>顧客番号：</b>{Codigo} · <b>登録日：</b>{DataCadastro}</p>\n"
           "<p><b>氏名 / 会社名：</b>{Nome}</p>\n<p><b>番号：</b>{Documento} · <b>生年月日：</b>{Nascimento}</p>\n"
           "<p><b>住所：</b>{Endereco} — {Bairro}</p>\n<p><b>都市：</b>{Cidade} · <b>郵便番号：</b>{CEP}</p>\n"
           "<p><b>電話：</b>{Telefone} · <b>メール：</b>{Email}</p>\n<p><b>備考：</b>{Observacoes}</p>\n<hr/>\n"
           "<p><small>上記の内容に相違ないことを確認し、登録目的での利用に同意します。</small></p>\n<br/><br/>\n"
           "<center>" + SIG + "<br/>お客様署名</center>"),
}

_MODELOS = [
    (CERT_KEYS, CERT),
    (CASA_KEYS, CASA),
    (EVT_KEYS, EVT),
    (CRACHA_KEYS, CRACHA),
    (VALE_KEYS, VALE),
    (CARTA_KEYS, CARTA),
    (MENCAO_KEYS, MENCAO),
    (FICHA_KEYS, FICHA),
]


def _montar(keys, nome, rotulos, valores, html):
    assert len(rotulos) == len(keys) == len(valores), (nome, len(keys), len(rotulos), len(valores))
    assert len(rotulos) <= 20, nome
    for r in rotulos:
        assert " " not in r and len(r) <= 20, (nome, r)
    texto = html
    for k, r in zip(keys, rotulos):
        texto = texto.replace("{" + k + "}", "[" + r + "]")
    assert "{" not in texto and "}" not in texto, (nome, texto)
    return (nome, texto, list(rotulos), list(valores))


def extras(lang: str):
    """Lista de (nome, html, rotulos, valores) dos modelos extras no idioma."""
    return [_montar(keys, *tabela[lang]) for keys, tabela in _MODELOS]


EXTRAS = {lang: extras(lang) for lang in LANGS}
