#!/usr/bin/env python3
"""Kaynaktan kurulacak dosyaları üretir: paket/ortak (her sürüm), paket/5 (Plasma 5.27), paket/6 (Plasma 6).
QML satırının sonunda //5 varsa yalnız Plasma 5'e, //6 varsa yalnız Plasma 6'ya girer."""
import json, os, shutil, sys
K = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, K + '/tools')
sys.dont_write_bytecode = True
import simge, tema
CORE = os.environ.get('WIN11_CORE') or os.path.expanduser('~/Premium/core')     # çizimler; windows11-gnome deposundaki core klasörü de olur
SURUM = '1.0'
P = K + '/paket'
shutil.rmtree(P, ignore_errors=True)
tema.hepsi(P + '/ortak', CORE)
os.makedirs(P + '/ortak/fonts/Selawik')
for f in os.listdir(CORE + '/yazi'):
    shutil.copy(f'{CORE}/yazi/{f}', P + '/ortak/fonts/Selawik/')
W = P + '/ortak/wallpapers'
for ad, dosya, gorunen in (('Windows11', 'win-masaustu-3b.jpg', 'Windows 11'), ('Windows11-Koyu', 'win-koyu-masaustu-3b.jpg', 'Windows 11 Dark')):
    os.makedirs(f'{W}/{ad}/contents/images')
    from PIL import Image
    b = Image.open(f'{CORE}/arka/{dosya}').size
    shutil.copy(f'{CORE}/arka/{dosya}', f'{W}/{ad}/contents/images/{b[0]}x{b[1]}.jpg')
    tema.yaz(f'{W}/{ad}/metadata.json', json.dumps({'KPlugin': {'Authors': [{'Name': 'tarikoranje-alt'}], 'Id': ad, 'Name': gorunen}}, indent=1))
def qml(kaynak, s):       # sürüme göre satır seçer
    diger = '//6' if s == '5' else '//5'
    x = [x.rstrip() for x in open(kaynak).read().split('\n') if not x.rstrip().endswith(diger)]
    return '\n'.join(x[:-3].rstrip() if x.endswith('//' + s) else x for x in x)
APPLET = {'baslat': ('Windows 11 Start', 'Windows 11 Başlat', 'start-here-kde', ['org.kde.plasma.launchermenu']), 'hizli': ('Windows 11 Quick Settings', 'Windows 11 Hızlı Ayarlar', 'configure', []),
          'saat': ('Windows 11 Clock', 'Windows 11 Saat', 'preferences-system-time', [])}
for s in '56':
    for ad, (en, tr, ikon, saglar) in APPLET.items():
        d = f'{P}/{s}/plasma/plasmoids/windows11.{ad}'
        for kaynak in ('ortak', ad):
            for f in os.listdir(f'{K}/kaynak/{kaynak}'):
                tema.yaz(f'{d}/contents/ui/{f}', qml(f'{K}/kaynak/{kaynak}/{f}', s))
        simge.hepsi(d + '/contents/resimler')
        for f in ('basla.svg', 'gorev-gorunumu.svg'):
            shutil.copy(f'{CORE}/simge/{f}', d + '/contents/resimler/')
        m = {'KPackageStructure': 'Plasma/Applet', 'KPlugin': {'Authors': [{'Name': 'tarikoranje-alt'}], 'Category': 'Windows and Tasks', 'Description': en, 'Description[tr]': tr, 'EnabledByDefault': True, 'Icon': ikon,
             'Id': f'windows11.{ad}', 'Name': en, 'Name[tr]': tr, 'Version': SURUM}, 'X-Plasma-API': 'declarativeappletscript', 'X-Plasma-MainScript': 'ui/main.qml', 'X-Plasma-Provides': saglar}
        if s == '6':
            m['X-Plasma-API-Minimum-Version'] = '6.0'
        else:
            m['KPlugin']['ServiceTypes'] = ['Plasma/Applet']
        tema.yaz(d + '/metadata.json', json.dumps(m, indent=1, ensure_ascii=False))
        if ad == 'baslat':
            tema.yaz(d + '/contents/config/main.xml', '''<?xml version="1.0" encoding="UTF-8"?>
<kcfg xmlns="http://www.kde.org/standards/kcfg/1.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="http://www.kde.org/standards/kcfg/1.0 http://www.kde.org/standards/kcfg/1.0/kcfg.xsd">
  <kcfgfile name=""/>
  <group name="General">
    <entry name="ilkler" type="StringList"><default>preferred://browser,org.kde.dolphin.desktop,systemsettings.desktop,org.kde.discover.desktop,org.kde.kate.desktop,org.kde.konsole.desktop,org.kde.kcalc.desktop,org.kde.gwenview.desktop,org.kde.okular.desktop,org.kde.elisa.desktop,org.kde.spectacle.desktop,org.kde.plasma-systemmonitor.desktop</default></entry>
    <entry name="tasindi" type="Bool"><default>false</default></entry>
  </group>
</kcfg>
''')
for s in '56':             # kurulum penceresi
    d = f'{P}/kurucu{s}'
    for f in ('kurucu/main.qml', 'ortak/Renk.qml', 'ortak/Yazi.qml', 'ortak/Komut.qml'):
        tema.yaz(f'{d}/contents/ui/{os.path.basename(f)}', qml(f'{K}/kaynak/{f}', s))
    os.makedirs(d + '/contents/resimler'); shutil.copy(CORE + '/simge/basla.svg', d + '/contents/resimler/')
    m = {'KPackageStructure': 'Plasma/Applet', 'KPlugin': {'Id': 'windows11.kurucu', 'Name': 'Windows 11 setup', 'Name[tr]': 'Windows 11 kurulumu', 'Icon': 'system-software-install', 'Version': SURUM},
         'X-Plasma-API': 'declarativeappletscript', 'X-Plasma-MainScript': 'ui/main.qml'}
    if s == '6': m['X-Plasma-API-Minimum-Version'] = '6.0'
    else: m['KPlugin']['ServiceTypes'] = ['Plasma/Applet']
    tema.yaz(d + '/metadata.json', json.dumps(m, indent=1, ensure_ascii=False))
tema.yaz(P + '/surum', SURUM + '\n')
print('paket hazır:', sum(len(f) for _, _, f in os.walk(P)), 'dosya')
