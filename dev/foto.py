#!/usr/bin/env python3
"""KWin'den ekran görüntüsü → foto.py DOSYA.png  (Plasma 5.27 ve 6)"""
import os, struct, sys, threading
from gi.repository import Gio, GLib
from PIL import Image

b = Gio.bus_get_sync(Gio.BusType.SESSION)
o, y = os.pipe()
veri = bytearray()


def topla():
    while p := os.read(o, 1 << 20):
        veri.extend(p)


t = threading.Thread(target=topla)
t.start()
l = Gio.UnixFDList.new()
i = l.append(y)
os.close(y)
try:
    r, _ = b.call_with_unix_fd_list_sync('org.kde.KWin', '/org/kde/KWin/ScreenShot2', 'org.kde.KWin.ScreenShot2', 'CaptureWorkspace',
                                         GLib.Variant('(a{sv}h)', ({'include-cursor': GLib.Variant('b', False)}, i)), None, 0, 8000, l, None)
finally:
    l = None
    import gc; gc.collect()
m = r.unpack()[0]
t.join(6)
Image.frombuffer('RGBA', (m['width'], m['height']), bytes(veri), 'raw', 'RGBA' if m.get('format') in (16, 17, 18) else 'BGRA', m['stride'], 1).convert('RGB').save(sys.argv[1])
