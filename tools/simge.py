"""Panel içi küçük çizgi simgeler (16 px, tek renk; rengi QML verir)"""
import math, os
C = 'fill="none" stroke="#000" stroke-width="1.15" stroke-linecap="round" stroke-linejoin="round"'
F = 'fill="#000"'
S = {
    'ara': f'<circle cx="6.8" cy="6.8" r="4.6" {C}/><path d="M10.2 10.2L14 14" {C}/>',
    'arti': f'<path d="M8 2.500v11M2.500 8h11" {C}/>',
    'geri-sil': f'<path d="M5.500 3.500h8a1 1 0 0 1 1 1v7a1 1 0 0 1-1 1h-8L1.500 8zM7.500 6l4 4M11.500 6l-4 4" {C}/>',
    'tik': f'<path d="M2.500 8.500l3.500 3.500 7.500-8" fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>',
    'yukari': f'<path d="M8 13.500v-11M3.500 7L8 2.500 12.500 7" {C}/>',
    'asagi': f'<path d="M8 2.500v11M3.500 9L8 13.500 12.500 9" {C}/>',
    'ok-sag': f'<path d="M5 2l6 6-6 6" fill="none" stroke="#000" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/>',
    'ucgen': f'<path d="M8 3.500L14 12.500H2z" {F} stroke="#000" stroke-linejoin="round"/>',
    'ac': f'<path d="M6.500 3H4A1.500 1.500 0 0 0 2.500 4.500v7.500A1.500 1.500 0 0 0 4 13.500h7.500A1.500 1.500 0 0 0 13 12V9.500M9 2.500h4.500V7M13.300 2.700L7.500 8.500" {C}/>',
    'kisi': f'<circle cx="8" cy="5" r="3" {C}/><path d="M2.500 14c.3-3 2.500-4.500 5.500-4.500s5.200 1.500 5.500 4.500" {C}/>',
    'guc': f'<path d="M8 1.700v6M4.600 3.700a5.700 5.700 0 1 0 6.800 0" {C}/>',
    'kilit': f'<rect x="3" y="7" width="10" height="7" rx="1.500" {C}/><path d="M5.300 7V4.700a2.700 2.700 0 0 1 5.400 0V7" {C}/>',
    'uyku': f'<path d="M13.500 9.800A6 6 0 1 1 6.200 2.500a5 5 0 0 0 7.300 7.300z" {C}/>',
    'yeniden': f'<path d="M13.300 8a5.300 5.300 0 1 1-1.700-3.900M12 1.500v2.900H9.100" {C}/>',
    'cikis': f'<path d="M9.500 2.500H4A1.500 1.500 0 0 0 2.500 4v8A1.500 1.500 0 0 0 4 13.500h5.500M7 8h7M11.300 5.200L14 8l-2.700 2.800" {C}/>',
    'igne': f'<path d="M9.800 1.900l4.300 4.300-1.500.5-2.300 2.300-.4 3.100-6-6 3.100-.4 2.300-2.300zM6.800 9.200L2 14" {C}/>',
    'cop': f'<path d="M2.500 4h11M6 4V2.800a.8.8 0 0 1 .8-.8h2.400a.8.8 0 0 1 .8.8V4M3.800 4l.7 8.700a1.300 1.300 0 0 0 1.300 1.300h4.400a1.300 1.300 0 0 0 1.300-1.300L12.200 4M6.700 6.800v4.400M9.300 6.800v4.400" {C}/>',
    'ayar': None,
    'parlaklik': f'<circle cx="8" cy="8" r="2.900" {C}/><path d="M8 1.200v1.400M8 13.400v1.400M1.200 8h1.400M13.400 8h1.400M3.200 3.200l1 1M11.800 11.800l1 1M12.800 3.200l-1 1M4.200 11.800l-1 1" {C}/>',
    'kapat': f'<path d="M3.500 3.500l9 9M12.500 3.500l-9 9" {C}/>',
    'zil': f'<path d="M8 1.700a4.300 4.300 0 0 0-4.300 4.300v3L2.500 11.700h11L12.300 9V6A4.300 4.300 0 0 0 8 1.700zM6.300 13.400a1.800 1.800 0 0 0 3.400 0" {C}/>',
    'zil-sus': f'<path d="M8 1.700a4.300 4.300 0 0 0-4.300 4.300v3L2.500 11.700h6M12.300 8V6A4.300 4.300 0 0 0 8 1.700M6.300 13.400a1.800 1.800 0 0 0 2.400.9M10.500 9.800h3.500l-3.500 4H14" {C}/>',
    'rahatsiz': f'<path d="M8 1.700a4.300 4.300 0 0 0-4.300 4.300v3L2.500 11.700h6M12.300 8V6A4.300 4.300 0 0 0 8 1.700M10.500 9.800h3.500l-3.500 4H14" {C}/>',
    'bluetooth': f'<path d="M4.300 5L11.500 11 8 14V2l3.500 3-7.200 6" {C}/>',
    'ucak': f'<path d="M8 1.500c.8 0 1.200.8 1.200 1.800v3l5 3v1.500l-5-1.500v3l1.500 1.200v1L8 13.800l-2.700.7v-1l1.500-1.200v-3l-5 1.500V9.300l5-3v-3c0-1 .4-1.800 1.200-1.800z" {C}/>',
    'gece': f'<circle cx="8" cy="8" r="2.700" {C}/><path d="M8 1.300v1.500M8 13.200v1.500M1.300 8h1.500M3.300 3.300l1.100 1.100M4.400 11.600l-1.100 1.100" {C}/><path d="M8 5.300a2.700 2.700 0 0 1 0 5.400z" {F}/>',
    'karanlik': f'<circle cx="8" cy="8" r="6" {C}/><path d="M8 2a6 6 0 0 1 0 12z" {F}/>',
    'kablo': f'<rect x="2" y="2.500" width="12" height="8.500" rx="1.200" {C}/><path d="M8 11v2.500M5 13.500h6" {C}/>',
    'ag-yok': f'<circle cx="8" cy="8" r="6" {C}/><path d="M2 8h12M8 2c-4 4-4 8 0 12M8 2c4 4 4 8 0 12" {C}/><circle cx="12.300" cy="12.300" r="3.700" fill="#000"/>',
}
hop = 'M2 6h2.300L8 2.800v10.400L4.300 10H2z'
S['ses0'] = f'<path d="{hop}" {C}/><path d="M10.800 6.200l3.500 3.600M14.300 6.200l-3.500 3.600" {C}/>'
for n in (1, 2, 3):
    S[f'ses{n}'] = f'<path d="{hop}" {C}/>' + ''.join(f'<path d="{y}" {C} stroke-opacity="{1 if i < n else .35}"/>' for i, y in enumerate(('M10 6.300a2.500 2.500 0 0 1 0 3.400', 'M11.600 4.700a4.700 4.700 0 0 1 0 6.600', 'M13.100 3.200a6.800 6.800 0 0 1 0 9.600')))
