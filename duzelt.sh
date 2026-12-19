#!/bin/bash
set -e
C=noktafiyat-kurulum-caddy-1
CF=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/etc/caddy/Caddyfile"}}{{.Source}}{{end}}{{end}}' $C)
if [ -z "$CF" ]; then D=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/etc/caddy"}}{{.Source}}{{end}}{{end}}' $C); CF="$D/Caddyfile"; fi
cd /tmp && rm -rf kobicars-main kobicars.zip
curl -sL -o kobicars.zip https://github.com/ardagrgll/kobicars/archive/refs/heads/main.zip
unzip -oq kobicars.zip && cp -r kobicars-main/* /var/www/kobicars/ && rm -f /var/www/kobicars/*.sh
cp "$CF" "$CF.yedek2"
sed 's/^kobicar\.com, www\.kobicar\.com {/kobicars.com, www.kobicars.com {/' "$CF.yedek2" > /tmp/cf.new && cat /tmp/cf.new > "$CF"
grep -q "^kobicars.com, www.kobicars.com {" "$CF" || printf '\n\nkobicars.com, www.kobicars.com {\n\treverse_proxy kobicars:80\n}\n' >> "$CF"
if docker exec $C caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile >/dev/null 2>&1; then
  docker exec $C caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile && echo "KOBICARS.COM DUZELTILDI"
else cat "$CF.yedek2" > "$CF"; echo "HATA: geri alindi, diger siteler etkilenmedi"; fi
