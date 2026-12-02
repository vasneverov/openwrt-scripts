#!/bin/sh
# Forkop из офлайн-склада на GitHub raw (фид OpenWrt и API GitHub не нужны).
set -u
B="https://raw.githubusercontent.com/vasneverov/openwrt-scripts/fkstage/fk"
echo "[*] склад: $B"

free=$(df -k / | awk 'NR==2{print $4}')
echo "[*] свободно КБ: $free"
[ "$free" -lt 12000 ] && { echo "[!] МАЛО МЕСТА (нужно ~12 МБ)"; exit 1; }

cd /tmp || exit 1
for f in forkop-h02.tar.gz sing-box-tiny-a53.tar.gz luci-app-forkop-apk.tar.gz luci-i18n-forkop-ru-apk.tar.gz; do
  echo "[*] $f"
  wget -q -O "/tmp/$f" "$B/$f" || { echo "[!] не скачался $f"; exit 1; }
done

echo "[*] распаковка"
for f in forkop-h02.tar.gz sing-box-tiny-a53.tar.gz luci-app-forkop-apk.tar.gz luci-i18n-forkop-ru-apk.tar.gz; do
  tar xzf "/tmp/$f" -C / || { echo "[!] ошибка распаковки $f"; exit 1; }
done

chmod +x /usr/bin/forkop /usr/bin/sing-box /etc/init.d/forkop 2>/dev/null
/etc/init.d/forkop enable 2>/dev/null

echo "[*] проверка"
/usr/bin/sing-box version 2>&1 | head -1
ls -l /usr/bin/forkop /usr/bin/sing-box | awk '{print $5, $9}'
echo "[*] готово"
