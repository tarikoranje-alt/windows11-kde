#!/usr/bin/env python3
"""Deneme kutusunda sahte donanım: Wi-Fi (3 ağ), Bluetooth, pil, ekran parlaklığı. Gerçek sisteme dokunmaz."""
import os, subprocess, sys, time
import dbus, dbusmock
from dbusmock.templates import networkmanager as T
sis = dbus.SystemBus()


def sablon(ad, *par):
    p = subprocess.Popen([sys.executable, '-m', 'dbusmock', '--system', '--template', ad, *par], stdout=open(f'/tmp/sahte-{ad}.log', 'w'), stderr=subprocess.STDOUT)
    return p


sablon('networkmanager'); sablon('bluez5'); sablon('upower', '-p', '{"OnBattery": true, "DaemonVersion": "1.90"}'); sablon('logind')
for ad in ('org.freedesktop.NetworkManager', 'org.bluez', 'org.freedesktop.UPower', 'org.freedesktop.login1'):
    for _ in range(50):
        if sis.name_has_owner(ad): break
        time.sleep(.1)
M = dbusmock.MOCK_IFACE
nm = dbus.Interface(sis.get_object('org.freedesktop.NetworkManager', '/org/freedesktop/NetworkManager'), M)
D, A, G = T.DeviceState, T.InfrastructureMode, T.NM80211ApSecurityFlags
w = nm.AddWiFiDevice('wlan0', 'wlan0', D.ACTIVATED)
ap = [nm.AddAccessPoint(w, f'ap{i}', ad, f'00:23:F8:7E:12:B{i}', A.NM_802_11_MODE_INFRA, 2425, 5400, guc, g)
      for i, (ad, guc, g) in enumerate((('Ev', 92, G.NM_802_11_AP_SEC_KEY_MGMT_PSK), ('Kafe', 61, 0), ('Komşu', 34, G.NM_802_11_AP_SEC_KEY_MGMT_PSK)))]
b = nm.AddWiFiConnection(w, 'ev_bag', 'Ev', 'wpa-psk')
nm.AddActiveConnection([w], b, ap[0], 'ev_etkin', T.NMActiveConnectionState.NM_ACTIVE_CONNECTION_STATE_ACTIVATED)
bz = dbus.Interface(sis.get_object('org.bluez', '/org/bluez'), 'org.bluez.Mock')
bz.AddAdapter('hci0', 'deneme')
up = dbus.Interface(sis.get_object('org.freedesktop.UPower', '/org/freedesktop/UPower'), M)
up.AddDischargingBattery('BAT0', 'Pil', 72.0, 7200)
# ekran parlaklığı (oturum veri yolunda, PowerDevil'in eski arayüzü)
ot = dbus.SessionBus()
Y, AR = '/org/kde/Solid/PowerManagement/Actions/BrightnessControl', 'org.kde.Solid.PowerManagement.Actions.BrightnessControl'
subprocess.Popen([sys.executable, '-m', 'dbusmock', 'org.kde.Solid.PowerManagement', Y, AR], stdout=open('/tmp/sahte-parlak.log', 'w'), stderr=subprocess.STDOUT)
for _ in range(50):
    if ot.name_has_owner('org.kde.Solid.PowerManagement'): break
    time.sleep(.1)
p = dbus.Interface(ot.get_object('org.kde.Solid.PowerManagement', Y), M)
p.AddMethod(AR, 'brightnessMax', '', 'i', 'ret = 100')
p.AddMethod(AR, 'brightness', '', 'i', 'ret = 60')
p.AddMethod(AR, 'setBrightnessSilent', 'i', '', '')
print('hazır', flush=True)
