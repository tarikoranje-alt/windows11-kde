.pragma library
// sıra: de nl fr es pt
var S = {
"Windows 11 kurulumu": [
"Windows 11 Setup",
"Windows 11 Setup",
"Installation de Windows 11",
"Instalación de Windows 11",
"Instalação do Windows 11"
],
"Kuruluyor…": [
"Wird installiert…",
"Installeren…",
"Installation…",
"Instalando…",
"A instalar…"
],
"Kaldırılıyor…": [
"Wird entfernt…",
"Verwijderen…",
"Suppression…",
"Quitando…",
"A remover…"
],
"Hazır": [
"Fertig",
"Klaar",
"C’est prêt",
"Listo",
"Tudo pronto"
],
"Kaldırıldı": [
"Entfernt",
"Verwijderd",
"Supprimé",
"Quitado",
"Removido"
],
"Olmadı": [
"Etwas ist schiefgelaufen",
"Er ging iets mis",
"Un problème est survenu",
"Algo salió mal",
"Algo correu mal"
],
"KDE için Windows 11": [
"Windows 11 für KDE",
"Windows 11 voor KDE",
"Windows 11 pour KDE",
"Windows 11 para KDE",
"Windows 11 para KDE"
],
"Birkaç saniye sürer. Görev çubuğu bir an kaybolup geri gelir.": [
"Das dauert ein paar Sekunden. Die Taskleiste verschwindet kurz.",
"Dit duurt een paar seconden. De taakbalk verdwijnt even.",
"Cela prend quelques secondes. La barre des tâches disparaîtra un instant.",
"Tarda unos segundos. La barra de tareas desaparecerá un momento.",
"Demora alguns segundos. A barra de tarefas desaparece por um momento."
],
"Masaüstün artık Windows 11 gibi. Oturumu kapatman gerekmiyor.": [
"Dein Desktop sieht jetzt wie Windows 11 aus. Abmelden ist nicht nötig.",
"Je bureaublad ziet er nu uit als Windows 11. Afmelden is niet nodig.",
"Votre Bureau ressemble maintenant à Windows 11. Inutile de fermer la session.",
"Tu escritorio ya se parece a Windows 11. No hace falta cerrar sesión.",
"O teu ambiente de trabalho já parece o Windows 11. Não é preciso terminar a sessão."
],
"KDE eski görünümüne döndü.": [
"KDE sieht wieder aus wie vorher.",
"KDE ziet er weer uit zoals voorheen.",
"KDE a retrouvé son apparence d’avant.",
"KDE vuelve a verse como antes.",
"O KDE voltou ao aspeto anterior."
],
"Başlat menüsü, görev çubuğu, hızlı ayarlar ve takvim": [
"Startmenü, Taskleiste, Schnelleinstellungen und Kalender",
"Startmenu, taakbalk, snelle instellingen en agenda",
"Menu Démarrer, barre des tâches, paramètres rapides et calendrier",
"Menú Inicio, barra de tareas, configuración rápida y calendario",
"Menu Iniciar, barra de tarefas, definições rápidas e calendário"
],
"Pencereler, simgeler, yazı tipi, imleç ve duvar kağıdı": [
"Fenster, Symbole, Schrift, Mauszeiger und Hintergrundbild",
"Vensters, pictogrammen, lettertype, muisaanwijzer en achtergrond",
"Fenêtres, icônes, police, curseur et arrière-plan",
"Ventanas, iconos, fuente, cursor y fondo de pantalla",
"Janelas, ícones, tipo de letra, cursor e imagem de fundo"
],
"Parola istemez; kaldırınca eski masaüstün geri gelir": [
"Kein Passwort nötig; beim Entfernen kommt dein alter Desktop zurück",
"Geen wachtwoord nodig; na verwijderen krijg je je oude bureaublad terug",
"Aucun mot de passe ; la suppression rétablit votre ancien Bureau",
"No pide contraseña; al quitarlo vuelve tu escritorio anterior",
"Não pede palavra-passe; ao remover, o ambiente antigo volta"
],
"Güncelle": [
"Aktualisieren",
"Bijwerken",
"Mettre à jour",
"Actualizar",
"Atualizar"
],
"Şimdi kur": [
"Jetzt installieren",
"Nu installeren",
"Installer maintenant",
"Instalar ahora",
"Instalar agora"
],
"Yeniden dene": [
"Erneut versuchen",
"Opnieuw proberen",
"Réessayer",
"Reintentar",
"Tentar novamente"
],
"Kapat": [
"Herunterfahren",
"Afsluiten",
"Arrêter",
"Apagar",
"Encerrar"
],
"Kaldır": [
"Entfernen",
"Verwijderen",
"Retirer",
"Quitar",
"Remover"
]
}
function cevir(dil, tr, en) {
    if (dil === "tr") return tr
    var i = ["de", "nl", "fr", "es", "pt"].indexOf(dil)
    return i >= 0 && S[tr] ? S[tr][i] : en
}
