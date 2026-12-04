#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Gera versões localizadas do banco SQLite (db/etiqueta_<lang>.db) para os 10 idiomas
suportados pelo Etiquetas (pt, en, es, ru, ar, fr, de, hi, zh, ja), mantendo o esquema
idêntico ao db/etiqueta.db original.
"""

import os
import shutil
import sqlite3
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modelos_extras import EXTRAS  # noqa: E402  (certificado, convites, crachá etc.)

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_DIR = os.path.join(BASE_DIR, "db")
ORIG_DB = os.path.join(DB_DIR, "etiqueta.db")

LANG_NAMES = {
    "pt": "Português (Brasil)",
    "en": "English",
    "es": "Español",
    "ru": "Русский",
    "ar": "العربية",
    "fr": "Français",
    "de": "Deutsch",
    "hi": "हिन्दी",
    "zh": "简体中文",
    "ja": "日本語",
}

CALENDAR_EVENTS = {
    "pt": [
        (1, 12, 2026, "Abertura do Mês / Planejamento", "azul"),
        (10, 12, 2026, "Reunião Geral da Equipe", "normal"),
        (20, 12, 2026, "Fechamento / Inventário", "verde"),
        (25, 12, 2026, "Natal", "vermelho"),
    ],
    "en": [
        (1, 12, 2026, "Month Opening / Planning", "azul"),
        (10, 12, 2026, "General Team Meeting", "normal"),
        (20, 12, 2026, "Closing / Inventory", "verde"),
        (25, 12, 2026, "Christmas", "vermelho"),
    ],
    "es": [
        (1, 12, 2026, "Apertura del Mes / Planificación", "azul"),
        (10, 12, 2026, "Reunión General del Equipo", "normal"),
        (20, 12, 2026, "Cierre / Inventario", "verde"),
        (25, 12, 2026, "Navidad", "vermelho"),
    ],
    "ru": [
        (1, 12, 2026, "Открытие месяца / Планирование", "azul"),
        (10, 12, 2026, "Общее собрание команды", "normal"),
        (20, 12, 2026, "Закрытие / Инвентаризация", "verde"),
        (25, 12, 2026, "Рождество", "vermelho"),
    ],
    "ar": [
        (1, 12, 2026, "افتتاح الشهر / التخطيط", "azul"),
        (10, 12, 2026, "الاجتماع العام للفريق", "normal"),
        (20, 12, 2026, "الإغلاق / الجرد", "verde"),
        (25, 12, 2026, "عيد الميلاد", "vermelho"),
    ],
    "fr": [
        (1, 12, 2026, "Ouverture du mois / Planification", "azul"),
        (10, 12, 2026, "Réunion générale d'équipe", "normal"),
        (20, 12, 2026, "Clôture / Inventaire", "verde"),
        (25, 12, 2026, "Noël", "vermelho"),
    ],
    "de": [
        (1, 12, 2026, "Monatseröffnung / Planung", "azul"),
        (10, 12, 2026, "Allgemeine Teambesprechung", "normal"),
        (20, 12, 2026, "Monatsabschluss / Inventur", "verde"),
        (25, 12, 2026, "Weihnachten", "vermelho"),
    ],
    "hi": [
        (1, 12, 2026, "माह का आरंभ / योजना", "azul"),
        (10, 12, 2026, "सामान्य टीम बैठक", "normal"),
        (20, 12, 2026, "समापन / इन्वेंटरी", "verde"),
        (25, 12, 2026, "क्रिसमस", "vermelho"),
    ],
    "zh": [
        (1, 12, 2026, "月初启动 / 规划", "azul"),
        (10, 12, 2026, "团队全体会议", "normal"),
        (20, 12, 2026, "月末结算 / 盘点", "verde"),
        (25, 12, 2026, "圣诞节", "vermelho"),
    ],
    "ja": [
        (1, 12, 2026, "月初計画・ミーティング", "azul"),
        (10, 12, 2026, "全体チーム会議", "normal"),
        (20, 12, 2026, "締め処理・棚卸し", "verde"),
        (25, 12, 2026, "クリスマス", "vermelho"),
    ],
}

# Cada idioma define os 8 modelos de nota:
# (nome, html, [rotulos], [valores_exemplo])
TEMPLATES = {
    "en": [
        (
            "Standard Receipt",
            "<center><h1>PAYMENT RECEIPT</h1></center>\n<hr/>\n"
            "<p>Received from <b>[Client]</b>, Tax ID <b>[Document]</b>, the amount of <b>$ [Amount]</b>.</p>\n"
            "<p>Regarding: <i>[Reference]</i>.</p>\n<br/>\n"
            "<right>[City], [Date]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Issuer]</b></center>",
            ["Client", "Document", "Amount", "Reference", "City", "Date", "Issuer"],
            ["John Smith", "123-45-6789", "250.00", "Maintenance services rendered", "New York", "12/02/2026", "Example Company LLC"],
        ),
        (
            "Medical Certificate",
            "<center><h1>MEDICAL CERTIFICATE</h1><h3>[Clinic]</h3></center>\n<hr/>\n"
            "<p>I certify that patient <b>[Patient]</b>, ID <b>[Document]</b>, was under medical care on <b>[Date]</b>, from <b>[StartTime]</b> to <b>[EndTime]</b>.</p>\n"
            "<p>Requires <b>[DaysOff]</b> day(s) of leave from work/school activities.</p>\n"
            "<p>ICD-10 (optional): <b>[ICD]</b></p>\n<br/>\n"
            "<right>[City], [Date]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Doctor]</b><br/>License: [License]</center>",
            ["Clinic", "Patient", "Document", "Date", "StartTime", "EndTime", "DaysOff", "ICD", "City", "Doctor", "License"],
            ["Integral Health Clinic", "Mary Johnson", "ID 98.765.432-1", "12/02/2026", "09:00", "10:30", "2", "J00", "New York", "Dr. Charles Miller", "MD-123456"],
        ),
        (
            "Medical Prescription",
            "<center><h1>MEDICAL PRESCRIPTION</h1><h3>[Clinic]</h3></center>\n<hr/>\n"
            "<p><b>Patient:</b> [Patient]</p>\n<br/>\n"
            "<p><b>Oral Use:</b></p>\n<ul>\n"
            "<li><b>[Medicine1]</b><br/><i>[Dosage1]</i></li>\n"
            "<li><b>[Medicine2]</b><br/><i>[Dosage2]</i></li>\n</ul>\n"
            "<p><b>Notes:</b> [Notes]</p>\n<br/>\n"
            "<right>[City], [Date]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Doctor]</b><br/>License: [License]</center>",
            ["Clinic", "Patient", "Medicine1", "Dosage1", "Medicine2", "Dosage2", "Notes", "City", "Date", "Doctor", "License"],
            ["Integral Health Clinic", "Mary Johnson", "Amoxicillin 500 mg (1 box)", "Take 1 capsule every 8 hours for 7 days.", "Ibuprofen 400 mg (1 box)", "Take 1 tablet every 6 hours if pain or fever.", "Stay hydrated and return after 7 days if symptoms persist.", "New York", "12/02/2026", "Dr. Charles Miller", "MD-123456"],
        ),
        (
            "Service Order (SO)",
            "<center><h1>SERVICE ORDER #[OrderNo]</h1><h3>[Company]</h3></center>\n<hr/>\n"
            "<p><b>Client:</b> [Client] · <b>Phone:</b> [Phone]</p>\n"
            "<p><b>Equipment / Item:</b> [Equipment]</p>\n"
            "<p><b>Reported Issue:</b> [Issue]</p>\n"
            "<p><b>Service Performed:</b> [Service]</p>\n"
            "<p><b>Total Amount:</b> $ [Amount] · <b>Warranty:</b> [Warranty]</p>\n<br/>\n"
            "<right>[City], [Date]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Responsible]</b></center>",
            ["Company", "OrderNo", "Client", "Phone", "Equipment", "Issue", "Service", "Amount", "Warranty", "City", "Date", "Responsible"],
            ["TecnoFix Technical Support", "2026-0042", "David Brown", "(212) 555-0192", "Dell Inspiron 15 Laptop", "Does not power on when charger is connected.", "DC Jack replacement and internal cleaning.", "320.00", "90 days", "New York", "12/02/2026", "Marcelo Tech LLC"],
        ),
        (
            "Commercial Quote",
            "<center><h1>COMMERCIAL QUOTE</h1><h3>[Company]</h3></center>\n<hr/>\n"
            "<p><b>Client:</b> [Client] · <b>Contact:</b> [Contact]</p>\n"
            "<p><b>Items / Services:</b></p>\n<ul>\n<li>[Item1]</li>\n<li>[Item2]</li>\n</ul>\n"
            "<p><b>Total Amount:</b> $ [Total] · <b>Terms:</b> [Terms]</p>\n"
            "<p><i>Quote validity: [Validity]</i></p>\n<br/>\n"
            "<right>[City], [Date]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Seller]</b></center>",
            ["Company", "Client", "Contact", "Item1", "Item2", "Total", "Terms", "Validity", "City", "Date", "Seller"],
            ["Horizon Commerce LLC", "Good View Market", "(212) 555-0144", "10x Thermal Label Rolls 100x50 mm — $ 450.00", "2x Wax Ribbons 110x74 m — $ 70.00", "520.00", "Wire Transfer or Net 15", "10 calendar days", "New York", "12/02/2026", "Anna · Sales"],
        ),
        (
            "Attendance Certificate",
            "<center><h1>ATTENDANCE CERTIFICATE</h1><h3>[Clinic]</h3></center>\n<hr/>\n"
            "<p>We certify that <b>[Name]</b>, ID <b>[Document]</b>, attended this unit on <b>[Date]</b>, from <b>[InTime]</b> to <b>[OutTime]</b>, as <b>[Status]</b>.</p>\n<br/>\n"
            "<right>[City], [Date]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Responsible]</b></center>",
            ["Clinic", "Name", "Document", "Date", "InTime", "OutTime", "Status", "City", "Responsible"],
            ["Integral Health Clinic", "Sarah Williams", "ID 234.567.890", "12/02/2026", "14:00", "15:20", "Patient in consultation", "New York", "Reception / Dr. Charles Miller"],
        ),
        (
            "Delivery Receipt",
            "<center><h1>DELIVERY RECEIPT</h1></center>\n<hr/>\n"
            "<p><b>Order / Invoice:</b> [Order] · <b>Packages:</b> [Packages]</p>\n"
            "<p><b>Sender:</b> [Sender]</p>\n"
            "<p><b>Recipient:</b> [Recipient]</p>\n"
            "<p><b>Address:</b> [Address]</p>\n"
            "<p><b>Notes:</b> [Notes]</p>\n<hr/>\n"
            "<p>Received on <b>[DateTime]</b> by: <b>[Receiver]</b> (ID: [ReceiverID])</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>Receiver Signature</center>",
            ["Order", "Packages", "Sender", "Recipient", "Address", "Notes", "DateTime", "Receiver", "ReceiverID"],
            ["ORD-9081", "3 boxes", "Central Distributors LLC", "Downtown South Store", "350 5th Ave, New York, NY", "Deliver at Dock B", "12/02/2026 14:58", "Mark Anthony", "ID 45.678.901"],
        ),
        (
            "Rent Receipt",
            "<center><h1>RENT RECEIPT</h1></center>\n<hr/>\n"
            "<p>Received from <b>[Tenant]</b> (ID: [TenantID]) the total amount of <b>$ [Total]</b>, for rent of the property at <b>[Property]</b>, period <b>[Period]</b>.</p>\n<ul>\n"
            "<li>Rent: $ [RentAmount]</li>\n"
            "<li>HOA / Taxes: $ [Charges]</li>\n</ul>\n"
            "<right>[City], [Date]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Landlord]</b><br/>ID: [LandlordID]</center>",
            ["Tenant", "TenantID", "Total", "Property", "Period", "RentAmount", "Charges", "City", "Date", "Landlord", "LandlordID"],
            ["Daniel Parker", "345-67-8901", "2,150.00", "120 Flower St, Apt 34", "12/2026", "1,800.00", "350.00", "New York", "12/02/2026", "Robert Hayes", "111-22-3334"],
        ),
    ],
    "es": [
        (
            "Recibo Estándar",
            "<center><h1>RECIBO DE PAGO</h1></center>\n<hr/>\n"
            "<p>Recibí(mos) de <b>[Cliente]</b>, con documento <b>[Documento]</b>, la suma de <b>$ [Valor]</b>.</p>\n"
            "<p>En concepto de: <i>[Concepto]</i>.</p>\n<br/>\n"
            "<right>[Ciudad], [Fecha]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Emisor]</b></center>",
            ["Cliente", "Documento", "Valor", "Concepto", "Ciudad", "Fecha", "Emisor"],
            ["Juan Pérez", "12.345.678-9", "250,00", "Prestación de servicios de mantenimiento", "Madrid", "02/12/2026", "Empresa Ejemplo S.L."],
        ),
        (
            "Certificado Médico",
            "<center><h1>CERTIFICADO MÉDICO</h1><h3>[Clinica]</h3></center>\n<hr/>\n"
            "<p>Certifico que el/la paciente <b>[Paciente]</b>, con documento <b>[Documento]</b>, estuvo bajo atención médica el <b>[Fecha]</b>, de <b>[HoraInicio]</b> a <b>[HoraFin]</b>.</p>\n"
            "<p>Requiere <b>[DiasReposo]</b> día(s) de reposo de sus actividades.</p>\n"
            "<p>CIE-10 (opcional): <b>[CIE]</b></p>\n<br/>\n"
            "<right>[Ciudad], [Fecha]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Medico]</b><br/>Col.: [Colegiado]</center>",
            ["Clinica", "Paciente", "Documento", "Fecha", "HoraInicio", "HoraFin", "DiasReposo", "CIE", "Ciudad", "Medico", "Colegiado"],
            ["Clínica Salud Integral", "María López García", "DNI 12345678A", "02/12/2026", "09:00", "10:30", "2", "J00", "Madrid", "Dr. Carlos Méndez", "COL 123456"],
        ),
        (
            "Receta Médica",
            "<center><h1>RECETA MÉDICA</h1><h3>[Clinica]</h3></center>\n<hr/>\n"
            "<p><b>Paciente:</b> [Paciente]</p>\n<br/>\n"
            "<p><b>Vía Oral:</b></p>\n<ul>\n"
            "<li><b>[Medicamento1]</b><br/><i>[Posologia1]</i></li>\n"
            "<li><b>[Medicamento2]</b><br/><i>[Posologia2]</i></li>\n</ul>\n"
            "<p><b>Observaciones:</b> [Observaciones]</p>\n<br/>\n"
            "<right>[Ciudad], [Fecha]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Medico]</b><br/>Col.: [Colegiado]</center>",
            ["Clinica", "Paciente", "Medicamento1", "Posologia1", "Medicamento2", "Posologia2", "Observaciones", "Ciudad", "Fecha", "Medico", "Colegiado"],
            ["Clínica Salud Integral", "María López García", "Amoxicilina 500 mg (1 caja)", "Tomar 1 cápsula cada 8 horas durante 7 días.", "Ibuprofeno 400 mg (1 caja)", "Tomar 1 comprimido cada 6 horas si hay dolor o fiebre.", "Mantener hidratación y volver tras 7 días si persisten los síntomas.", "Madrid", "02/12/2026", "Dr. Carlos Méndez", "COL 123456"],
        ),
        (
            "Orden de Servicio (OS)",
            "<center><h1>ORDEN DE SERVICIO Nº [NumeroOS]</h1><h3>[Empresa]</h3></center>\n<hr/>\n"
            "<p><b>Cliente:</b> [Cliente] · <b>Teléfono:</b> [Telefono]</p>\n"
            "<p><b>Equipo / Artículo:</b> [Equipo]</p>\n"
            "<p><b>Falla Reportada:</b> [Falla]</p>\n"
            "<p><b>Servicio Realizado:</b> [Servicio]</p>\n"
            "<p><b>Valor Total:</b> $ [Valor] · <b>Garantía:</b> [Garantia]</p>\n<br/>\n"
            "<right>[Ciudad], [Fecha]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Responsable]</b></center>",
            ["Empresa", "NumeroOS", "Cliente", "Telefono", "Equipo", "Falla", "Servicio", "Valor", "Garantia", "Ciudad", "Fecha", "Responsable"],
            ["TecnoFix Soporte Técnico", "2026-0042", "Carlos Lima", "(91) 555-4321", "Portátil Dell Inspiron 15", "No enciende al conectar el cargador.", "Cambio de conector DC Jack y limpieza interna.", "320,00", "90 días", "Madrid", "02/12/2026", "Marcelo Técnica S.L."],
        ),
        (
            "Presupuesto Comercial",
            "<center><h1>PRESUPUESTO COMERCIAL</h1><h3>[Empresa]</h3></center>\n<hr/>\n"
            "<p><b>Cliente:</b> [Cliente] · <b>Contacto:</b> [Contacto]</p>\n"
            "<p><b>Artículos / Servicios:</b></p>\n<ul>\n<li>[Item1]</li>\n<li>[Item2]</li>\n</ul>\n"
            "<p><b>Importe Total:</b> $ [Total] · <b>Condiciones:</b> [Condiciones]</p>\n"
            "<p><i>Validez de esta oferta: [Validez]</i></p>\n<br/>\n"
            "<right>[Ciudad], [Fecha]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Vendedor]</b></center>",
            ["Empresa", "Cliente", "Contacto", "Item1", "Item2", "Total", "Condiciones", "Validez", "Ciudad", "Fecha", "Vendedor"],
            ["Comercial Horizonte S.L.", "Mercado Buena Vista", "(91) 334-5566", "10x Rollos Etiqueta Térmica 100x50 mm — $ 450,00", "2x Ribbons Cera 110x74 m — $ 70,00", "520,00", "Transferencia o 15 días", "10 días naturales", "Madrid", "02/12/2026", "Ana Paula · Ventas"],
        ),
        (
            "Justificante de Asistencia",
            "<center><h1>JUSTIFICANTE DE ASISTENCIA</h1><h3>[Clinica]</h3></center>\n<hr/>\n"
            "<p>Certificamos que <b>[Nombre]</b>, con documento <b>[Documento]</b>, acudió a este centro el día <b>[Fecha]</b>, de <b>[HoraEntrada]</b> a <b>[HoraSalida]</b>, en calidad de <b>[Condicion]</b>.</p>\n<br/>\n"
            "<right>[Ciudad], [Fecha]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Responsable]</b></center>",
            ["Clinica", "Nombre", "Documento", "Fecha", "HoraEntrada", "HoraSalida", "Condicion", "Ciudad", "Responsable"],
            ["Clínica Salud Integral", "Fernanda Costa", "DNI 23456789B", "02/12/2026", "14:00", "15:20", "Paciente en consulta", "Madrid", "Recepción / Dr. Carlos Méndez"],
        ),
        (
            "Comprobante de Entrega",
            "<center><h1>COMPROBANTE DE ENTREGA</h1></center>\n<hr/>\n"
            "<p><b>Pedido / Factura:</b> [Pedido] · <b>Bultos:</b> [Bultos]</p>\n"
            "<p><b>Remitente:</b> [Remitente]</p>\n"
            "<p><b>Destinatario:</b> [Destinatario]</p>\n"
            "<p><b>Dirección:</b> [Direccion]</p>\n"
            "<p><b>Observaciones:</b> [Observaciones]</p>\n<hr/>\n"
            "<p>Recibido el <b>[FechaHora]</b> por: <b>[Receptor]</b> (Doc: [DocReceptor])</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>Firma del Receptor</center>",
            ["Pedido", "Bultos", "Remitente", "Destinatario", "Direccion", "Observaciones", "FechaHora", "Receptor", "DocReceptor"],
            ["PED-9081", "3 cajas", "Distribuidora Central S.L.", "Tienda Centro Sur", "Av. Gran Vía 100, Madrid", "Entregar en muelle B", "02/12/2026 14:58", "Marcos Antonio", "DNI 45678901C"],
        ),
        (
            "Recibo de Alquiler",
            "<center><h1>RECIBO DE ALQUILER</h1></center>\n<hr/>\n"
            "<p>Recibí de <b>[Inquilino]</b> (Doc: [DocInquilino]) la cantidad total de <b>$ [Total]</b>, correspondiente al alquiler del inmueble en <b>[Inmueble]</b>, período <b>[Periodo]</b>.</p>\n<ul>\n"
            "<li>Alquiler: $ [ValorAlquiler]</li>\n"
            "<li>Comunidad / Gastos: $ [Gastos]</li>\n</ul>\n"
            "<right>[Ciudad], [Fecha]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Arrendador]</b><br/>Doc: [DocArrendador]</center>",
            ["Inquilino", "DocInquilino", "Total", "Inmueble", "Periodo", "ValorAlquiler", "Gastos", "Ciudad", "Fecha", "Arrendador", "DocArrendador"],
            ["Rafael Pereira", "34567890D", "2.150,00", "Calle de las Flores 120, Piso 3", "12/2026", "1.800,00", "350,00", "Madrid", "02/12/2026", "José Roberto Almeida", "11122233E"],
        ),
    ],
    "ru": [
        (
            "Стандартная квитанция",
            "<center><h1>ПЛАТЕЖНАЯ КВИТАНЦИЯ</h1></center>\n<hr/>\n"
            "<p>Получено от <b>[Клиент]</b>, документ <b>[Документ]</b>, сумма <b>[Сумма]</b>.</p>\n"
            "<p>Назначение платежа: <i>[Назначение]</i>.</p>\n<br/>\n"
            "<right>[Город], [Дата]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Получатель]</b></center>",
            ["Клиент", "Документ", "Сумма", "Назначение", "Город", "Дата", "Получатель"],
            ["Иван Петров", "4500 123456", "2500,00", "Услуги технического обслуживания", "Москва", "02.12.2026", "ООО Пример"],
        ),
        (
            "Медицинская справка",
            "<center><h1>МЕДИЦИНСКАЯ СПРАВКА</h1><h3>[Клиника]</h3></center>\n<hr/>\n"
            "<p>Подтверждается, что пациент <b>[Пациент]</b>, документ <b>[Документ]</b>, находился на приеме <b>[Дата]</b> с <b>[ВремяС]</b> до <b>[ВремяПо]</b>.</p>\n"
            "<p>Требуется освобождение на <b>[Дней]</b> дн.</p>\n"
            "<p>МКБ-10 (опц.): <b>[МКБ]</b></p>\n<br/>\n"
            "<right>[Город], [Дата]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Врач]</b><br/>Лиц.: [Лицензия]</center>",
            ["Клиника", "Пациент", "Документ", "Дата", "ВремяС", "ВремяПо", "Дней", "МКБ", "Город", "Врач", "Лицензия"],
            ["Клиника Здоровье", "Мария Смирнова", "4510 654321", "02.12.2026", "09:00", "10:30", "2", "J00", "Москва", "Д-р Сергей Соколов", "МД-123456"],
        ),
        (
            "Медицинский рецепт",
            "<center><h1>МЕДИЦИНСКИЙ РЕЦЕПТ</h1><h3>[Клиника]</h3></center>\n<hr/>\n"
            "<p><b>Пациент:</b> [Пациент]</p>\n<br/>\n"
            "<p><b>Для приема внутрь:</b></p>\n<ul>\n"
            "<li><b>[Препарат1]</b><br/><i>[Дозировка1]</i></li>\n"
            "<li><b>[Препарат2]</b><br/><i>[Дозировка2]</i></li>\n</ul>\n"
            "<p><b>Примечания:</b> [Примечания]</p>\n<br/>\n"
            "<right>[Город], [Дата]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Врач]</b><br/>Лиц.: [Лицензия]</center>",
            ["Клиника", "Пациент", "Препарат1", "Дозировка1", "Препарат2", "Дозировка2", "Примечания", "Город", "Дата", "Врач", "Лицензия"],
            ["Клиника Здоровье", "Мария Смирнова", "Амоксициллин 500 мг (1 уп.)", "По 1 капсуле каждые 8 часов 7 дней.", "Ибупрофен 400 мг (1 уп.)", "По 1 таблетке каждые 6 часов при боли.", "Обильное питье, повторный осмотр через 7 дней.", "Москва", "02.12.2026", "Д-р Сергей Соколов", "МД-123456"],
        ),
        (
            "Заказ-наряд",
            "<center><h1>ЗАКАЗ-НАРЯД № [Номер]</h1><h3>[Компания]</h3></center>\n<hr/>\n"
            "<p><b>Клиент:</b> [Клиент] · <b>Телефон:</b> [Телефон]</p>\n"
            "<p><b>Оборудование:</b> [Оборудование]</p>\n"
            "<p><b>Неисправность:</b> [Неисправность]</p>\n"
            "<p><b>Выполненные работы:</b> [Работы]</p>\n"
            "<p><b>Итого:</b> [Сумма] · <b>Гарантия:</b> [Гарантия]</p>\n<br/>\n"
            "<right>[Город], [Дата]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Мастер]</b></center>",
            ["Компания", "Номер", "Клиент", "Телефон", "Оборудование", "Неисправность", "Работы", "Сумма", "Гарантия", "Город", "Дата", "Мастер"],
            ["ТехноФикс Сервис", "2026-0042", "Алексей Волков", "+7 (495) 555-4321", "Ноутбук Dell Inspiron 15", "Не включается от сети.", "Замена разъема питания и чистка.", "3200,00", "90 дней", "Москва", "02.12.2026", "ООО Марсело Техника"],
        ),
        (
            "Коммерческое предложение",
            "<center><h1>КОММЕРЧЕСКОЕ ПРЕДЛОЖЕНИЕ</h1><h3>[Компания]</h3></center>\n<hr/>\n"
            "<p><b>Клиент:</b> [Клиент] · <b>Контакт:</b> [Контакт]</p>\n"
            "<p><b>Позиции / Услуги:</b></p>\n<ul>\n<li>[Позиция1]</li>\n<li>[Позиция2]</li>\n</ul>\n"
            "<p><b>Итого:</b> [Итого] · <b>Условия:</b> [Условия]</p>\n"
            "<p><i>Срок действия: [Срок]</i></p>\n<br/>\n"
            "<right>[Город], [Дата]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Менеджер]</b></center>",
            ["Компания", "Клиент", "Контакт", "Позиция1", "Позиция2", "Итого", "Условия", "Срок", "Город", "Дата", "Менеджер"],
            ["ООО Горизонт", "Маркет Восток", "+7 (495) 334-5566", "10x Термоэтикетки 100x50 мм — 4500,00", "2x Риббон воск 110x74 м — 700,00", "5200,00", "Безналичный расчет 15 дней", "10 календарных дней", "Москва", "02.12.2026", "Анна · Отдел продаж"],
        ),
        (
            "Справка о посещении",
            "<center><h1>СПРАВКА О ПОСЕЩЕНИИ</h1><h3>[Клиника]</h3></center>\n<hr/>\n"
            "<p>Подтверждаем, что <b>[ФИО]</b>, документ <b>[Документ]</b>, посетил(а) учреждение <b>[Дата]</b> с <b>[ВремяПрихода]</b> по <b>[ВремяУхода]</b> (<b>[Статус]</b>).</p>\n<br/>\n"
            "<right>[Город], [Дата]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Ответственный]</b></center>",
            ["Клиника", "ФИО", "Документ", "Дата", "ВремяПрихода", "ВремяУхода", "Статус", "Город", "Ответственный"],
            ["Клиника Здоровье", "Елена Козлова", "4509 234567", "02.12.2026", "14:00", "15:20", "Пациент на приеме", "Москва", "Регистратура / Д-р Соколов"],
        ),
        (
            "Акт доставки",
            "<center><h1>АКТ ДОСТАВКИ</h1></center>\n<hr/>\n"
            "<p><b>Заказ / Накладная:</b> [Заказ] · <b>Мест:</b> [Места]</p>\n"
            "<p><b>Отправитель:</b> [Отправитель]</p>\n"
            "<p><b>Получатель:</b> [Получатель]</p>\n"
            "<p><b>Адрес:</b> [Адрес]</p>\n"
            "<p><b>Примечания:</b> [Примечания]</p>\n<hr/>\n"
            "<p>Получено <b>[ДатаВремя]</b>: <b>[Принял]</b> (Док: [ДокПринял])</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>Подпись получателя</center>",
            ["Заказ", "Места", "Отправитель", "Получатель", "Адрес", "Примечания", "ДатаВремя", "Принял", "ДокПринял"],
            ["ORD-9081", "3 коробки", "ООО Центральный Склад", "Магазин Южный", "Тверская ул., д. 10, Москва", "Доставить на рампу Б", "02.12.2026 14:58", "Марк Антонов", "4512 456789"],
        ),
        (
            "Квитанция об аренде",
            "<center><h1>КВИТАНЦИЯ ОБ АРЕНДЕ</h1></center>\n<hr/>\n"
            "<p>Получено от <b>[Арендатор]</b> (Док: [ДокАрендатор]) <b>[Итого]</b> за аренду объекта по адресу <b>[Объект]</b> за период <b>[Период]</b>.</p>\n<ul>\n"
            "<li>Аренда: [Аренда]</li>\n"
            "<li>Коммунальные услуги: [Услуги]</li>\n</ul>\n"
            "<right>[Город], [Дата]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Арендодатель]</b><br/>Док: [ДокАрендодатель]</center>",
            ["Арендатор", "ДокАрендатор", "Итого", "Объект", "Период", "Аренда", "Услуги", "Город", "Дата", "Арендодатель", "ДокАрендодатель"],
            ["Павел Орлов", "4511 345678", "21500,00", "ул. Цветочная, д. 120, кв. 34", "12/2026", "18000,00", "3500,00", "Москва", "02.12.2026", "Иван Алмейда", "4501 112233"],
        ),
    ],
    "ar": [
        (
            "إيصال دفع قياسي",
            "<center><h1>إيصال دفع</h1></center>\n<hr/>\n"
            "<p>استلمنا من <b>[العميل]</b>، رقم الهوية <b>[الهوية]</b>، مبلغ <b>[المبلغ]</b>.</p>\n"
            "<p>وذلك عن: <i>[البيان]</i>.</p>\n<br/>\n"
            "<right>[المدينة]، [التاريخ]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[المستلم]</b></center>",
            ["العميل", "الهوية", "المبلغ", "البيان", "المدينة", "التاريخ", "المستلم"],
            ["أحمد محمد", "1234567890", "250.00", "خدمات صيانة تقنية", "الرياض", "02/12/2026", "شركة المثال المحدودة"],
        ),
        (
            "شهادة طبية",
            "<center><h1>شهادة طبية</h1><h3>[العيادة]</h3></center>\n<hr/>\n"
            "<p>نشهد بأن المريض <b>[المريض]</b>، رقم الهوية <b>[الهوية]</b>، كان تحت الرعاية الطبية بتاريخ <b>[التاريخ]</b> من <b>[من]</b> إلى <b>[إلى]</b>.</p>\n"
            "<p>يحتاج إلى إجازة مرضية لمدة <b>[الأيام]</b> يوم.</p>\n"
            "<p>التشخيص (اختياري): <b>[التشخيص]</b></p>\n<br/>\n"
            "<right>[المدينة]، [التاريخ]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[الطبيب]</b><br/>ترخيص: [الترخيص]</center>",
            ["العيادة", "المريض", "الهوية", "التاريخ", "من", "إلى", "الأيام", "التشخيص", "المدينة", "الطبيب", "الترخيص"],
            ["عيادة الصحة الشاملة", "سارة علي", "9876543210", "02/12/2026", "09:00", "10:30", "2", "J00", "الرياض", "د. خالد منصور", "MD-123456"],
        ),
        (
            "وصفة طبية",
            "<center><h1>وصفة طبية</h1><h3>[العيادة]</h3></center>\n<hr/>\n"
            "<p><b>المريض:</b> [المريض]</p>\n<br/>\n"
            "<p><b>الاستخدام الفموي:</b></p>\n<ul>\n"
            "<li><b>[الدواء1]</b><br/><i>[الجرعة1]</i></li>\n"
            "<li><b>[الدواء2]</b><br/><i>[الجرعة2]</i></li>\n</ul>\n"
            "<p><b>ملاحظات:</b> [ملاحظات]</p>\n<br/>\n"
            "<right>[المدينة]، [التاريخ]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[الطبيب]</b><br/>ترخيص: [الترخيص]</center>",
            ["العيادة", "المريض", "الدواء1", "الجرعة1", "الدواء2", "الجرعة2", "ملاحظات", "المدينة", "التاريخ", "الطبيب", "الترخيص"],
            ["عيادة الصحة الشاملة", "سارة علي", "أموكسيسيلين 500 ملغ", "كبسولة كل 8 ساعات لمدة 7 أيام", "إيبوبروفين 400 ملغ", "قرص كل 6 ساعات عند الألم", "شرب السوائل والمراجعة بعد 7 أيام", "الرياض", "02/12/2026", "د. خالد منصور", "MD-123456"],
        ),
        (
            "أمر خدمة",
            "<center><h1>أمر خدمة رقم [الرقم]</h1><h3>[الشركة]</h3></center>\n<hr/>\n"
            "<p><b>العميل:</b> [العميل] · <b>الهاتف:</b> [الهاتف]</p>\n"
            "<p><b>الجهاز:</b> [الجهاز]</p>\n"
            "<p><b>العطل المبلغ عنه:</b> [العطل]</p>\n"
            "<p><b>الخدمة المنفذة:</b> [الخدمة]</p>\n"
            "<p><b>الإجمالي:</b> [المبلغ] · <b>الضمان:</b> [الضمان]</p>\n<br/>\n"
            "<right>[المدينة]، [التاريخ]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[المسؤول]</b></center>",
            ["الشركة", "الرقم", "العميل", "الهاتف", "الجهاز", "العطل", "الخدمة", "المبلغ", "الضمان", "المدينة", "التاريخ", "المسؤول"],
            ["تكنو فيكس للدعم الفني", "2026-0042", "عمر حسن", "0505554321", "حاسوب ديل 15", "لا يعمل عند توصيل الشاحن", "تبديل منفذ الطاقة وتنظيف داخلي", "320.00", "90 يوما", "الرياض", "02/12/2026", "شركة مارسيلو التقنية"],
        ),
        (
            "عرض سعر تجاري",
            "<center><h1>عرض سعر تجاري</h1><h3>[الشركة]</h3></center>\n<hr/>\n"
            "<p><b>العميل:</b> [العميل] · <b>التواصل:</b> [التواصل]</p>\n"
            "<p><b>البنود / الخدمات:</b></p>\n<ul>\n<li>[بند1]</li>\n<li>[بند2]</li>\n</ul>\n"
            "<p><b>الإجمالي:</b> [الإجمالي] · <b>الشروط:</b> [الشروط]</p>\n"
            "<p><i>صلاحية العرض: [الصلاحية]</i></p>\n<br/>\n"
            "<right>[المدينة]، [التاريخ]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[البائع]</b></center>",
            ["الشركة", "العميل", "التواصل", "بند1", "بند2", "الإجمالي", "الشروط", "الصلاحية", "المدينة", "التاريخ", "البائع"],
            ["شركة الأفق التجارية", "سوق الواحة", "0113345566", "10 لفات ملصقات حرارية 100x50 مم — 450.00", "2 شريط حبر شمعي 110x74 م — 70.00", "520.00", "تحويل بنكي 15 يوما", "10 أيام", "الرياض", "02/12/2026", "سلمى · المبيعات"],
        ),
        (
            "إثبات حضور",
            "<center><h1>شهادة حضور</h1><h3>[العيادة]</h3></center>\n<hr/>\n"
            "<p>نشهد أن <b>[الاسم]</b>، هوية <b>[الهوية]</b>، حضر إلى هذه الوحدة بتاريخ <b>[التاريخ]</b> من الساعة <b>[الدخول]</b> إلى <b>[الخروج]</b> بصفته <b>[الصفة]</b>.</p>\n<br/>\n"
            "<right>[المدينة]، [التاريخ]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[المسؤول]</b></center>",
            ["العيادة", "الاسم", "الهوية", "التاريخ", "الدخول", "الخروج", "الصفة", "المدينة", "المسؤول"],
            ["عيادة الصحة الشاملة", "نورة فهد", "2345678901", "02/12/2026", "14:00", "15:20", "مريض في الاستشارة", "الرياض", "الاستقبال / د. خالد"],
        ),
        (
            "إيصال تسليم",
            "<center><h1>إيصال تسليم بضائع</h1></center>\n<hr/>\n"
            "<p><b>رقم الطلب:</b> [الطلب] · <b>الطرود:</b> [الطرود]</p>\n"
            "<p><b>المرسل:</b> [المرسل]</p>\n"
            "<p><b>المستلم:</b> [المستلم]</p>\n"
            "<p><b>العنوان:</b> [العنوان]</p>\n"
            "<p><b>ملاحظات:</b> [ملاحظات]</p>\n<hr/>\n"
            "<p>تم الاستلام في <b>[الوقت]</b> بواسطة: <b>[الموقع]</b> (هوية: [هويةالمستلم])</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>توقيع المستلم</center>",
            ["الطلب", "الطرود", "المرسل", "المستلم", "العنوان", "ملاحظات", "الوقت", "الموقع", "هويةالمستلم"],
            ["ORD-9081", "3 صناديق", "الموزع المركزي", "متجر الجنوب", "طريق الملك فهد، الرياض", "التسليم في الرصيف ب", "02/12/2026 14:58", "طارق صالح", "4567890123"],
        ),
        (
            "إيصال إيجار",
            "<center><h1>إيصال إيجار</h1></center>\n<hr/>\n"
            "<p>استلمت من <b>[المستأجر]</b> (هوية: [هويةالمستأجر]) مبلغ <b>[الإجمالي]</b> عن إيجار العقار في <b>[العقار]</b> عن فترة <b>[الفترة]</b>.</p>\n<ul>\n"
            "<li>الإيجار: [قيمةالإيجار]</li>\n"
            "<li>الخدمات: [الرسوم]</li>\n</ul>\n"
            "<right>[المدينة]، [التاريخ]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[المؤجر]</b><br/>هوية: [هويةالمؤجر]</center>",
            ["المستأجر", "هويةالمستأجر", "الإجمالي", "العقار", "الفترة", "قيمةالإيجار", "الرسوم", "المدينة", "التاريخ", "المؤجر", "هويةالمؤجر"],
            ["رامي سعيد", "3456789012", "2150.00", "شارع الزهور 120 - شقة 34", "12/2026", "1800.00", "350.00", "الرياض", "02/12/2026", "يوسف عبد الله", "1112223334"],
        ),
    ],
    "fr": [
        (
            "Reçu Standard",
            "<center><h1>REÇU DE PAIEMENT</h1></center>\n<hr/>\n"
            "<p>Reçu de <b>[Client]</b>, pièce n° <b>[Document]</b>, la somme de <b>[Montant] €</b>.</p>\n"
            "<p>Objet : <i>[Objet]</i>.</p>\n<br/>\n"
            "<right>[Ville], [Date]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Emetteur]</b></center>",
            ["Client", "Document", "Montant", "Objet", "Ville", "Date", "Emetteur"],
            ["Jean Dupont", "FR-123456789", "250,00", "Prestation de services de maintenance", "Paris", "02/12/2026", "Société Exemple SAS"],
        ),
        (
            "Certificat Médical",
            "<center><h1>CERTIFICAT MÉDICAL</h1><h3>[Clinique]</h3></center>\n<hr/>\n"
            "<p>Je soussigné certifie que <b>[Patient]</b>, pièce <b>[Document]</b>, a été reçu(e) en consultation le <b>[Date]</b> de <b>[HeureDebut]</b> à <b>[HeureFin]</b>.</p>\n"
            "<p>Nécessite <b>[Jours]</b> jour(s) d'arrêt d'activité.</p>\n"
            "<p>CIM-10 (optionnel) : <b>[CIM]</b></p>\n<br/>\n"
            "<right>[Ville], [Date]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Medecin]</b><br/>RPPS : [RPPS]</center>",
            ["Clinique", "Patient", "Document", "Date", "HeureDebut", "HeureFin", "Jours", "CIM", "Ville", "Medecin", "RPPS"],
            ["Clinique Santé Intégrale", "Marie Martin", "CNI 987654321", "02/12/2026", "09:00", "10:30", "2", "J00", "Paris", "Dr Charles Bernard", "RPPS 123456"],
        ),
        (
            "Ordonnance Médicale",
            "<center><h1>ORDONNANCE MÉDICALE</h1><h3>[Clinique]</h3></center>\n<hr/>\n"
            "<p><b>Patient :</b> [Patient]</p>\n<br/>\n"
            "<p><b>Voie Orale :</b></p>\n<ul>\n"
            "<li><b>[Medicament1]</b><br/><i>[Posologie1]</i></li>\n"
            "<li><b>[Medicament2]</b><br/><i>[Posologie2]</i></li>\n</ul>\n"
            "<p><b>Remarques :</b> [Remarques]</p>\n<br/>\n"
            "<right>[Ville], [Date]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Medecin]</b><br/>RPPS : [RPPS]</center>",
            ["Clinique", "Patient", "Medicament1", "Posologie1", "Medicament2", "Posologie2", "Remarques", "Ville", "Date", "Medecin", "RPPS"],
            ["Clinique Santé Intégrale", "Marie Martin", "Amoxicilline 500 mg (1 boîte)", "1 gélule toutes les 8 heures pendant 7 jours.", "Ibuprofène 400 mg (1 boîte)", "1 comprimé toutes les 6 heures si douleur ou fièvre.", "Bien s'hydrater et consulter à nouveau après 7 jours si besoin.", "Paris", "02/12/2026", "Dr Charles Bernard", "RPPS 123456"],
        ),
        (
            "Ordre de Service (OS)",
            "<center><h1>ORDRE DE SERVICE N° [NumeroOS]</h1><h3>[Entreprise]</h3></center>\n<hr/>\n"
            "<p><b>Client :</b> [Client] · <b>Téléphone :</b> [Telephone]</p>\n"
            "<p><b>Équipement :</b> [Equipement]</p>\n"
            "<p><b>Panne signalée :</b> [Panne]</p>\n"
            "<p><b>Intervention :</b> [Intervention]</p>\n"
            "<p><b>Montant Total :</b> [Montant] € · <b>Garantie :</b> [Garantie]</p>\n<br/>\n"
            "<right>[Ville], [Date]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Responsable]</b></center>",
            ["Entreprise", "NumeroOS", "Client", "Telephone", "Equipement", "Panne", "Intervention", "Montant", "Garantie", "Ville", "Date", "Responsable"],
            ["TecnoFix Assistance", "2026-0042", "Luc Moreau", "01 42 55 43 21", "PC Portable Dell Inspiron 15", "Ne s'allume plus sur secteur.", "Remplacement du connecteur DC et nettoyage.", "320,00", "90 jours", "Paris", "02/12/2026", "Marcelo Technique SAS"],
        ),
        (
            "Devis Commercial",
            "<center><h1>DEVIS COMMERCIAL</h1><h3>[Entreprise]</h3></center>\n<hr/>\n"
            "<p><b>Client :</b> [Client] · <b>Contact :</b> [Contact]</p>\n"
            "<p><b>Articles / Services :</b></p>\n<ul>\n<li>[Article1]</li>\n<li>[Article2]</li>\n</ul>\n"
            "<p><b>Total :</b> [Total] € · <b>Conditions :</b> [Conditions]</p>\n"
            "<p><i>Validité de l'offre : [Validite]</i></p>\n<br/>\n"
            "<right>[Ville], [Date]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Vendeur]</b></center>",
            ["Entreprise", "Client", "Contact", "Article1", "Article2", "Total", "Conditions", "Validite", "Ville", "Date", "Vendeur"],
            ["Commercial Horizon SAS", "Marché Belle Vue", "01 33 44 55 66", "10x Rouleaux Étiquettes Thermiques 100x50 mm — 450,00 €", "2x Rubans Cire 110x74 m — 70,00 €", "520,00", "Virement sous 15 jours", "10 jours calendaires", "Paris", "02/12/2026", "Anne · Ventes"],
        ),
        (
            "Attestation de Présence",
            "<center><h1>ATTESTATION DE PRÉSENCE</h1><h3>[Clinique]</h3></center>\n<hr/>\n"
            "<p>Nous attestons que <b>[Nom]</b>, pièce <b>[Document]</b>, s'est présenté(e) le <b>[Date]</b> de <b>[HeureEntree]</b> à <b>[HeureSortie]</b> en qualité de <b>[Statut]</b>.</p>\n<br/>\n"
            "<right>[Ville], [Date]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Responsable]</b></center>",
            ["Clinique", "Nom", "Document", "Date", "HeureEntree", "HeureSortie", "Statut", "Ville", "Responsable"],
            ["Clinique Santé Intégrale", "Claire Laurent", "CNI 234567890", "02/12/2026", "14:00", "15:20", "Patient en consultation", "Paris", "Accueil / Dr Charles Bernard"],
        ),
        (
            "Bon de Livraison",
            "<center><h1>BON DE LIVRAISON</h1></center>\n<hr/>\n"
            "<p><b>Commande / Facture :</b> [Commande] · <b>Colis :</b> [Colis]</p>\n"
            "<p><b>Expéditeur :</b> [Expediteur]</p>\n"
            "<p><b>Destinataire :</b> [Destinataire]</p>\n"
            "<p><b>Adresse :</b> [Adresse]</p>\n"
            "<p><b>Remarques :</b> [Remarques]</p>\n<hr/>\n"
            "<p>Reçu le <b>[DateHeure]</b> par : <b>[Receptionnaire]</b> (Pièce : [DocReception])</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>Signature du Réceptionnaire</center>",
            ["Commande", "Colis", "Expediteur", "Destinataire", "Adresse", "Remarques", "DateHeure", "Receptionnaire", "DocReception"],
            ["CMD-9081", "3 cartons", "Distributeur Central SAS", "Boutique Centre Sud", "100 Av. des Champs-Élysées, Paris", "Livrer au quai B", "02/12/2026 14:58", "Marc Antoine", "CNI 456789012"],
        ),
        (
            "Quittance de Loyer",
            "<center><h1>QUITTANCE DE LOYER</h1></center>\n<hr/>\n"
            "<p>Reçu de <b>[Locataire]</b> (Pièce : [DocLocataire]) la somme totale de <b>[Total] €</b> pour le loyer du bien situé <b>[Bien]</b>, période <b>[Periode]</b>.</p>\n<ul>\n"
            "<li>Loyer : [Loyer] €</li>\n"
            "<li>Charges : [Charges] €</li>\n</ul>\n"
            "<right>[Ville], [Date]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Bailleur]</b><br/>Pièce : [DocBailleur]</center>",
            ["Locataire", "DocLocataire", "Total", "Bien", "Periode", "Loyer", "Charges", "Ville", "Date", "Bailleur", "DocBailleur"],
            ["Raphaël Petit", "CNI 345678901", "2 150,00", "120 Rue des Fleurs, Appt 34", "12/2026", "1 800,00", "350,00", "Paris", "02/12/2026", "Joseph Robert", "CNI 111222333"],
        ),
    ],
    "de": [
        (
            "Standardquittung",
            "<center><h1>ZAHLUNGSQUITTUNG</h1></center>\n<hr/>\n"
            "<p>Erhalten von <b>[Kunde]</b>, Ausweis/USt-IdNr. <b>[Dokument]</b>, den Betrag von <b>[Betrag] €</b>.</p>\n"
            "<p>Verwendungszweck: <i>[Zweck]</i>.</p>\n<br/>\n"
            "<right>[Stadt], [Datum]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Aussteller]</b></center>",
            ["Kunde", "Dokument", "Betrag", "Zweck", "Stadt", "Datum", "Aussteller"],
            ["Hans Müller", "DE-123456789", "250,00", "Wartungsdienstleistungen", "Berlin", "02.12.2026", "Beispiel GmbH"],
        ),
        (
            "Ärztliches Attest",
            "<center><h1>ÄRZTLICHES ATTEST</h1><h3>[Klinik]</h3></center>\n<hr/>\n"
            "<p>Hiermit wird bestätigt, dass <b>[Patient]</b>, Ausweis <b>[Dokument]</b>, am <b>[Datum]</b> von <b>[Startzeit]</b> bis <b>[Endzeit]</b> in ärztlicher Behandlung war.</p>\n"
            "<p>Arbeitsunfähig für <b>[Tage]</b> Tag(e).</p>\n"
            "<p>ICD-10 (optional): <b>[ICD]</b></p>\n<br/>\n"
            "<right>[Stadt], [Datum]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Arzt]</b><br/>Arztnr.: [Arztnr]</center>",
            ["Klinik", "Patient", "Dokument", "Datum", "Startzeit", "Endzeit", "Tage", "ICD", "Stadt", "Arzt", "Arztnr"],
            ["Gesundheitsklinik", "Maria Weber", "PA 987654321", "02.12.2026", "09:00", "10:30", "2", "J00", "Berlin", "Dr. Karl Schmidt", "LANR 123456"],
        ),
        (
            "Rezept",
            "<center><h1>ÄRZTLICHES REZEPT</h1><h3>[Klinik]</h3></center>\n<hr/>\n"
            "<p><b>Patient:</b> [Patient]</p>\n<br/>\n"
            "<p><b>Orale Einnahme:</b></p>\n<ul>\n"
            "<li><b>[Medikament1]</b><br/><i>[Dosierung1]</i></li>\n"
            "<li><b>[Medikament2]</b><br/><i>[Dosierung2]</i></li>\n</ul>\n"
            "<p><b>Hinweise:</b> [Hinweise]</p>\n<br/>\n"
            "<right>[Stadt], [Datum]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Arzt]</b><br/>Arztnr.: [Arztnr]</center>",
            ["Klinik", "Patient", "Medikament1", "Dosierung1", "Medikament2", "Dosierung2", "Hinweise", "Stadt", "Datum", "Arzt", "Arztnr"],
            ["Gesundheitsklinik", "Maria Weber", "Amoxicillin 500 mg (1 Packung)", "Alle 8 Stunden 1 Kapsel für 7 Tage.", "Ibuprofen 400 mg (1 Packung)", "Alle 6 Stunden 1 Tablette bei Schmerzen.", "Ausreichend trinken und nach 7 Tagen wiedervorstellen.", "Berlin", "02.12.2026", "Dr. Karl Schmidt", "LANR 123456"],
        ),
        (
            "Serviceauftrag (SA)",
            "<center><h1>SERVICEAUFTRAG NR. [Auftragsnr]</h1><h3>[Firma]</h3></center>\n<hr/>\n"
            "<p><b>Kunde:</b> [Kunde] · <b>Telefon:</b> [Telefon]</p>\n"
            "<p><b>Gerät / Artikel:</b> [Geraet]</p>\n"
            "<p><b>Gemeldeter Fehler:</b> [Fehler]</p>\n"
            "<p><b>Ausgeführte Leistung:</b> [Leistung]</p>\n"
            "<p><b>Gesamtbetrag:</b> [Betrag] € · <b>Garantie:</b> [Garantie]</p>\n<br/>\n"
            "<right>[Stadt], [Datum]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Verantwortlicher]</b></center>",
            ["Firma", "Auftragsnr", "Kunde", "Telefon", "Geraet", "Fehler", "Leistung", "Betrag", "Garantie", "Stadt", "Datum", "Verantwortlicher"],
            ["TecnoFix Kundendienst", "2026-0042", "Lukas Becker", "030 5554321", "Dell Inspiron 15 Notebook", "Startet nicht am Netzteil.", "DC-Buchse getauscht und innen gereinigt.", "320,00", "90 Tage", "Berlin", "02.12.2026", "Marcelo Technik GmbH"],
        ),
        (
            "Angebot",
            "<center><h1>ANGEBOT</h1><h3>[Firma]</h3></center>\n<hr/>\n"
            "<p><b>Kunde:</b> [Kunde] · <b>Kontakt:</b> [Kontakt]</p>\n"
            "<p><b>Positionen / Leistungen:</b></p>\n<ul>\n<li>[Pos1]</li>\n<li>[Pos2]</li>\n</ul>\n"
            "<p><b>Gesamtbetrag:</b> [Gesamt] € · <b>Bedingungen:</b> [Bedingungen]</p>\n"
            "<p><i>Gültigkeit: [Gueltigkeit]</i></p>\n<br/>\n"
            "<right>[Stadt], [Datum]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Verkaeufer]</b></center>",
            ["Firma", "Kunde", "Kontakt", "Pos1", "Pos2", "Gesamt", "Bedingungen", "Gueltigkeit", "Stadt", "Datum", "Verkaeufer"],
            ["Horizont Handel GmbH", "Markt Schönblick", "030 33445566", "10x Thermoetiketten-Rollen 100x50 mm — 450,00 €", "2x Wachs-Farbbänder 110x74 m — 70,00 €", "520,00", "Überweisung 15 Tage netto", "10 Kalendertage", "Berlin", "02.12.2026", "Anna · Vertrieb"],
        ),
        (
            "Anwesenheitsbescheinigung",
            "<center><h1>ANWESENHEITSBESCHEINIGUNG</h1><h3>[Klinik]</h3></center>\n<hr/>\n"
            "<p>Wir bestätigen, dass <b>[Name]</b>, Ausweis <b>[Dokument]</b>, am <b>[Datum]</b> von <b>[Kommen]</b> bis <b>[Gehen]</b> als <b>[Status]</b> anwesend war.</p>\n<br/>\n"
            "<right>[Stadt], [Datum]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[Verantwortlicher]</b></center>",
            ["Klinik", "Name", "Dokument", "Datum", "Kommen", "Gehen", "Status", "Stadt", "Verantwortlicher"],
            ["Gesundheitsklinik", "Laura Hoffmann", "PA 234567890", "02.12.2026", "14:00", "15:20", "Patient zur Sprechstunde", "Berlin", "Empfang / Dr. Schmidt"],
        ),
        (
            "Lieferschein",
            "<center><h1>LIEFERSCHEIN</h1></center>\n<hr/>\n"
            "<p><b>Bestellung / Rechnung:</b> [Bestellung] · <b>Pakete:</b> [Pakete]</p>\n"
            "<p><b>Absender:</b> [Absender]</p>\n"
            "<p><b>Empfänger:</b> [Empfaenger]</p>\n"
            "<p><b>Adresse:</b> [Adresse]</p>\n"
            "<p><b>Hinweise:</b> [Hinweise]</p>\n<hr/>\n"
            "<p>Empfangen am <b>[DatumUhrzeit]</b> durch: <b>[Annehmender]</b> (Ausweis: [Ausweis])</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>Unterschrift des Empfängers</center>",
            ["Bestellung", "Pakete", "Absender", "Empfaenger", "Adresse", "Hinweise", "DatumUhrzeit", "Annehmender", "Ausweis"],
            ["ORD-9081", "3 Kartons", "Zentralvertrieb GmbH", "Filiale Mitte Süd", "Friedrichstraße 100, Berlin", "Anlieferung Rampe B", "02.12.2026 14:58", "Markus Anton", "PA 456789012"],
        ),
        (
            "Mietquittung",
            "<center><h1>MIETQUITTUNG</h1></center>\n<hr/>\n"
            "<p>Erhalten von <b>[Mieter]</b> (Ausweis: [MieterID]) den Gesamtbetrag von <b>[Gesamt] €</b> für die Miete des Objekts <b>[Objekt]</b>, Zeitraum <b>[Zeitraum]</b>.</p>\n<ul>\n"
            "<li>Kaltmiete: [Miete] €</li>\n"
            "<li>Nebenkosten: [Nebenkosten] €</li>\n</ul>\n"
            "<right>[Stadt], [Datum]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[Vermieter]</b><br/>Ausweis: [VermieterID]</center>",
            ["Mieter", "MieterID", "Gesamt", "Objekt", "Zeitraum", "Miete", "Nebenkosten", "Stadt", "Datum", "Vermieter", "VermieterID"],
            ["Stefan Richter", "PA 345678901", "2.150,00", "Blumenstraße 120, Whg. 34", "12/2026", "1.800,00", "350,00", "Berlin", "02.12.2026", "Josef Robert", "PA 111222333"],
        ),
    ],
    "hi": [
        (
            "मानक रसीद",
            "<center><h1>भुगतान रसीद</h1></center>\n<hr/>\n"
            "<p><b>[ग्राहक]</b>, पहचान पत्र <b>[दस्तावेज़]</b> से <b>₹ [राशि]</b> की राशि प्राप्त हुई।</p>\n"
            "<p>विवरण: <i>[विवरण]</i>।</p>\n<br/>\n"
            "<right>[शहर], [दिनांक]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[जारीकर्ता]</b></center>",
            ["ग्राहक", "दस्तावेज़", "राशि", "विवरण", "शहर", "दिनांक", "जारीकर्ता"],
            ["राजेश शर्मा", "ABCDE1234F", "2,500.00", "रखरखाव सेवाएं", "नई दिल्ली", "02/12/2026", "उदाहरण कंपनी प्रा. लि."],
        ),
        (
            "चिकित्सा प्रमाण पत्र",
            "<center><h1>चिकित्सा प्रमाण पत्र</h1><h3>[क्लिनिक]</h3></center>\n<hr/>\n"
            "<p>प्रमाणित किया जाता है कि रोगी <b>[रोगी]</b>, दस्तावेज़ <b>[दस्तावेज़]</b>, दिनांक <b>[दिनांक]</b> को <b>[प्रारंभ]</b> से <b>[समाप्ति]</b> तक चिकित्सा देखरेख में थे।</p>\n"
            "<p>उन्हें <b>[दिन]</b> दिन के विश्राम की आवश्यकता है।</p>\n"
            "<p>ICD-10 (वैकल्पिक): <b>[ICD]</b></p>\n<br/>\n"
            "<right>[शहर], [दिनांक]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[चिकित्सक]</b><br/>पंजीकरण: [पंजीकरण]</center>",
            ["क्लिनिक", "रोगी", "दस्तावेज़", "दिनांक", "प्रारंभ", "समाप्ति", "दिन", "ICD", "शहर", "चिकित्सक", "पंजीकरण"],
            ["स्वास्थ्य क्लिनिक", "प्रिया वर्मा", "ID 9876543210", "02/12/2026", "09:00", "10:30", "2", "J00", "नई दिल्ली", "डॉ. अनिल मेहता", "MCI-123456"],
        ),
        (
            "चिकित्सा नुस्खा",
            "<center><h1>चिकित्सा नुस्खा</h1><h3>[क्लिनिक]</h3></center>\n<hr/>\n"
            "<p><b>रोगी:</b> [रोगी]</p>\n<br/>\n"
            "<p><b>मौखिक उपयोग:</b></p>\n<ul>\n"
            "<li><b>[दवा1]</b><br/><i>[खुराक1]</i></li>\n"
            "<li><b>[दवा2]</b><br/><i>[खुराक2]</i></li>\n</ul>\n"
            "<p><b>टिप्पणी:</b> [टिप्पणी]</p>\n<br/>\n"
            "<right>[शहर], [दिनांक]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[चिकित्सक]</b><br/>पंजीकरण: [पंजीकरण]</center>",
            ["क्लिनिक", "रोगी", "दवा1", "खुराक1", "दवा2", "खुराक2", "टिप्पणी", "शहर", "दिनांक", "चिकित्सक", "पंजीकरण"],
            ["स्वास्थ्य क्लिनिक", "प्रिया वर्मा", "एमोक्सिसिलिन 500 mg", "7 दिनों तक हर 8 घंटे में 1 कैप्सूल", "पैरासिटामोल 500 mg", "दर्द या बुखार होने पर हर 6 घंटे में 1 गोली", "पर्याप्त पानी पिएं और 7 दिन बाद जांच कराएं।", "नई दिल्ली", "02/12/2026", "डॉ. अनिल मेहता", "MCI-123456"],
        ),
        (
            "सेवा आदेश (OS)",
            "<center><h1>सेवा आदेश क्र. [आदेशक्र]</h1><h3>[कंपनी]</h3></center>\n<hr/>\n"
            "<p><b>ग्राहक:</b> [ग्राहक] · <b>फ़ोन:</b> [फ़ोन]</p>\n"
            "<p><b>उपकरण:</b> [उपकरण]</p>\n"
            "<p><b>समस्या:</b> [समस्या]</p>\n"
            "<p><b>किया गया कार्य:</b> [कार्य]</p>\n"
            "<p><b>कुल राशि:</b> ₹ [राशि] · <b>वारंटी:</b> [वारंटी]</p>\n<br/>\n"
            "<right>[शहर], [दिनांक]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[जिम्मेदार]</b></center>",
            ["कंपनी", "आदेशक्र", "ग्राहक", "फ़ोन", "उपकरण", "समस्या", "कार्य", "राशि", "वारंटी", "शहर", "दिनांक", "जिम्मेदार"],
            ["टेक्नोफिक्स सहायता", "2026-0042", "अमित गुप्ता", "011-5554321", "डेल लैपटॉप 15", "चार्जर लगाने पर चालू नहीं होता", "डीसी जैक बदला और सफाई की", "3,200.00", "90 दिन", "नई दिल्ली", "02/12/2026", "मार्सेलो टेक प्रा. लि."],
        ),
        (
            "व्यावसायिक कोटेशन",
            "<center><h1>व्यावसायिक कोटेशन</h1><h3>[कंपनी]</h3></center>\n<hr/>\n"
            "<p><b>ग्राहक:</b> [ग्राहक] · <b>संपर्क:</b> [संपर्क]</p>\n"
            "<p><b>सामग्री / सेवाएं:</b></p>\n<ul>\n<li>[मद1]</li>\n<li>[मद2]</li>\n</ul>\n"
            "<p><b>कुल राशि:</b> ₹ [कुल] · <b>शर्तें:</b> [शर्तें]</p>\n"
            "<p><i>वैधता: [वैधता]</i></p>\n<br/>\n"
            "<right>[शहर], [दिनांक]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[विक्रेता]</b></center>",
            ["कंपनी", "ग्राहक", "संपर्क", "मद1", "मद2", "कुल", "शर्तें", "वैधता", "शहर", "दिनांक", "विक्रेता"],
            ["होराइजन कॉमर्स लि.", "गुड व्यू मार्केट", "011-33445566", "10x थर्मल लेबल रोल 100x50 mm — ₹ 4,500", "2x वैक्स रिबन 110x74 m — ₹ 700", "5,200.00", "15 दिन बैंक ट्रांसफर", "10 दिन", "नई दिल्ली", "02/12/2026", "अनीता · बिक्री"],
        ),
        (
            "उपस्थिति प्रमाण पत्र",
            "<center><h1>उपस्थिति प्रमाण पत्र</h1><h3>[क्लिनिक]</h3></center>\n<hr/>\n"
            "<p>प्रमाणित किया जाता है कि <b>[नाम]</b>, दस्तावेज़ <b>[दस्तावेज़]</b>, दिनांक <b>[दिनांक]</b> को <b>[प्रवेश]</b> से <b>[प्रस्थान]</b> तक <b>[स्थिति]</b> के रूप में उपस्थित थे।</p>\n<br/>\n"
            "<right>[शहर], [दिनांक]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[जिम्मेदार]</b></center>",
            ["क्लिनिक", "नाम", "दस्तावेज़", "दिनांक", "प्रवेश", "प्रस्थान", "स्थिति", "शहर", "जिम्मेदार"],
            ["स्वास्थ्य क्लिनिक", "कविता सिंह", "ID 234567890", "02/12/2026", "14:00", "15:20", "परामर्श हेतु रोगी", "नई दिल्ली", "रिसेप्शन / डॉ. मेहता"],
        ),
        (
            "डिलीवरी रसीद",
            "<center><h1>डिलीवरी रसीद</h1></center>\n<hr/>\n"
            "<p><b>ऑर्डर / चालान:</b> [ऑर्डर] · <b>पैकेज:</b> [पैकेज]</p>\n"
            "<p><b>प्रेषक:</b> [प्रेषक]</p>\n"
            "<p><b>प्राप्तकर्ता:</b> [प्राप्तकर्ता]</p>\n"
            "<p><b>पता:</b> [पता]</p>\n"
            "<p><b>टिप्पणी:</b> [टिप्पणी]</p>\n<hr/>\n"
            "<p>दिनांक <b>[समय]</b> को <b>[रिसीवर]</b> (पहचान: [रिसीवरID]) द्वारा प्राप्त।</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>प्राप्तकर्ता के हस्ताक्षर</center>",
            ["ऑर्डर", "पैकेज", "प्रेषक", "प्राप्तकर्ता", "पता", "टिप्पणी", "समय", "रिसीवर", "रिसीवरID"],
            ["ORD-9081", "3 बक्से", "सेंट्रल डिस्ट्रीब्यूटर्स", "साउथ सेंटर स्टोर", "कनॉट प्लेस, नई दिल्ली", "डॉक बी पर दें", "02/12/2026 14:58", "मनोज कुमार", "ID 456789012"],
        ),
        (
            "किराया रसीद",
            "<center><h1>किराया रसीद</h1></center>\n<hr/>\n"
            "<p><b>[किरायेदार]</b> (ID: [किरायेदारID]) से संपत्ति <b>[संपत्ति]</b> के माह <b>[अवधि]</b> के किराए हेतु कुल <b>₹ [कुल]</b> प्राप्त हुए।</p>\n<ul>\n"
            "<li>किराया: ₹ [किराया]</li>\n"
            "<li>रखरखाव शुल्क: ₹ [शुल्क]</li>\n</ul>\n"
            "<right>[शहर], [दिनांक]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[मकानमालिक]</b><br/>ID: [मकानमालिकID]</center>",
            ["किरायेदार", "किरायेदारID", "कुल", "संपत्ति", "अवधि", "किराया", "शुल्क", "शहर", "दिनांक", "मकानमालिक", "मकानमालिकID"],
            ["रोहित पटेल", "ID 345678901", "21,500.00", "120 फ्लावर स्ट्रीट, फ्लैट 34", "12/2026", "18,000.00", "3,500.00", "नई दिल्ली", "02/12/2026", "रमेश जोशी", "ID 111222333"],
        ),
    ],
    "zh": [
        (
            "标准收据",
            "<center><h1>付款收据</h1></center>\n<hr/>\n"
            "<p>今收到 <b>[客户]</b>（证件号：<b>[证件]</b>）交来款项 <b>¥ [金额]</b>。</p>\n"
            "<p>款项事由：<i>[事由]</i>。</p>\n<br/>\n"
            "<right>[城市]，[日期]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[收款方]</b></center>",
            ["客户", "证件", "金额", "事由", "城市", "日期", "收款方"],
            ["张伟", "110101199001011234", "250.00", "设备维护服务费", "北京", "2026-12-02", "示例科技有限公司"],
        ),
        (
            "医疗证明",
            "<center><h1>医疗诊断证明</h1><h3>[诊所]</h3></center>\n<hr/>\n"
            "<p>兹证明患者 <b>[患者]</b>（证件号：<b>[证件]</b>）于 <b>[日期]</b> <b>[开始时间]</b> 至 <b>[结束时间]</b> 在本院就诊。</p>\n"
            "<p>建议休息 <b>[天数]</b> 天。</p>\n"
            "<p>ICD-10（可选）：<b>[ICD]</b></p>\n<br/>\n"
            "<right>[城市]，[日期]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[医师]</b><br/>执业证号：[证号]</center>",
            ["诊所", "患者", "证件", "日期", "开始时间", "结束时间", "天数", "ICD", "城市", "医师", "证号"],
            ["综合健康诊所", "李敏", "110101199202025678", "2026-12-02", "09:00", "10:30", "2", "J00", "北京", "陈医生", "MD-123456"],
        ),
        (
            "医疗处方",
            "<center><h1>医疗处方笺</h1><h3>[诊所]</h3></center>\n<hr/>\n"
            "<p><b>患者：</b>[患者]</p>\n<br/>\n"
            "<p><b>口服药品：</b></p>\n<ul>\n"
            "<li><b>[药品1]</b><br/><i>[用法1]</i></li>\n"
            "<li><b>[药品2]</b><br/><i>[用法2]</i></li>\n</ul>\n"
            "<p><b>备注：</b>[备注]</p>\n<br/>\n"
            "<right>[城市]，[日期]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[医师]</b><br/>执业证号：[证号]</center>",
            ["诊所", "患者", "药品1", "用法1", "药品2", "用法2", "备注", "城市", "日期", "医师", "证号"],
            ["综合健康诊所", "李敏", "阿莫西林胶囊 500mg（1盒）", "每8小时口服1粒，连服7天。", "布洛芬片 400mg（1盒）", "疼痛或发热时每6小时口服1片。", "多饮水，如7天后症状未缓解请复诊。", "北京", "2026-12-02", "陈医生", "MD-123456"],
        ),
        (
            "服务工单",
            "<center><h1>服务工单号 [工单号]</h1><h3>[公司]</h3></center>\n<hr/>\n"
            "<p><b>客户：</b>[客户] · <b>电话：</b>[电话]</p>\n"
            "<p><b>设备名称：</b>[设备]</p>\n"
            "<p><b>故障描述：</b>[故障]</p>\n"
            "<p><b>维修内容：</b>[维修]</p>\n"
            "<p><b>合计金额：</b>¥ [金额] · <b>保修期：</b>[保修]</p>\n<br/>\n"
            "<right>[城市]，[日期]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[负责人]</b></center>",
            ["公司", "工单号", "客户", "电话", "设备", "故障", "维修", "金额", "保修", "城市", "日期", "负责人"],
            ["TecnoFix 技术支持", "2026-0042", "刘强", "010-5554321", "戴尔 Inspiron 15 笔记本", "连接电源无法开机。", "更换电源接口并内部清灰。", "320.00", "90天", "北京", "2026-12-02", "马塞洛技术有限公司"],
        ),
        (
            "商业报价单",
            "<center><h1>商业报价单</h1><h3>[公司]</h3></center>\n<hr/>\n"
            "<p><b>客户：</b>[客户] · <b>联系方式：</b>[联系]</p>\n"
            "<p><b>产品 / 服务明细：</b></p>\n<ul>\n<li>[项目1]</li>\n<li>[项目2]</li>\n</ul>\n"
            "<p><b>总金额：</b>¥ [总计] · <b>付款条件：</b>[条件]</p>\n"
            "<p><i>报价有效期：[有效期]</i></p>\n<br/>\n"
            "<right>[城市]，[日期]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[销售员]</b></center>",
            ["公司", "客户", "联系", "项目1", "项目2", "总计", "条件", "有效期", "城市", "日期", "销售员"],
            ["地平线商贸有限公司", "好景超市", "010-33445566", "10卷 热敏标签 100x50 mm — ¥ 450.00", "2卷 蜡基碳带 110x74 m — ¥ 70.00", "520.00", "转账或15天月结", "10个自然日", "北京", "2026-12-02", "王芳 · 销售部"],
        ),
        (
            "就诊/到访证明",
            "<center><h1>到访证明</h1><h3>[诊所]</h3></center>\n<hr/>\n"
            "<p>兹证明 <b>[姓名]</b>（证件：<b>[证件]</b>）于 <b>[日期]</b> <b>[进入]</b> 至 <b>[离开]</b> 到访本单位（身份：<b>[身份]</b>）。</p>\n<br/>\n"
            "<right>[城市]，[日期]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[负责人]</b></center>",
            ["诊所", "姓名", "证件", "日期", "进入", "离开", "身份", "城市", "负责人"],
            ["综合健康诊所", "赵静", "110101199503039011", "2026-12-02", "14:00", "15:20", "就诊患者", "北京", "前台 / 陈医生"],
        ),
        (
            "送货签收单",
            "<center><h1>送货签收单</h1></center>\n<hr/>\n"
            "<p><b>订单/单号：</b>[订单] · <b>件数：</b>[件数]</p>\n"
            "<p><b>发货方：</b>[发货方]</p>\n"
            "<p><b>收货方：</b>[收货方]</p>\n"
            "<p><b>收货地址：</b>[地址]</p>\n"
            "<p><b>备注：</b>[备注]</p>\n<hr/>\n"
            "<p>于 <b>[时间]</b> 由 <b>[签收人]</b>（证件：[签收证件]）签收</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>收货人签名</center>",
            ["订单", "件数", "发货方", "收货方", "地址", "备注", "时间", "签收人", "签收证件"],
            ["ORD-9081", "3箱", "中央配送有限公司", "南城中心店", "北京市朝阳区建国路100号", "请送至B号卸货口", "2026-12-02 14:58", "周杰", "ID 456789012"],
        ),
        (
            "房屋租赁收据",
            "<center><h1>房屋租赁收据</h1></center>\n<hr/>\n"
            "<p>收到承租方 <b>[租户]</b>（证件：[租户证件]）支付的 <b>[房产]</b>（租期：<b>[租期]</b>）总计 <b>¥ [总计]</b>。</p>\n<ul>\n"
            "<li>租金：¥ [租金]</li>\n"
            "<li>物业/杂费：¥ [杂费]</li>\n</ul>\n"
            "<right>[城市]，[日期]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[房东]</b><br/>证件：[房东证件]</center>",
            ["租户", "租户证件", "总计", "房产", "租期", "租金", "杂费", "城市", "日期", "房东", "房东证件"],
            ["孙磊", "ID 345678901", "2,150.00", "花园路120号34室", "2026-12", "1,800.00", "350.00", "北京", "2026-12-02", "杨先生", "ID 111222333"],
        ),
    ],
    "ja": [
        (
            "標準領収書",
            "<center><h1>領収書</h1></center>\n<hr/>\n"
            "<p><b>[顧客]</b> 様（登録番号：<b>[番号]</b>）より <b>¥ [金額]</b> を正に領収いたしました。</p>\n"
            "<p>但し書き：<i>[但し書き]</i></p>\n<br/>\n"
            "<right>[都市]、[日付]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[発行者]</b></center>",
            ["顧客", "番号", "金額", "但し書き", "都市", "日付", "発行者"],
            ["山田太郎", "T1234567890123", "25,000", "保守点検サービス料として", "東京", "2026/12/02", "株式会社サンプル"],
        ),
        (
            "診断書",
            "<center><h1>診断書</h1><h3>[医院]</h3></center>\n<hr/>\n"
            "<p>患者 <b>[患者]</b> 様（ID：<b>[番号]</b>）は <b>[日付]</b> <b>[開始]</b> から <b>[終了]</b> まで当院にて受診されました。</p>\n"
            "<p><b>[日数]</b> 日間の自宅療養が必要と認めます。</p>\n"
            "<p>ICD-10（任意）：<b>[ICD]</b></p>\n<br/>\n"
            "<right>[都市]、[日付]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[医師]</b><br/>医籍番号：[医籍番号]</center>",
            ["医院", "患者", "番号", "日付", "開始", "終了", "日数", "ICD", "都市", "医師", "医籍番号"],
            ["総合健康クリニック", "佐藤花子", "ID 987654321", "2026/12/02", "09:00", "10:30", "2", "J00", "東京", "田中一郎 医師", "MD-123456"],
        ),
        (
            "処方箋",
            "<center><h1>処方箋</h1><h3>[医院]</h3></center>\n<hr/>\n"
            "<p><b>患者氏名：</b>[患者]</p>\n<br/>\n"
            "<p><b>内服薬：</b></p>\n<ul>\n"
            "<li><b>[薬品1]</b><br/><i>[用法1]</i></li>\n"
            "<li><b>[薬品2]</b><br/><i>[用法2]</i></li>\n</ul>\n"
            "<p><b>備考：</b>[備考]</p>\n<br/>\n"
            "<right>[都市]、[日付]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[医師]</b><br/>医籍番号：[医籍番号]</center>",
            ["医院", "患者", "薬品1", "用法1", "薬品2", "用法2", "備考", "都市", "日付", "医師", "医籍番号"],
            ["総合健康クリニック", "佐藤花子", "アモキシシリン 500mg（1箱）", "8時間ごとに1カプセル、7日間服用。", "イブプロフェン 400mg（1箱）", "発熱・疼痛時に6時間ごとに1錠服用。", "水分を十分に摂り、7日後に症状が続く場合は再診。", "東京", "2026/12/02", "田中一郎 医師", "MD-123456"],
        ),
        (
            "修理作業伝票",
            "<center><h1>作業伝票 No. [伝票番号]</h1><h3>[会社]</h3></center>\n<hr/>\n"
            "<p><b>お客様：</b>[顧客] · <b>電話：</b>[電話]</p>\n"
            "<p><b>対象機器：</b>[機器]</p>\n"
            "<p><b>申告症状：</b>[症状]</p>\n"
            "<p><b>実施作業：</b>[作業]</p>\n"
            "<p><b>合計金額：</b>¥ [金額] · <b>保証期間：</b>[保証]</p>\n<br/>\n"
            "<right>[都市]、[日付]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[担当者]</b></center>",
            ["会社", "伝票番号", "顧客", "電話", "機器", "症状", "作業", "金額", "保証", "都市", "日付", "担当者"],
            ["テクノフィックス修理センター", "2026-0042", "鈴木健太", "03-5555-4321", "Dell Inspiron 15 ノートPC", "電源アダプター接続時に起動しない。", "DCジャック交換および内部清掃。", "32,000", "90日間", "東京", "2026/12/02", "株式会社マルセロテック"],
        ),
        (
            "お見積書",
            "<center><h1>御見積書</h1><h3>[会社]</h3></center>\n<hr/>\n"
            "<p><b>御中：</b>[顧客] · <b>ご連絡先：</b>[連絡先]</p>\n"
            "<p><b>明細：</b></p>\n<ul>\n<li>[項目1]</li>\n<li>[項目2]</li>\n</ul>\n"
            "<p><b>御見積合計：</b>¥ [合計] · <b>お支払条件：</b>[条件]</p>\n"
            "<p><i>有効期限：[有効期限]</i></p>\n<br/>\n"
            "<right>[都市]、[日付]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[営業担当]</b></center>",
            ["会社", "顧客", "連絡先", "項目1", "項目2", "合計", "条件", "有効期限", "都市", "日付", "営業担当"],
            ["ホライズン商事株式会社", "グッドビューマート", "03-3344-5566", "感熱ラベルロール 100x50 mm × 10本 — ¥ 45,000", "ワックスリボン 110x74 m × 2本 — ¥ 7,000", "52,000", "銀行振込（15日以内）", "発行日より10日間", "東京", "2026/12/02", "高橋 · 営業部"],
        ),
        (
            "来院証明書",
            "<center><h1>来院証明書</h1><h3>[医院]</h3></center>\n<hr/>\n"
            "<p><b>[氏名]</b> 様（ID：<b>[番号]</b>）は <b>[日付]</b> の <b>[来院時刻]</b> から <b>[帰宅時刻]</b> まで <b>[区分]</b> として来院されたことを証明します。</p>\n<br/>\n"
            "<right>[都市]、[日付]</right>\n<br/><br/><br/>\n"
            "<center>________________________________________<br/><b>[担当者]</b></center>",
            ["医院", "氏名", "番号", "日付", "来院時刻", "帰宅時刻", "区分", "都市", "担当者"],
            ["総合健康クリニック", "伊藤美咲", "ID 234567890", "2026/12/02", "14:00", "15:20", "外来受診患者", "東京", "受付 / 田中医師"],
        ),
        (
            "納品受領書",
            "<center><h1>納品受領書</h1></center>\n<hr/>\n"
            "<p><b>注文・伝票番号：</b>[注文番号] · <b>個口数：</b>[個口数]</p>\n"
            "<p><b>荷送人：</b>[荷送人]</p>\n"
            "<p><b>荷受人：</b>[荷受人]</p>\n"
            "<p><b>配送先住所：</b>[住所]</p>\n"
            "<p><b>備考：</b>[備考]</p>\n<hr/>\n"
            "<p>受領日時：<b>[日時]</b> · 受領者：<b>[受領者]</b>（ID：[受領者ID]）</p>\n<br/><br/>\n"
            "<center>________________________________________<br/>受領者署名</center>",
            ["注文番号", "個口数", "荷送人", "荷受人", "住所", "備考", "日時", "受領者", "受領者ID"],
            ["ORD-9081", "3箱", "中央物流株式会社", "南センター店", "東京都千代田区丸の内1-1-1", "搬入口Bへ納品", "2026/12/02 14:58", "中村誠", "ID 456789012"],
        ),
        (
            "家賃領収書",
            "<center><h1>家賃領収書</h1></center>\n<hr/>\n"
            "<p><b>[借主]</b> 様（ID：[借主ID]）より物件 <b>[物件]</b>（<b>[対象月]</b> 分）の賃料合計 <b>¥ [合計]</b> を領収いたしました。</p>\n<ul>\n"
            "<li>家賃：¥ [家賃]</li>\n"
            "<li>共益費・管理費：¥ [管理費]</li>\n</ul>\n"
            "<right>[都市]、[日付]</right>\n<br/><br/>\n"
            "<center>________________________________________<br/><b>[貸主]</b><br/>ID：[貸主ID]</center>",
            ["借主", "借主ID", "合計", "物件", "対象月", "家賃", "管理費", "都市", "日付", "貸主", "貸主ID"],
            ["小林健", "ID 345678901", "215,000", "花見町1-20-34号室", "2026年12月", "180,000", "35,000", "東京", "2026/12/02", "吉田正雄", "ID 111222333"],
        ),
    ],
}


def build_db(lang: str) -> None:
    dst = os.path.join(DB_DIR, f"etiqueta_{lang}.db")
    shutil.copyfile(ORIG_DB, dst)

    conn = sqlite3.connect(dst)
    cur = conn.cursor()

    cur.execute(
        "CREATE TABLE IF NOT EXISTS etq_idioma (codigo TEXT PRIMARY KEY, nome TEXT NOT NULL)"
    )
    cur.execute("DELETE FROM etq_idioma")
    cur.execute(
        "INSERT INTO etq_idioma (codigo, nome) VALUES (?, ?)",
        (lang, LANG_NAMES[lang]),
    )

    if lang != "pt":
        # Atualiza eventos do calendario
        cur.execute("DELETE FROM calendario_eventos")
        for idx, (dia, mes, ano, ev, cor) in enumerate(CALENDAR_EVENTS[lang], start=1):
            cur.execute(
                "INSERT INTO calendario_eventos (id, dia, mes, ano, evento, cor, dtcad) "
                "VALUES (?, ?, ?, ?, ?, ?, '2026-12-02 15:15:43')",
                (idx, dia, mes, ano, ev, cor),
            )

        # Atualiza modelos de nota e seus dados de exemplo
        cur.execute("DELETE FROM nota_dados")
        cur.execute("DELETE FROM nota")
        for idx, (nome, html, rotulos, valores) in enumerate(TEMPLATES[lang] + EXTRAS[lang], start=1):
            r_cols = ", ".join(f"rotulo{i:02d}" for i in range(1, len(rotulos) + 1))
            r_qs = ", ".join("?" for _ in rotulos)
            cur.execute(
                f"INSERT INTO nota (id, nome, texto, {r_cols}, dtcad) VALUES (?, ?, ?, {r_qs}, '2026-12-02 15:00:00')",
                [idx, nome, html] + list(rotulos),
            )
            c_cols = ", ".join(f"coluna{i:02d}" for i in range(1, len(valores) + 1))
            c_qs = ", ".join("?" for _ in valores)
            cur.execute(
                f"INSERT INTO nota_dados (id, nota_id, {c_cols}, dtcad) VALUES (?, ?, {c_qs}, '2026-12-02 15:00:00')",
                [idx, idx] + list(valores),
            )

    conn.commit()
    conn.close()


def main() -> None:
    if not os.path.exists(ORIG_DB):
        raise FileNotFoundError(f"Banco base nao encontrado: {ORIG_DB}")
    for lang in LANG_NAMES:
        build_db(lang)
        print(f"Gerado db/etiqueta_{lang}.db ({LANG_NAMES[lang]})")


if __name__ == "__main__":
    main()
