.pragma library
// sıra: de nl fr es pt
var S = {
"Bildirimler": [
"Benachrichtigungen",
"Meldingen",
"Notifications",
"Notificaciones",
"Notificações"
],
"Rahatsız etmeyin": [
"Nicht stören",
"Niet storen",
"Ne pas déranger",
"No molestar",
"Não incomodar"
],
"Tümünü temizle": [
"Alle löschen",
"Alles wissen",
"Effacer tout",
"Borrar todo",
"Limpar tudo"
],
"Yeni bildirim yok": [
"Keine neuen Benachrichtigungen",
"Geen nieuwe meldingen",
"Aucune nouvelle notification",
"No hay notificaciones nuevas",
"Sem novas notificações"
],
"Kapat": [
"Herunterfahren",
"Afsluiten",
"Arrêter",
"Apagar",
"Encerrar"
],
"Takvimi daralt": [
"Reduzieren",
"Samenvouwen",
"Réduire",
"Contraer",
"Fechar"
],
"Takvimi genişlet": [
"Erweitern",
"Uitvouwen",
"Développer",
"Expandir",
"Expandir"
],
"Azalt": [
"Weniger",
"Minder",
"Moins",
"Menos",
"Menos"
],
" dk": [
" Min.",
" min",
" min",
" min",
" min"
],
"Artır": [
"Mehr",
"Meer",
"Plus",
"Más",
"Mais"
],
"Odaklanıyor": [
"Im Fokus",
"Focussen",
"Concentration",
"Concentrado",
"Em foco"
],
"Bitir": [
"Beenden",
"Stoppen",
"Terminer",
"Finalizar",
"Terminar"
],
"Odaklan": [
"Fokus",
"Focus",
"Se concentrer",
"Concentrarse",
"Foco"
],
"Önceki ay": [
"Voriger Monat",
"Vorige maand",
"Mois précédent",
"Mes anterior",
"Mês anterior"
],
"Sonraki ay": [
"Nächster Monat",
"Volgende maand",
"Mois suivant",
"Mes siguiente",
"Mês seguinte"
],
"Odak oturumu bitti": [
"Fokussitzung beendet",
"Focussessie afgelopen",
"Session de concentration terminée",
"Sesión de concentración terminada",
"Sessão de foco terminada"
]
}
function cevir(dil, tr, en) {
    if (dil === "tr") return tr
    var i = ["de", "nl", "fr", "es", "pt"].indexOf(dil)
    return i >= 0 && S[tr] ? S[tr][i] : en
}
