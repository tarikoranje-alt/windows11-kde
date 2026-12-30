"""KDE için Windows 11 görünümü: renk şemaları, Plasma teması (SVG), pencere çerçevesi (Aurorae), simge ve imleç takımı, açılış ekranı."""
import json, math, os, shutil

SINIF = ('Text', 'Background', 'Highlight', 'ViewText', 'ViewBackground', 'ButtonText', 'ButtonBackground')
STIL = '<style type="text/css" id="current-color-scheme">' + ''.join(f'.ColorScheme-{s}{{color:{r}}}' for s, r in zip(
    SINIF, ('#1b1b1b', '#f3f3f3', '#005fb8', '#1b1b1b', '#ffffff', '#1b1b1b', '#fdfdfd'))) + '</style>'


def svg(govde, w=400, h=400, stil=True):
    return f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs>{STIL if stil else ""}</defs>{govde}</svg>'


def boya(renk, o=1):
    """'Text' gibi bir ad → sistem renk şeması; '#rrggbb' → sabit renk"""
    if renk.startswith('#'):
        return f'fill="{renk}" fill-opacity="{o}"'
    return f'class="ColorScheme-{renk}" fill="currentColor" fill-opacity="{o}"'


class Cerceve:
    """Dokuz parçalı esneyen çerçeve. r köşe, kenar=(renk, opaklık), golge=(genişlik, opaklık)"""
    def __init__(s, on, x, y, r=0, dolgu=('Background', 1), kenar=None, golge=None, alt='', kose=None, bosluk=None, ic=None, ustkenar=None, maske=False, duz=(), golgeli=True):
        s.on, s.x, s.y, s.r = on + '-' if on else '', x, y, r
        s.dolgu, s.kenar, s.golge, s.alt, s.bosluk, s.ic, s.ustkenar, s.maske, s.duz = dolgu, kenar, golge, alt, bosluk, ic, ustkenar, maske, duz
        s.k, s.golgeli = max(kose or 0, r, 1), golgeli

    def kose(s, ad, dx, dy, id_=None, p=0):
        """ad: topleft… ; p: çevresindeki gölge payı (pencere çerçevesi)"""
        k, r = s.k, 0 if ad in s.duz else s.r
        t = k + p
        c = {'topleft': '', 'topright': f'translate({t} 0) scale(-1 1)', 'bottomleft': f'translate(0 {t}) scale(1 -1)', 'bottomright': f'translate({t} {t}) scale(-1 -1)'}[ad]
        g = f'<rect width="{t}" height="{t}" fill="#000" fill-opacity="0"/>'
        if p and s.golgeli:
            g += f'<path d="M0 0H{t}V{p}H{p + r}A{r} {r} 0 0 0 {p} {p + r}V{t}H0z" fill="url(#gk)"/>'
        yol = f'M{p} {t}V{p + r}A{r} {r} 0 0 1 {p + r} {p}H{t}V{t}z'
        if s.dolgu:
            g += f'<path d="{yol}" {boya(*s.dolgu)}/>'
        if s.kenar:
            i = max(r - 1, 0)
            g += f'<path d="M{p} {t}V{p + r}A{r} {r} 0 0 1 {p + r} {p}H{t}V{p + 1}H{p + r}A{i} {i} 0 0 0 {p + 1} {p + r}V{t}z" {boya(*s.kenar)}/>'
        return f'<g id="{id_ or s.on + ad}" transform="translate({s.x + dx} {s.y + dy}) {c}">{g}</g>'

    def kenar_(s, ad, dx, dy, u, p=0):
        t = s.k + p
        don = {'top': '', 'bottom': f'translate(0 {t}) scale(1 -1)', 'left': f'translate(0 {u}) rotate(-90)', 'right': f'translate({t} 0) rotate(90)'}[ad]
        g = f'<rect width="{u}" height="{t}" fill="#000" fill-opacity="0"/>'
        if p and s.golgeli:
            g += f'<rect width="{u}" height="{p}" fill="url(#gd)"/>'
        if s.dolgu:
            g += f'<rect y="{p}" width="{u}" height="{s.k}" {boya(*s.dolgu)}/>'
        k = s.kenar or (s.ustkenar if ad == 'top' else None)
        if k:
            g += f'<rect y="{p}" width="{u}" height="1" {boya(*k)}/>'
        if ad == 'bottom' and s.alt:
            g += f'<g transform="translate(0 {p})">{s.alt}</g>'
        return f'<g id="{s.on}{ad}" transform="translate({s.x + dx} {s.y + dy}) {don}">{g}</g>'

    def ciz(s, p=0, u=32):
        t = s.k + p
        c = s.kose('topleft', 0, 0, p=p) + s.kose('topright', t + u, 0, p=p) + s.kose('bottomleft', 0, t + u, p=p) + s.kose('bottomright', t + u, t + u, p=p)
        c += s.kenar_('top', t, 0, u, p) + s.kenar_('bottom', t, t + u, u, p) + s.kenar_('left', 0, t, u, p) + s.kenar_('right', t + u, t, u, p)
        c += f'<rect id="{s.on}center" x="{s.x + t}" y="{s.y + t}" width="{u}" height="{u}" {boya(*s.dolgu) if s.dolgu else "fill=%s fill-opacity=%s" % (chr(34) + "#000" + chr(34), chr(34) + "0" + chr(34))}/>'
        for tur, deg in (('margin', s.bosluk), ('inset', s.ic)):
            if deg is not None:
                for yon, d in zip(('top', 'right', 'bottom', 'left'), deg):
                    if d:
                        c += f'<rect id="{s.on}hint-{yon}-{tur}" x="{s.x + 100}" y="{s.y}" width="{d}" height="{d}" fill="#f0f" fill-opacity="0.01"/>'
                    else:
                        c += f'<rect id="{s.on}hint-{yon}-{tur}" x="{s.x + 100}" y="{s.y}" width="0.001" height="0.001" fill="#f0f" fill-opacity="0.01"/>'
        if s.maske:
            m = Cerceve('mask', s.x + 120, s.y, s.r, ('#000000', 1))
            c += m.ciz()
        return c


