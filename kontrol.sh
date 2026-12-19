#!/bin/bash
echo "=== PORT 80/443 ==="; ss -ltnp 2>/dev/null | grep -E ':(80|443) ' || echo "yok"
echo "=== NGINX ==="; command -v nginx && ls /etc/nginx 2>/dev/null || echo "nginx yok"
echo "=== CADDY ==="; command -v caddy && ls /etc/caddy 2>/dev/null || echo "caddy yok"
echo "=== APACHE ==="; command -v apache2 || echo "apache yok"
echo "=== DOCKER ==="; docker ps --format '{{.Names}} | {{.Image}} | {{.Ports}}' 2>/dev/null || echo "docker yok"
echo "=== PM2 ==="; pm2 ls 2>/dev/null | head -20 || echo "pm2 yok"
