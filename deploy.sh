#!/bin/bash
set -e
apt install -y unzip >/dev/null 2>&1 || true
cd /tmp && rm -rf kobicars-main kobicars.zip
curl -sL -o kobicars.zip https://github.com/ardagrgll/kobicars/archive/refs/heads/main.zip
unzip -oq kobicars.zip
mkdir -p /var/www/kobicars
cp -r kobicars-main/* /var/www/kobicars/
rm -f /var/www/kobicars/deploy.sh
cat > /etc/nginx/sites-available/kobicars <<'NG'
server {
    listen 80;
    server_name kobicar.com www.kobicar.com;
    root /var/www/kobicars;
    index index.html;
}
NG
ln -sf /etc/nginx/sites-available/kobicars /etc/nginx/sites-enabled/
nginx -t && systemctl reload nginx && echo "KOBICARS KURULDU"