def golge_tanim(p, r, o):
    """Kenar (gd) ve köşe (gk) gölge geçişleri; köşe merkezi (p+r, p+r)"""
    d, k, n = '', '', 10
    for i in range(n + 1):
        t = i / n                                   # 0: pencerenin dibi, 1: en dış
        a = o * (1 - t) ** 2.4
        d += f'<stop offset="{1 - t:.3f}" stop-color="#000" stop-opacity="{a:.4f}"/>' if False else ''
        k += f'<stop offset="{(r + p * t) / (p + r):.4f}" stop-color="#000" stop-opacity="{a:.4f}"/>'
    for i in range(n, -1, -1):
        t = i / n
        d += f'<stop offset="{1 - t:.3f}" stop-color="#000" stop-opacity="{o * (1 - t) ** 2.4:.4f}"/>'
    return (f'<defs><linearGradient id="gd" gradientUnits="userSpaceOnUse" x1="0" y1="0" x2="0" y2="{p}">{d}</linearGradient>'
            f'<radialGradient id="gk" gradientUnits="userSpaceOnUse" cx="{p + r}" cy="{p + r}" r="{p + r}">{k}</radialGradient></defs>')


def ayri_golge(x, y, p, r, o):
    """Açılır pencerelerin 'shadow-' parçaları"""
    t, u = p + r, 32
    g = golge_tanim(p, r, o)
    bos = lambda w, h: f'<rect width="{w}" height="{h}" fill="#000" fill-opacity="0"/>'
    kose = bos(t, t) + f'<path d="M0 0H{t}V{p}A{r} {r} 0 0 0 {p} {t}H0z" fill="url(#gk)"/>'
    kenar = bos(u, p) + f'<rect width="{u}" height="{p}" fill="url(#gd)"/>'
    y0 = [('topleft', 0, 0, ''), ('topright', t + u, 0, f'translate({t} 0) scale(-1 1)'), ('bottomleft', 0, t + u, f'translate(0 {t}) scale(1 -1)'), ('bottomright', t + u, t + u, f'translate({t} {t}) scale(-1 -1)')]
    for ad, dx, dy, c in y0:
        g += f'<g id="shadow-{ad}" transform="translate({x + dx} {y + dy}) {c}">{kose}</g>'
    for ad, dx, dy, c in (('top', t, 0, ''), ('bottom', t, 2 * t + u - p, f'translate(0 {p}) scale(1 -1)'), ('left', 0, t, f'translate(0 {u}) rotate(-90)'), ('right', 2 * t + u - p, t, f'translate({p} 0) rotate(90)')):
        g += f'<g id="shadow-{ad}" transform="translate({x + dx} {y + dy}) {c}">{kenar}</g>'
    g += f'<rect id="shadow-center" x="{x + t}" y="{y + t}" width="{u}" height="{u}" fill="#000" fill-opacity="0"/>'
    for yon in ('top', 'right', 'bottom', 'left'):
        g += f'<rect id="shadow-hint-{yon}-margin" x="{x + 150}" y="{y}" width="{p}" height="{p}" fill="#f0f" fill-opacity="0.01"/>'
    return g


