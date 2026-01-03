#!/bin/bash

# ===========================================
# 🚀 Auto Poster Hub - HestiaCP Setup Script
# For: ahmad-almohammad.site
# VPS: 148.230.71.158
# ===========================================

set -e

# ألوان
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}   Auto Poster Hub - HestiaCP Setup     ${NC}"
echo -e "${GREEN}=========================================${NC}"

# 1. تثبيت Node.js 22
echo -e "\n${YELLOW}[1/5] تثبيت Node.js 22...${NC}"
if ! command -v node &> /dev/null; then
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
    apt-get install -y nodejs
fi
echo "Node.js version: $(node -v)"
echo "npm version: $(npm -v)"

# 2. تثبيت PM2
echo -e "\n${YELLOW}[2/5] تثبيت PM2...${NC}"
npm install -g pm2

# 3. إنشاء مجلدات التطبيق
echo -e "\n${YELLOW}[3/5] إنشاء مجلدات التطبيق...${NC}"
mkdir -p /var/www/auto-poster-hub/frontend
mkdir -p /var/www/auto-poster-hub/backend

# 4. إعداد Nginx Reverse Proxy
echo -e "\n${YELLOW}[4/5] إعداد Nginx...${NC}"

# إنشاء ملف تكوين للـ API
cat > /etc/nginx/conf.d/auto-poster-api.conf << 'EOF'
# Upstream for Node.js Backend
upstream auto_poster_backend {
    server 127.0.0.1:5000;
    keepalive 64;
}
EOF

echo -e "\n${YELLOW}[5/5] إعداد PM2 للتشغيل التلقائي...${NC}"
pm2 startup systemd -u root --hp /root
pm2 save

echo -e "\n${GREEN}=========================================${NC}"
echo -e "${GREEN}✅ تم الإعداد الأولي بنجاح!${NC}"
echo -e "${GREEN}=========================================${NC}"

echo -e "\n${YELLOW}الخطوات التالية:${NC}"
echo "1. ارفع ملفات Frontend إلى: /var/www/auto-poster-hub/frontend"
echo "2. ارفع ملفات Backend إلى: /var/www/auto-poster-hub/backend"
echo ""
echo "بعد رفع الملفات، شغّل:"
echo "  cd /var/www/auto-poster-hub/backend && npm install"
echo "  pm2 start index.js --name auto-poster-api"
echo "  pm2 save"
