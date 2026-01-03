#!/bin/bash

# ===========================================
# 🚀 Auto Poster Hub - VPS Deployment Script
# ===========================================

# ألوان للطباعة
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}   Auto Poster Hub - VPS Setup Script   ${NC}"
echo -e "${GREEN}=========================================${NC}"

# التحقق من صلاحيات root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}يرجى تشغيل السكربت بصلاحيات root${NC}"
    echo "sudo bash setup-vps.sh"
    exit 1
fi

# متغيرات - عدّلها حسب احتياجك
DOMAIN="ahmad-almohammad.site"  # دومينك
APP_DIR="/var/www/auto-poster"
API_DIR="/var/www/auto-poster-api"

echo -e "\n${YELLOW}[1/6] تحديث النظام وتثبيت الحزم الأساسية...${NC}"
apt update && apt upgrade -y
apt install -y curl wget git nginx

echo -e "\n${YELLOW}[2/6] تثبيت Node.js 20...${NC}"
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

echo -e "\n${YELLOW}[3/6] تثبيت PM2...${NC}"
npm install -g pm2

echo -e "\n${YELLOW}[4/6] إنشاء مجلدات التطبيق...${NC}"
mkdir -p $APP_DIR
mkdir -p $API_DIR

echo -e "\n${YELLOW}[5/6] إعداد Nginx...${NC}"

# إنشاء ملف تكوين Nginx
cat > /etc/nginx/sites-available/auto-poster << 'NGINX'
server {
    listen 80;
    server_name YOUR_DOMAIN.com www.YOUR_DOMAIN.com;

    # Frontend
    root /var/www/auto-poster;
    index index.html;

    # Handle React Router
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Backend API Proxy
    location /api {
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }

    # Static assets caching
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
NGINX

# استبدال الدومين
sed -i "s/YOUR_DOMAIN.com/$DOMAIN/g" /etc/nginx/sites-available/auto-poster

# تفعيل الموقع
ln -sf /etc/nginx/sites-available/auto-poster /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# اختبار وإعادة تشغيل Nginx
nginx -t && systemctl restart nginx

echo -e "\n${YELLOW}[6/6] إعداد PM2 للتشغيل التلقائي...${NC}"
pm2 startup systemd -u root --hp /root

echo -e "\n${GREEN}=========================================${NC}"
echo -e "${GREEN}✅ تم الإعداد بنجاح!${NC}"
echo -e "${GREEN}=========================================${NC}"
echo -e "\n${YELLOW}الخطوات التالية:${NC}"
echo -e "1. ارفع ملفات Frontend إلى: ${APP_DIR}"
echo -e "2. ارفع ملفات Backend إلى: ${API_DIR}"
echo -e "3. في مجلد Backend، شغّل:"
echo -e "   cd ${API_DIR}"
echo -e "   npm install"
echo -e "   cp .env.example .env"
echo -e "   nano .env  # عدّل المتغيرات"
echo -e "   pm2 start index.js --name auto-poster-api"
echo -e "   pm2 save"
echo -e "\n4. للحصول على شهادة SSL مجانية:"
echo -e "   apt install certbot python3-certbot-nginx"
echo -e "   certbot --nginx -d ${DOMAIN} -d www.${DOMAIN}"
