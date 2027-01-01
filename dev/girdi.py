#!/usr/bin/env python3
"""KWin'in sahte girdi arayüzüyle (org_kde_kwin_fake_input) fare ve klavye. Wayland'i doğrudan konuşur, kitaplık istemez.
girdi.py tik X Y [sol|sag|orta] | cift X Y | git X Y | surukle X Y X2 Y2 [X3 Y3…] | teker X Y MIKTAR | tus KOD[+KOD...] ... | yaz METIN"""
import os, socket, struct, sys, time

s = socket.socket(socket.AF_UNIX)
s.connect(os.path.join(os.environ['XDG_RUNTIME_DIR'], os.environ.get('WAYLAND_DISPLAY', 'wayland-0')))
f = lambda v: struct.pack('<i', int(v * 256))
u = lambda v: struct.pack('<I', v)


def dize(t):
    b = t.encode() + b'\0'
    return u(len(b)) + b + b'\0' * (-len(b) % 4)


def yolla(nesne, is_, veri=b''):
    s.sendall(struct.pack('<IHH', nesne, is_, 8 + len(veri)) + veri)


def oku(bitis):
    tampon, son = b'', {}
    while True:
        tampon += s.recv(65536)
        while len(tampon) >= 8:
            n, op, boy = struct.unpack('<IHH', tampon[:8])
            if len(tampon) < boy:
                break
            v, tampon = tampon[8:boy], tampon[boy:]
            if n == 2 and op == 0:
                ad, uz = struct.unpack('<II', v[:8])
                son[v[8:8 + uz - 1].decode()] = (ad, struct.unpack('<I', v[-4:])[0])
            if n == 1 and op == 0:
                sys.exit(f'wayland hatası: {v}')
            if n == bitis:
                return son


yolla(1, 1, u(2))                       # wl_display.get_registry → 2
yolla(1, 0, u(3))                       # sync → 3
ad, surum = oku(3)['org_kde_kwin_fake_input']
yolla(2, 0, u(ad) + dize('org_kde_kwin_fake_input') + u(min(surum, 4)) + u(4))
yolla(4, 0, dize('deneme') + dize('deneme'))
DUGME = {'sol': 0x110, 'sag': 0x111, 'orta': 0x112}
git = lambda x, y: (yolla(4, 9, f(float(x)) + f(float(y))), time.sleep(.05))
bas = lambda d, v: (yolla(4, 2, u(DUGME[d]) + u(v)), time.sleep(.04))
TUS = dict(zip('1234567890-=', range(2, 14))) | dict(zip('qwertyuiop[]', range(16, 28))) | dict(zip("asdfghjkl;'", range(30, 41))) | \
    dict(zip('zxcvbnm,./', range(44, 54))) | {' ': 57, 'esc': 1, 'enter': 28, 'tab': 15, 'sil': 14, 'super': 125, 'ctrl': 29, 'shift': 42, 'alt': 56,
    'asagi': 108, 'yukari': 103, 'sol': 105, 'sag': 106, 'f4': 62, 'del': 111, 'home': 102, 'pause': 119, 'space': 57, 'virgul': 51}


def tus(k):
    kod = [TUS[x] for x in k.split('+')] if len(k) > 1 else [TUS[k]]
    for c in kod:
        yolla(4, 10, u(c) + u(1)); time.sleep(.02)
    for c in reversed(kod):
        yolla(4, 10, u(c) + u(0)); time.sleep(.02)


k, *a = sys.argv[1:]
if k == 'git':
    git(*a)
elif k in ('tik', 'cift'):
    d = a[2] if len(a) > 2 else 'sol'
    git(float(a[0]) - 1, a[1]); git(*a[:2])
    for _ in range(2 if k == 'cift' else 1):
        bas(d, 1); bas(d, 0)
elif k == 'surukle':
    n = [(float(a[i]), float(a[i + 1])) for i in range(0, len(a), 2)]
    git(*n[0]); bas('sol', 1)
    for (x, y), (x2, y2) in zip(n, n[1:]):
        for i in range(1, 16):
            git(x + (x2 - x) * i / 15, y + (y2 - y) * i / 15)
        time.sleep(.15 if len(n) > 2 else 0)
    bas('sol', 0)
elif k == 'teker':
    git(*a[:2]); yolla(4, 3, u(0) + f(float(a[2])))
elif k == 'tus':
    [tus(x) for x in a]
elif k == 'yaz':
    [tus(x) for x in a[0].lower()]
yolla(1, 0, u(5)); oku(5)
