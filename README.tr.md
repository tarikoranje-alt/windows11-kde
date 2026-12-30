# KDE Plasma için Windows 11 görünümü

*[English](README.md)*

KDE Plasma masaüstünü Windows 11 gibi gösterir ve çalıştırır. Bütün sürümler için tek dosya: kurucu hangi Plasma'nın yüklü olduğunu kendisi bulur, ona uygun parçaları kurar.

![Başlat menüsü](ekran/baslat.jpg)

Bu resmî olmayan bir hayran projesidir, Microsoft ile ilgisi yoktur. Duvar kağıdı, simgeler ve imleçler bu proje için çizildi, Windows'tan hiçbir şey kopyalanmadı. Yazı tipi, Microsoft'un açık lisansla yayımladığı Selawik.

## Neler değişir

- **Görev çubuğu**: ortalanmış uygulamalar, arama kutusu, görev görünümü, okun altında tepsi simgeleri, en sağda masaüstünü göster
- **Başlat menüsü**: arama, sabitlenenler, tüm uygulamalar, son dosyalar, güç düğmesi, sağ tık menüsü
- **Hızlı ayarlar**: ağ listesiyle Wi-Fi, Bluetooth, uçak modu, gece ışığı, koyu tema, rahatsız etmeyin, parlaklık ve ses
- **Bildirimler ve takvim** tek panelde
- **Pencereler, simgeler, imleç, yazı tipi, duvar kağıdı, kilit ekranı arka planı ve açılış ekranı**, açık ve koyu

| | |
|---|---|
| ![Hızlı ayarlar](ekran/hizli.jpg) | ![Koyu tema](ekran/koyu.jpg) |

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

## Kaldırma

Aynı dosyayı açıp **Kaldır** de ya da `~/.local/share/windows11-kde/kaldir.sh` çalıştır. Panellerin, duvar kağıdın, renklerin, simgelerin ve yazı tiplerin kurulumdan önceki hâline döner. Arada panellerde yaptığın değişiklikler silinir.

## Desteklenen sürümler

KDE Plasma 5.27 ve 6.x. 5.27.12 (Ubuntu 24.04), 6.3.4 (Fedora 42), 6.7.6 (Fedora 43) ve 6.8.4 (Fedora 44) üzerinde; Wayland'de, sanal oturumlarda, taklit Wi-Fi, Bluetooth ve pil ile denendi. X11 oturumunda denenmedi. GNOME için: [windows11-gnome](https://github.com/tarikoranje-alt/windows11-gnome).

## Derleme

`paket/` üretilmiş dosyaları tutar. Yeniden üretmek için windows11-gnome deposunu da indirip (çizimler orada) `WIN11_CORE=../windows11-gnome/core python3 uret.py` çalıştır; `python3 -I kurulum/paket.py` hepsini `dist/` içinde tek kurucu yapar. `dev/` içindeki betikler sınavları kutularda çalıştırır.