def yaz(yol, icerik):
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, 'w') as f:
        f.write(icerik)


def plasma_temasi(kok):
    d = kok + '/plasma/desktoptheme/windows11'
    esnet = '<rect id="hint-stretch-borders" x="390" y="390" width="4" height="4" fill="#f0f" fill-opacity="0.01"/>'
    # görev çubuğu ve üstündeki uygulama düğmeleri
    yaz(d + '/widgets/panel-background.svg', svg(Cerceve('', 0, 0, 0, ('Background', .9), ustkenar=('Text', .09), kose=2, bosluk=(0, 0, 0, 0), maske=True).ciz() + esnet))
    cubuk = lambda gen, renk, o=1: f'<g transform="translate(0 4) scale(1 -1)"><rect x="{16 - gen / 2}" y="1" width="{gen}" height="3" rx="1.5" {boya(renk, o)}/></g>'
    g, y = '', 0
    bos = (12, 10, 12, 10)      # 24 piksellik simge, 42 piksellik döşeme
    hal = [('normal', None, None, cubuk(5, 'Text', .5)), ('minimized', None, None, cubuk(5, 'Text', .5)), ('hover', ('ButtonBackground', .7), ('Text', .05), ''),
           ('focus', ('ButtonBackground', .85), ('Text', .06), cubuk(14, 'Highlight')), ('attention', ('#e8833a', .3), ('#e8833a', .5), cubuk(14, '#e8833a')),
           ('progress', ('Highlight', .28), None, ''), ('launcher', None, None, ''), ('launcher-hover', ('ButtonBackground', .7), ('Text', .05), '')]
    for i, (ad, dolgu, kenar, alt) in enumerate(hal):
        g += Cerceve(ad, 0 if i < 5 else 200, (i % 5) * 60, 4, dolgu, kenar, alt=alt, bosluk=bos, golgeli=False).ciz(3)
    ok = f'<path d="M0 0h6l-3 3z" {boya("Text", 0)}/>'
    g += ''.join(f'<g id="group-expander-{yon}" transform="translate({330 + 10 * i} 300)">{ok}</g>' for i, yon in enumerate(('bottom', 'top', 'left', 'right')))
    yaz(d + '/widgets/tasks.svg', svg(g + esnet))
    # açılır pencereler, masaüstü araçları, ipuçları
    yaz(d + '/dialogs/background.svg', svg(Cerceve('', 0, 0, 8, ('Background', .96), ('Text', .13), bosluk=(8, 8, 8, 8), maske=True).ciz() + ayri_golge(0, 130, 24, 8, .20) + esnet))
    yaz(d + '/widgets/background.svg', svg(Cerceve('', 0, 0, 8, ('Background', .92), ('Text', .12), bosluk=(10, 10, 10, 10), maske=True).ciz() + ayri_golge(0, 130, 14, 8, .14) + esnet))
    yaz(d + '/widgets/tooltip.svg', svg(Cerceve('', 0, 0, 5, ('Background', .97), ('Text', .13), bosluk=(6, 8, 6, 8), maske=True).ciz() + ayri_golge(0, 130, 10, 5, .16) + esnet))
    g = ''
    for i, (ad, dolgu, kenar) in enumerate((('normal', None, None), ('hover', ('Text', .055), None), ('selected', ('Text', .075), None), ('selected+hover', ('Text', .1), None))):
        g += Cerceve(ad, 0, i * 60, 4, dolgu, kenar, bosluk=(4, 6, 4, 6)).ciz()
    yaz(d + '/widgets/viewitem.svg', svg(g + esnet))
    g = ''
    for i, (ad, dolgu, kenar) in enumerate((('normal', None, None), ('pressed', ('Text', .08), None), ('section', None, None))):
        g += Cerceve(ad, 0, i * 60, 4, dolgu, kenar, bosluk=(4, 6, 4, 6)).ciz()
    yaz(d + '/widgets/listitem.svg', svg(g + esnet))
    g = ''
    for i, (ad, dolgu, kenar) in enumerate((('normal', ('ButtonBackground', .8), ('Text', .14)), ('pressed', ('Text', .08), ('Text', .1)), ('hover', ('Text', .03), ('Text', .14)), ('focus', None, ('Highlight', .9)),
                                            ('shadow', None, None), ('toolbutton-hover', ('Text', .06), None), ('toolbutton-pressed', ('Text', .1), None), ('toolbutton-focus', None, ('Highlight', .9)))):
        g += Cerceve(ad, 0 if i < 5 else 200, (i % 5) * 60, 4, dolgu, kenar, bosluk=(5, 7, 5, 7)).ciz()
    yaz(d + '/widgets/button.svg', svg(g + esnet))
    meta = {'KPlugin': {'Authors': [{'Name': 'tarikoranje-alt'}], 'Description': 'Windows 11 look for KDE Plasma', 'Description[tr]': 'KDE Plasma için Windows 11 görünümü', 'Id': 'windows11',
                        'Name': 'Windows 11', 'Version': '1.0', 'EnabledByDefault': True}, 'X-Plasma-API': '5.0'}
    yaz(d + '/metadata.json', json.dumps(meta, indent=1, ensure_ascii=False))
    yaz(d + '/plasmarc', '[ContrastEffect]\nenabled=false\n\n[BlurBehindEffect]\nenabled=true\n\n[AdaptiveTransparency]\nenabled=false\n')


