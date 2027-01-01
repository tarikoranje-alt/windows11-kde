# KDE Plasma için Windows 11 görünümü

*[English](README.md)*

KDE Plasma masaüstünü Windows 11 gibi gösterir ve çalıştırır. Bütün sürümler için tek dosya: kurucu hangi Plasma'nın yüklü olduğunu kendisi bulur, ona uygun parçaları kurar.

![Başlat menüsü](ekran/baslat.jpg)

Bu resmî olmayan bir hayran projesidir, Microsoft ile ilgisi yoktur. Duvar kağıdı, simgeler ve imleçler bu proje için çizildi, Windows'tan hiçbir şey kopyalanmadı. Yazı tipi, Microsoft'un açık lisansla yayımladığı Selawik.

## Neler değişir

- **Görev çubuğu**: ortalanmış uygulamalar, arama kutusu, görev görünümü, okun altında tepsi simgeleri, en sağda masaüstünü göster. İkinci ekranın kendi çubuğu olur (Plasma 6)
- **Başlat menüsü**: arama, sabitlenenler, tüm uygulamalar, son dosyalar, güç düğmesi, sağ tık menüsü
- **Widget paneli**, on bir widget: hava durumu, takvim, sistem, yapılacaklar, not, çalan parça, dünya saati, zamanlayıcı, hesap makinesi, fotoğraflar ve son dosyalar. Ekle, kaldır, sürükle
- **Görev Görünümü**: `Win + Tab`, üç parmakla kaydırma ya da görev çubuğundaki düğme; pencereyi başka masaüstüne sürükleyebilirsin (Plasma 6)
- **Yaslama düzenleri**: `Win + Z` ya da pencereyi üst kenara sürükle. Yerini seçince kalan alan için öteki pencereler önerilir
- **Windows kısayolları** ve `Win + X` menüsü
- **Dosya Gezgini ve Terminal**: Dolphin'de Windows'taki gibi komut çubuğu, Konsole'da Windows Terminal renkleri ve sekmeleri
- **Hızlı ayarlar**: ağ listesiyle Wi-Fi, Bluetooth, uçak modu, gece ışığı, koyu tema, rahatsız etmeyin, parlaklık, ses ve her uygulamanın sesini ayrı ayarlayan karıştırıcı
- **Bildirimler ve takvim** tek panelde; altında bildirimleri susturan odak sayacı
- **Her ekranda görev çubuğu**, o ekranın uygulamalarıyla
- **Yedi dil**: Türkçe, İngilizce, Almanca, Felemenkçe, Fransızca, İspanyolca, Portekizce
- **Pencereler, simgeler, imleç, yazı tipi, duvar kağıdı, kilit ekranı arka planı ve açılış ekranı**, açık ve koyu

| | |
|---|---|
| ![Hızlı ayarlar](ekran/hizli.jpg) | ![Koyu tema](ekran/koyu.jpg) |
| ![Widget paneli](ekran/widget.jpg) | ![Görev Görünümü](ekran/gorev.jpg) |

## Kurulum

**[Windows11-KDE.AppImage dosyasını indir](https://github.com/tarikoranje-alt/windows11-kde/releases/latest/download/Windows11-KDE.AppImage)**

1. İnen dosyaya çift tıkla. Dosya internetten geldiği için KDE çalıştırılsın mı diye sorar: önce **Çalıştır**, sonra **Sürdür** de.
2. **Şimdi kur** de.

Birkaç saniye sürer, parola ve oturum kapatma istemez.

İstersen terminale şu satırı yapıştır, aynı pencereyi açar:

```
curl -fsSL https://raw.githubusercontent.com/tarikoranje-alt/windows11-kde/main/kur.sh | bash
```

Güncellemek için yeni dosyayı indirip aç, **Güncelle** de.

## Klavye kısayolları

Win, Meta (Super) tuşudur.

| Tuşlar | |
|---|---|
| Win | Başlat |
| Win + S, Q | Arama |
| Win + A, N, W | Hızlı ayarlar, bildirimler, widget'lar |
| Win + X | Başlat'ın sağ tık menüsü |
| Win + R | Çalıştır |
| Win + E, I, U, K | Dosyalar, Ayarlar, Erişilebilirlik, Ekranlar |
| Win + Pause | Bilgisayar hakkında |
| Win + 1 … 9 | Görev çubuğundaki o uygulama |
| Win + ok tuşları | Büyüt, küçült, yanlara ve köşelere yasla |
| Win + Z | Yaslama düzenleri |
| Win + Alt + ↑ ↓ | Üst ya da alt yarıya yasla |
| Win + Shift + ↑ ↓ | Boydan uzat, eski boyuna döndür |
| Win + Shift + ← → | Öbür ekrana taşı |
| Win + Shift + Enter | Tam ekran |
| Win + D, M, Shift + M | Masaüstünü göster, tümünü küçült, geri aç |
| Win + Home | Etkin pencere dışındakileri küçült |
| Win + Tab | Görev Görünümü |
| Win + Ctrl + D, F4, ← → | Masaüstü ekle, kapat, değiştir |
| Win + V, Win + . | Pano geçmişi, emoji |
| Win + Shift + S, Win + PrtSc | Ekran alıntısı, bütün ekran |
| Win + Shift + R | Ekran kaydı |
| Win + Space | Sonraki klavye düzeni |
| Win + Ctrl + V, Win + Alt + K | Ses çıkışı, mikrofonu kapat ya da aç |
| Win + P, L | Ekran seçimi, kilit |
| Ctrl + Shift + Esc | Görev Yöneticisi |

Kendin değiştirdiğin bir KDE kısayolu varsa o kalır. Bir uygulama kurulu değilse (örneğin Spectacle) onun tuşu da çalışmaz.

## Bilmekte yarar var

- İlk kurulumda Görev Görünümü yarım dakika kadar sonra hazır olur; KWin yeni parçayı hemen görmüyor.
- Hava durumu yalnızca bir şehir seçersen çalışır; o zaman şehrin yeri open-meteo.com'a sorulur. Seçmezsen internete çıkılmaz.
- Plasma 5.27'de `Win + Tab` KDE'nin kendi genel bakışını açar.
- Dolphin ya da Konsole'un araç çubuklarını önceden kendin düzenlediysen onlara dokunulmaz.

## Kaldırma

Aynı dosyayı açıp **Kaldır** de ya da `~/.local/share/windows11-kde/kaldir.sh` çalıştır. Panellerin, duvar kağıdın, renklerin, simgelerin, yazı tiplerin ve kısayolların kurulumdan önceki hâline döner. Arada panellerde yaptığın değişiklikler silinir.

## Desteklenen sürümler

KDE Plasma 5.27 ve 6.x. 1.1 sürümü 5.27.12 (Ubuntu 24.04), 6.3.4 (Fedora 42) ve 6.8.4 (Fedora 44) üzerinde, 1.0 ayrıca 6.7.6 (Fedora 43) üzerinde; Wayland'de, sanal oturumlarda, taklit Wi-Fi, Bluetooth ve pil ile denendi. X11 oturumunda denenmedi. GNOME için: [windows11-gnome](https://github.com/tarikoranje-alt/windows11-gnome).

## Derleme

`paket/` üretilmiş dosyaları tutar. Yeniden üretmek için windows11-gnome deposunu da indirip (çizimler orada) `WIN11_CORE=../windows11-gnome/core python3 uret.py` çalıştır; `python3 -I kurulum/paket.py` hepsini `dist/` içinde tek kurucu yapar. `dev/` içindeki betikler sınavları kutularda çalıştırır.
