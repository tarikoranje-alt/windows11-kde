#!/usr/bin/env python3
"""İndirilip çift tıklanan kurulumu yapar (python3 -I kurulum/paket.py):
dist/Windows11-KDE.AppImage   baslat.sh + sıkıştırılmış bütün dosyalar, tek başına kurar
dist/Windows11-KDE.zip        aynı dosya zip içinde: tarayıcı inen dosyanın çalıştırma iznini sildiği için"""
import gzip, io, os, tarfile, zipfile

K = os.path.realpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
AD = 'Windows11-KDE'        # ikisi aynı ad: Dolphin zip'i açınca klasör değil dosyanın kendisi çıkar
os.makedirs(f'{K}/dist', exist_ok=True)


def sade(b):
    """yapanın adı, saati pakete girmesin; aynı kaynaktan hep aynı dosya çıksın"""
    if '__pycache__' in b.name:
        return None
    b.uid = b.gid = 0
    b.uname = b.gname = ''
    b.mtime = 1767225600
    b.mode = 0o755 if b.isdir() or b.mode & 0o100 else 0o644
    return b


ham = io.BytesIO()
with tarfile.open(fileobj=ham, mode='w') as t:
    for x in ('install.sh', 'kaldir.sh', 'gorunum.sh', 'ortak.sh', 'kisayol.sh', 'uygulama.sh', 'duzen.js', 'kurulum/is.sh', 'paket'):
        t.add(f'{K}/{x}', x, filter=sade)
tek = open(f'{K}/kurulum/baslat.sh', 'rb').read() + b'__YUK__\n' + gzip.compress(ham.getvalue(), 9, mtime=0)
yol = f'{K}/dist/{AD}.AppImage'
with open(yol, 'wb') as f:
    f.write(tek)
os.chmod(yol, 0o755)

b = zipfile.ZipInfo(f'{AD}.AppImage', (2026, 1, 1, 0, 0, 0))
b.create_system, b.external_attr = 3, 0o100755 << 16      # çalıştırma izni zip'te kalır
with zipfile.ZipFile(f'{K}/dist/{AD}.zip', 'w') as z:
    z.writestr(b, tek)
print(f'{AD}: {len(tek) / 1e6:.1f} MB')