# ————— renk şemaları —————
ACIK = dict(pencere='243,243,243', gorunum='255,255,255', dugme='253,253,253', baslik='243,243,243', yazi='27,27,27', soluk='93,93,93', vurgu='0,95,184', vurguyazi='255,255,255', alt='247,247,247', ipucu='249,249,249', secim2='204,228,247')
KOYU = dict(pencere='32,32,32', gorunum='39,39,39', dugme='55,55,55', baslik='32,32,32', yazi='255,255,255', soluk='197,197,197', vurgu='76,194,255', vurguyazi='0,0,0', alt='45,45,45', ipucu='44,44,44', secim2='0,62,115')


def renk_semasi(kok, ad, gorunen, r, koyu):
    s = f'''[ColorEffects:Disabled]
Color={r['pencere']}
ColorAmount=0
ColorEffect=0
ContrastAmount=0.6
ContrastEffect=1
IntensityAmount=0
IntensityEffect=0

[ColorEffects:Inactive]
ChangeSelectionColor=true
Color={r['soluk']}
ColorAmount=0
ColorEffect=0
ContrastAmount=0
ContrastEffect=0
Enable=false
IntensityAmount=0
IntensityEffect=0

'''
    def grup(ad, zemin, zemin2, yazi=r['yazi'], soluk=r['soluk']):
        return f'''[Colors:{ad}]
BackgroundAlternate={zemin2}
BackgroundNormal={zemin}
DecorationFocus={r['vurgu']}
DecorationHover={r['vurgu']}
ForegroundActive={r['vurgu'] if ad != 'Selection' else yazi}
ForegroundInactive={soluk}
ForegroundLink={r['vurgu'] if ad != 'Selection' else yazi}
ForegroundNegative={'255,153,164' if koyu else '196,43,28'}
ForegroundNeutral={'252,225,0' if koyu else '157,93,0'}
ForegroundNormal={yazi}
ForegroundPositive={'108,203,95' if koyu else '15,123,15'}
ForegroundVisited={'180,160,255' if koyu else '104,33,122'}

'''
    s += grup('Button', r['dugme'], r['secim2']) + grup('Complementary', KOYU['pencere'], KOYU['alt'], KOYU['yazi'], KOYU['soluk']) + grup('Header', r['baslik'], r['pencere']) + grup('Header][Inactive', r['baslik'], r['pencere'])
    s += grup('Selection', r['vurgu'], r['secim2'], r['vurguyazi'], r['vurguyazi']) + grup('Tooltip', r['ipucu'], r['pencere']) + grup('View', r['gorunum'], r['alt']) + grup('Window', r['pencere'], r['alt'])
    s += f'''[General]
ColorScheme={ad}
Name={gorunen}
shadeSortColumn=true

[KDE]
contrast=0

[WM]
activeBackground={r['pencere']}
activeBlend={r['pencere']}
activeForeground={r['yazi']}
inactiveBackground={r['pencere']}
inactiveBlend={r['pencere']}
inactiveForeground={r['soluk']}
'''
    yaz(f'{kok}/color-schemes/{ad}.colors', s)


