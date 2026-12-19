#!/bin/bash
set -e
C=noktafiyat-kurulum-caddy-1
docker inspect $C >/dev/null 2>&1 || { echo "HATA: caddy konteyneri bulunamadi"; exit 1; }
CF=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/etc/caddy/Caddyfile"}}{{.Source}}{{end}}{{end}}' $C)
if [ -z "$CF" ]; then D=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/etc/caddy"}}{{.Source}}{{end}}{{end}}' $C); [ -n "$D" ] && CF="$D/Caddyfile"; fi
[ -f "$CF" ] || { echo "HATA: Caddyfile bulunamadi"; docker inspect -f '{{range .Mounts}}{{.Source}} -> {{.Destination}}{{println}}{{end}}' $C; exit 1; }
NET=$(docker inspect -f '{{range $k,$v := .NetworkSettings.Networks}}{{$k}} {{end}}' $C | awk '{print $1}')
echo "Caddyfile: $CF"; echo "Ag: $NET"
# site dosyalari
cd /tmp && rm -rf kobicars-main kobicars.zip
curl -sL -o kobicars.zip https://github.com/ardagrgll/kobicars/archive/refs/heads/main.zip
unzip -oq kobicars.zip
mkdir -p /var/www/kobicars && cp -r kobicars-main/* /var/www/kobicars/ && rm -f /var/www/kobicars/*.sh
# kobicars konteyneri
docker rm -f kobicars >/dev/null 2>&1 || true
docker run -d --name kobicars --restart unless-stopped --network "$NET" -v /var/www/kobicars:/usr/share/caddy:ro caddy:2-alpine >/dev/null
echo "kobicars konteyneri calisiyor"
# Caddyfile
cp "$CF" "$CF.yedek-$(date +%s)"
BK=$(ls -t "$CF".yedek-* | head -1)
if ! grep -q "kobicar.com" "$CF"; then
printf '\n\nkobicar.com, www.kobicar.com {\n\treverse_proxy kobicars:80\n}\n' >> "$CF"
fi
if docker exec $C caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile >/dev/null 2>&1; then
  docker exec $C caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile
  echo "KOBICARS KURULDU"
else
  cat "$BK" > "$CF"; echo "HATA: ayar gecersiz, eski hali geri yuklendi. Diger siteler etkilenmedi."
fi
