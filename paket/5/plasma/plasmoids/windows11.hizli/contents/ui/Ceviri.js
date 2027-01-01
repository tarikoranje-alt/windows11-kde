.pragma library
// sıra: de nl fr es pt
var S = {
"Ethernet": [
"Ethernet",
"Ethernet",
"Ethernet",
"Ethernet",
"Ethernet"
],
"Uçak modu": [
"Flugzeugmodus",
"Vliegtuigstand",
"Mode Avion",
"Modo avión",
"Modo de avião"
],
"Gece ışığı": [
"Nachtmodus",
"Nachtlamp",
"Éclairage nocturne",
"Luz nocturna",
"Luz noturna"
],
"Koyu tema": [
"Dunkler Modus",
"Donkere modus",
"Mode sombre",
"Modo oscuro",
"Modo escuro"
],
"Rahatsız etmeyin": [
"Nicht stören",
"Niet storen",
"Ne pas déranger",
"No molestar",
"Não incomodar"
],
"Ses karıştırıcı": [
"Lautstärkemixer",
"Volumemixer",
"Mélangeur de volume",
"Mezclador de volumen",
"Misturador de volume"
],
"Tüm ayarlar": [
"Alle Einstellungen",
"Alle instellingen",
"Tous les paramètres",
"Toda la configuración",
"Todas as definições"
],
"Geri": [
"Zurück",
"Vorige",
"Retour",
"Atrás",
"Anterior"
],
"Ses": [
"Sound",
"Geluid",
"Son",
"Sonido",
"Som"
],
"Bağlı": [
"Verbunden",
"Verbonden",
"Connecté",
"Conectado",
"Ligado"
],
"Bağlanıyor…": [
"Verbindung wird hergestellt…",
"Verbinden…",
"Connexion…",
"Conectando…",
"A ligar…"
],
"Ağ güvenlik anahtarı": [
"Netzwerksicherheitsschlüssel",
"Netwerkbeveiligingssleutel",
"Clé de sécurité réseau",
"Clave de seguridad de red",
"Chave de segurança de rede"
],
"Bağlantıyı kes": [
"Trennen",
"Verbinding verbreken",
"Déconnecter",
"Desconectar",
"Desligar"
],
"İptal": [
"Abbrechen",
"Annuleren",
"Annuler",
"Cancelar",
"Cancelar"
],
"Bağlan": [
"Verbinden",
"Verbinden",
"Connecter",
"Conectar",
"Ligar"
],
"Daha fazla Wi-Fi ayarı": [
"Weitere WLAN-Einstellungen",
"Meer wifi-instellingen",
"Plus de paramètres Wi-Fi",
"Más opciones de Wi-Fi",
"Mais definições de Wi-Fi"
],
"Çıkış aygıtı": [
"Ausgabegerät",
"Uitvoerapparaat",
"Périphérique de sortie",
"Dispositivo de salida",
"Dispositivo de saída"
],
"Ses çalan uygulama yok": [
"Keine App gibt Ton wieder",
"Geen app speelt geluid af",
"Aucune application ne produit de son",
"Ninguna aplicación reproduce sonido",
"Nenhuma aplicação está a reproduzir som"
],
"Hızlı ayarlar": [
"Schnelleinstellungen",
"Snelle instellingen",
"Paramètres rapides",
"Configuración rápida",
"Definições rápidas"
]
}
function cevir(dil, tr, en) {
    if (dil === "tr") return tr
    var i = ["de", "nl", "fr", "es", "pt"].indexOf(dil)
    return i >= 0 && S[tr] ? S[tr][i] : en
}