# ————— pencere çerçevesi —————
def aurorae(kok, ad, gorunen, zemin, yazi, soluk, kenar, vurgu_o):
    d, P, R = f'{kok}/aurorae/themes/{ad}', 40, 8
    g = golge_tanim(P, R, .30)
    g += Cerceve('decoration', 0, 0, R, (zemin, 1), kenar).ciz(P)
    g2 = Cerceve('decoration-maximized', 0, 260, 0, (zemin, 1), kose=2).ciz()
    # 'mask' parçası bilerek yok: Plasma 6.8 maskeli çerçevelerin köşelerini mor boyuyor
    etkin = svg(g + g2, stil=False)
    yaz(d + '/decoration.svg', etkin)
    B, H = 46, 32
    kapat = f'M0 0H{B - 7}A7 7 0 0 1 {B} 7V{H}H0z'
    cizim = {'close': 'M18.5 11.5l9 9M27.5 11.5l-9 9', 'minimize': 'M18 16.5h10', 'maximize': 'M19.5 11.5h7a1 1 0 0 1 1 1v7a1 1 0 0 1-1 1h-7a1 1 0 0 1-1-1v-7a1 1 0 0 1 1-1z',
             'restore': 'M18.5 13.5h6a1 1 0 0 1 1 1v6a1 1 0 0 1-1 1h-6a1 1 0 0 1-1-1v-6a1 1 0 0 1 1-1zM20 11.5h6a1.5 1.5 0 0 1 1.5 1.5v6'}
    for b, yol in cizim.items():
        s = ''
        for i, (hal, zem, op, cz) in enumerate((('active', '#000000', 0, yazi), ('inactive', '#000000', 0, soluk), ('hover', '#c42b1c' if b == 'close' else yazi, 1 if b == 'close' else vurgu_o, '#ffffff' if b == 'close' else yazi),
                                                ('hover-inactive', '#c42b1c' if b == 'close' else yazi, 1 if b == 'close' else vurgu_o, '#ffffff' if b == 'close' else yazi),
                                                ('pressed', '#c42b1c' if b == 'close' else yazi, .85 if b == 'close' else vurgu_o * .7, '#ffffff' if b == 'close' else yazi), ('deactivated', '#000000', 0, soluk))):
            zeminyol = kapat if b == 'close' else f'M0 0H{B}V{H}H0z'
            s += f'<g id="{hal}-center" transform="translate(0 {i * 40})"><path d="M0 0H{B}V{H}H0z" fill="#000" fill-opacity="0"/><path d="{zeminyol}" fill="{zem}" fill-opacity="{op}"/><path d="{yol}" fill="none" stroke="{cz}" stroke-width="1" stroke-linecap="round" stroke-linejoin="round"{" stroke-opacity=%s.5%s" % (chr(34), chr(34)) if hal == "deactivated" else ""}/></g>'
        yaz(f'{d}/{b}.svg', svg(s, B, 240, stil=False))
    rgb = lambda h: ','.join(str(int(h[i:i + 2], 16)) for i in (1, 3, 5))
    yaz(f'{d}/{ad}rc', f'''[General]
ActiveTextColor={rgb(yazi)},255
InactiveTextColor={rgb(soluk)},255
UseTextShadow=false
TitleAlignment=Left
TitleVerticalAlignment=Center
Animation=80
LeftButtons=M
RightButtons=IAX
Shadow=true

[Layout]
BorderLeft=1
BorderRight=1
BorderBottom=1
TitleEdgeTop=0
TitleEdgeBottom=0
TitleEdgeLeft=9
TitleEdgeRight=0
TitleEdgeTopMaximized=0
TitleEdgeBottomMaximized=0
TitleEdgeLeftMaximized=9
TitleEdgeRightMaximized=0
TitleBorderLeft=8
TitleBorderRight=8
TitleHeight=32
ButtonWidth=46
ButtonWidthMenu=16
ButtonHeight=32
ButtonSpacing=0
ButtonMarginTop=0
ExplicitButtonSpacer=10
PaddingTop={P}
PaddingBottom={P}
PaddingLeft={P}
PaddingRight={P}
''')
    yaz(d + '/metadata.desktop', f'''[Desktop Entry]
Name={gorunen}
Comment=Windows 11 window frame
X-KDE-PluginInfo-Author=tarikoranje-alt
X-KDE-PluginInfo-Name={ad}
X-KDE-PluginInfo-Version=1.0
''')


