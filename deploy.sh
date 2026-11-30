#!/usr/bin/env bash
set -e

APP_DIR="/var/www/resource-depot"
SUDO=""
SUDO_E=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
  SUDO_E="sudo -E"
fi

echo "=== [1/5] 更新软件源并安装基础工具 (curl, nginx) ==="
$SUDO apt-get update -y
$SUDO apt-get install -y curl nginx

echo "=== [2/5] 检查并安装 Node.js 20 LTS ==="
if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | $SUDO_E bash -
  $SUDO apt-get install -y nodejs
fi
node -v
npm -v

echo "=== [3/5] 安装 PM2 与后端生产依赖 ==="
if ! command -v pm2 >/dev/null 2>&1; then
  $SUDO npm install -g pm2
fi

cd "$APP_DIR/server"
npm install --omit=dev
$SUDO chown -R "$(id -u):$(id -g)" "$APP_DIR"
mkdir -p "$APP_DIR/server/data" "$APP_DIR/server/uploads"

echo "=== [4/5] 启动后端服务 (PM2) ==="
pm2 delete resource-depot >/dev/null 2>&1 || true
pm2 start index.js --name resource-depot
pm2 save

echo "=== [5/5] 配置 Nginx 反向代理与 Gzip ==="
$SUDO tee /etc/nginx/sites-available/resource-depot >/dev/null <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    client_max_body_size 20M;

    gzip on;
    gzip_min_length 1024;
    gzip_comp_level 5;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml text/javascript image/svg+xml;

    root /var/www/resource-depot/frontend/dist;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:3001;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /uploads/ {
        proxy_pass http://127.0.0.1:3001;
        proxy_set_header Host $host;
    }
}
EOF

$SUDO rm -f /etc/nginx/sites-enabled/default
$SUDO ln -sf /etc/nginx/sites-available/resource-depot /etc/nginx/sites-enabled/resource-depot
$SUDO nginx -t
$SUDO systemctl enable nginx
$SUDO systemctl restart nginx

echo "=== 部署完成！访问地址: http://182.61.46.247 ==="
