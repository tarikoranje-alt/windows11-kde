.pragma library
// sıra: de nl fr es pt
var S = {
"Bu masaüstünde açık pencere yok": [
"Keine offenen Fenster auf diesem Desktop",
"Geen open vensters op dit bureaublad",
"Aucune fenêtre ouverte sur ce bureau",
"No hay ventanas abiertas en este escritorio",
"Nenhuma janela aberta neste ambiente de trabalho"
],
"Masaüstü ": [
"Desktop ",
"Bureaublad ",
"Bureau ",
"Escritorio ",
"Ambiente de trabalho "
],
"Yeni masaüstü": [
"Neuer Desktop",
"Nieuw bureaublad",
"Nouveau bureau",
"Nuevo escritorio",
"Novo ambiente"
]
}
function cevir(dil, tr, en) {
    if (dil === "tr") return tr
    var i = ["de", "nl", "fr", "es", "pt"].indexOf(dil)
    return i >= 0 && S[tr] ? S[tr][i] : en
}