# ————— simgeler ve imleç —————
ESLE = {'org.gnome.Nautilus': 'org.kde.dolphin system-file-manager file-manager', 'org.gnome.Settings': 'systemsettings preferences-system org.kde.systemsettings', 'org.gnome.Ptyxis': 'org.kde.konsole utilities-terminal konsole',
        'org.gnome.TextEditor': 'org.kde.kate kate org.kde.kwrite kwrite accessories-text-editor', 'org.gnome.Calculator': 'accessories-calculator org.kde.kcalc kcalc org.kde.kalk',
        'org.gnome.SystemMonitor': 'utilities-system-monitor org.kde.plasma-systemmonitor ksysguard', 'org.gnome.Software': 'plasmadiscover org.kde.discover system-software-install muondiscover',
        'org.gnome.Loupe': 'org.kde.gwenview gwenview org.kde.koko', 'org.gnome.Papers': 'org.kde.okular okular graphics-viewer-document', 'org.gnome.FileRoller': 'org.kde.ark ark utilities-file-archiver',
        'org.gnome.Decibels': 'org.kde.elisa elisa org.kde.juk juk multimedia-audio-player', 'org.gnome.Showtime': 'org.kde.haruna haruna org.kde.dragonplayer dragonplayer multimedia-video-player',
        'org.gnome.Snapshot': 'org.kde.kamoso kamoso camera-web', 'org.gnome.Yelp': 'help-browser org.kde.khelpcenter system-help', 'org.gnome.DiskUtility': 'partitionmanager org.kde.partitionmanager',
        'org.gnome.baobab': 'org.kde.filelight filelight', 'org.gnome.clocks': 'org.kde.kclock kclock', 'org.gnome.Calendar': 'org.kde.korganizer korganizer org.kde.merkuro.calendar office-calendar', 'org.gnome.Maps': 'org.kde.marble marble',
        'org.gnome.Contacts': 'org.kde.kaddressbook kaddressbook', 'org.gnome.SimpleScan': 'org.kde.skanlite org.kde.skanpage scanner', 'org.gnome.Characters': 'org.kde.plasma.emojier preferences-desktop-emoticons',
        'org.gnome.Weather': 'org.kde.kweather', 'org.gnome.font-viewer': 'org.kde.kfontview kfontview', 'org.gnome.Connections': 'org.kde.krdc krdc'}