# Wi-Fi: içten dışa üç yay + nokta
for n in (1, 2, 3, 4):
    g = f'<circle cx="8" cy="12.500" r="1.200" {F}/>'
    for i, r in enumerate((3.6, 6.8, 10.0)):
        d = r * math.sin(math.radians(45))
        g += f'<path d="M{8 - d:.2f} {12.6 - d:.2f}A{r} {r} 0 0 1 {8 + d:.2f} {12.6 - d:.2f}" {C} stroke-opacity="{1 if i < n - 1 else .3}"/>'
    S[f'wifi{n}'] = g
for n in range(11):
    for f in ('', 'f'):
        g = f'<rect x="1" y="4.500" width="12" height="7.500" rx="1.800" {C}/><path d="M14.700 7v2.500" {C}/>'
        g += f'<rect x="2.500" y="6" width="{max(.8, 9 * n / 10):.2f}" height="4.500" rx=".7" {F}/>'
        if f:
            g = f'<path d="M4.500 4.500H2.800A1.800 1.800 0 0 0 1 6.300v3.900A1.800 1.800 0 0 0 2.800 12h8.400A1.800 1.800 0 0 0 13 10.200V6.300A1.800 1.800 0 0 0 11.200 4.500H10M14.700 7v2.500" {C}/><rect x="2.500" y="8" width="{max(.8, 9 * n / 10):.2f}" height="2.500" rx=".7" {F}/><path d="M7.700 1L5 5.300h2.100L6.300 8.300 9.300 4H7.200z" {F}/>'
        S[f'pil{n}{f}'] = g
p = []
for i in range(8):                       # dişli
    for a, r in ((-11, 6.4), (11, 6.4), (15, 5.0), (30, 5.0)):
        t = math.radians(i * 45 + a)
        p.append(f'{8 + r * math.sin(t):.2f} {8 - r * math.cos(t):.2f}')
S['ayar'] = f'<path d="M{"L".join(p)}z" {C}/><circle cx="8" cy="8" r="2.100" {C}/>'


def hepsi(d):
    os.makedirs(d, exist_ok=True)
    for ad, g in S.items():
        with open(f'{d}/{ad}.svg', 'w') as f:
            f.write(f'<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16">{g}</svg>')