def simgeler(kok, core):
    kaynak = next(k for k in (core + '/ikon/Premium-Win11', core + '/ikon/Windows11-GNOME') if os.path.isdir(k))
    d = kok + '/icons/Windows11'
    shutil.copytree(kaynak, d, symlinks=True)
    shutil.rmtree(d + '/renkli')
    apps = d + '/scalable/apps/'
    for k, adlar in ESLE.items():
        for a in adlar.split():
            shutil.copy(f'{apps}{k}.svg', f'{apps}{a}.svg')
    for a in ('spectacle', 'org.kde.spectacle'):
        shutil.copy(core + '/simge/ekran-al.svg', f'{apps}{a}.svg')
    for a in ('start-here', 'start-here-kde', 'start-here-kde-plasma'):
        shutil.copy(core + '/simge/basla.svg', f'{apps}{a}.svg')
    shutil.copy(core + '/simge/bilgisayar.svg', apps + 'hwinfo.svg')
    shutil.copy(core + '/simge/bilgisayar.svg', d + '/scalable/devices/computer-laptop.svg')
    for ad, dizin in (('win-kapat', 'window-close'), ):
        pass
    dizinler = [x for x in ('scalable/places', 'scalable/mimetypes', 'scalable/devices', 'scalable/apps', 'symbolic/status')]
    baglam = dict(places='Places', mimetypes='MimeTypes', devices='Devices', apps='Applications', status='Status')
    s = lambda ad, ana, dz: f'[Icon Theme]\nName={ad}\nComment=Windows 11 look for KDE Plasma\nInherits={ana}\nExample=folder\nFollowsColorScheme=true\nDirectories={dz}\n'
    ic = ''.join(f'\n[{x}]\nContext={baglam[x.split("/")[1]]}\nSize={16 if "symbolic" in x else 48}\nMinSize=8\nMaxSize=512\nType=Scalable\n' for x in dizinler)
    yaz(d + '/index.theme', s('Windows 11', 'breeze,Adwaita,hicolor', ','.join(dizinler)) + ic)
    k = kok + '/icons/Windows11-Koyu'
    shutil.copytree(d, k, symlinks=True, ignore=shutil.ignore_patterns('cursors', 'cursor.theme'))
    yaz(k + '/index.theme', s('Windows 11 Dark', 'breeze-dark,breeze,Adwaita,hicolor', ','.join(dizinler)) + ic)


# ————— genel tema paketleri ve açılış ekranı —————
SPLASH = '''import QtQuick 2.15

Rectangle {
    id: kok
    color: "#000000"
    property int stage

    onStageChanged: if (stage === 2) giris.start(); else if (stage === 5) cikis.start()

    Item {
        id: orta
        anchors.fill: parent
        opacity: 0
        Image {
            id: amblem
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -parent.height * 0.08
            width: Math.round(parent.height * 0.13); height: width
            sourceSize.width: 512; sourceSize.height: 512
            source: "images/basla.svg"
        }
        Item {
            id: halka
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.74
            width: Math.round(parent.height * 0.045); height: width
            property real t: 0
            NumberAnimation on t { from: 0; to: 1; duration: 4200; loops: Animation.Infinite }
            Repeater {
                model: 6
                Item {
                    anchors.fill: parent
                    property real f: Math.max(0, Math.min(1, (halka.t * 2 % 1) * 1.45 - index * 0.055))
                    // başta ve sonda hızlı, ortada yavaş dönen noktalar
                    rotation: 360 * (f + 0.13 * Math.sin(2 * Math.PI * f)) + 215
                    opacity: f <= 0 || f >= 1 ? 0 : 1
                    Rectangle { width: Math.max(3, halka.width * 0.09); height: width; radius: width / 2; color: "white"; anchors.horizontalCenter: parent.horizontalCenter; antialiasing: true }
                }
            }
        }
    }
    NumberAnimation { id: giris; target: orta; property: "opacity"; from: 0; to: 1; duration: 500 }
    NumberAnimation { id: cikis; target: orta; property: "opacity"; from: 1; to: 0; duration: 300 }
}
'''


def genel_tema(kok, core, kimlik, ad, renk, simge, cerceve):
    d = f'{kok}/plasma/look-and-feel/{kimlik}'
    yaz(d + '/metadata.json', json.dumps({'KPackageStructure': 'Plasma/LookAndFeel', 'KPlugin': {'Authors': [{'Name': 'tarikoranje-alt'}], 'Category': '', 'Description': 'Windows 11 look for KDE Plasma',
        'Description[tr]': 'KDE Plasma için Windows 11 görünümü', 'Id': kimlik, 'Name': ad, 'Version': '1.0'}, 'Keywords': 'Desktop;Workspace;Appearance;Look and Feel;', 'X-Plasma-APIVersion': '2', 'X-Plasma-MainScript': 'defaults'}, indent=1, ensure_ascii=False))
    yaz(d + '/contents/defaults', f'''[kdeglobals][KDE]
widgetStyle=Breeze

[kdeglobals][General]
ColorScheme={renk}

[kdeglobals][Icons]
Theme={simge}

[plasmarc][Theme]
name=windows11

[kcminputrc][Mouse]
cursorTheme=Windows11

[kwinrc][org.kde.kdecoration2]
library=org.kde.kwin.aurorae
theme=__aurorae__svg__{cerceve}

[KSplash]
Theme={kimlik}

[ksplashrc][KSplash]
Theme={kimlik}
''')
    yaz(d + '/contents/splash/Splash.qml', SPLASH)
    os.makedirs(d + '/contents/splash/images')
    shutil.copy(core + '/simge/basla.svg', d + '/contents/splash/images/')


def hepsi(kok, core):
    plasma_temasi(kok)
    renk_semasi(kok, 'Windows11Acik', 'Windows 11', ACIK, False)
    renk_semasi(kok, 'Windows11Koyu', 'Windows 11 Dark', KOYU, True)
    aurorae(kok, 'Windows11-Acik', 'Windows 11', '#f3f3f3', '#1b1b1b', '#8a8a8a', ('#000000', .22), .06)
    aurorae(kok, 'Windows11-Koyu', 'Windows 11 Dark', '#202020', '#ffffff', '#8f8f8f', ('#6b6b6b', .75), .09)
    simgeler(kok, core)
    genel_tema(kok, core, 'windows11.acik', 'Windows 11', 'Windows11Acik', 'Windows11', 'Windows11-Acik')
    genel_tema(kok, core, 'windows11.koyu', 'Windows 11 Dark', 'Windows11Koyu', 'Windows11-Koyu', 'Windows11-Koyu')
