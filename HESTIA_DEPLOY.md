# 🚀 دليل النشر على HestiaCP

**الدومين:** ahmad-almohammad.site و kuwick.site  
**السيرفر:** 148.230.71.158

## الخطوة 1: الاتصال بالسيرفر

```bash
ssh root@148.230.71.158
```

---

## الخطوة 2: تثبيت Node.js و PM2

```bash
# تثبيت Node.js 22
ssh root@148.230.71.158

# تثبيت Node.js
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y nodejs
npm install -g pm2

# إنشاء المجلدات
mkdir -p /var/www/auto-poster-hub/frontend
mkdir -p /var/www/auto-poster-hub/backend
# التحقق
node -v
npm -v

# تثبيت PM2
npm install -g pm2
```

---

## الخطوة 3: إنشاء مجلدات التطبيق

```bash
mkdir -p /var/www/auto-poster-hub/frontend
mkdir -p /var/www/auto-poster-hub/backend
```

---

## الخطوة 4: رفع الملفات

### الخيار أ: من جهازك عبر SCP
```bash
# من PowerShell على جهازك (ليس السيرفر)
scp frontend-deploy.zip root@148.230.71.158:/var/www/auto-poster-hub/
scp backend-deploy.zip root@148.230.71.158:/var/www/auto-poster-hub/
```

### الخيار ج: مسار KUWICK عبر SCP

```powershell
# من جهازك (PowerShell) في مجلد يحتوي backend و frontend
zip -r myproject.zip backend frontend
scp myproject.zip root@IP_VPS:/home/web/KUWICK.SITE/public_html/
```

ثم على السيرفر:

```bash
ssh root@IP_VPS
cd /home/web/KUWICK.SITE/public_html/
unzip myproject.zip
# الناتج:
# /home/web/KUWICK.SITE/public_html/backend
# /home/web/KUWICK.SITE/public_html/frontend
```

### الخيار ب: من HestiaCP File Manager
1. ادخل HestiaCP
2. Files → File Manager
3. اذهب إلى `/var/www/auto-poster-hub/`
4. ارفع الملفات ZIP وفك ضغطها

---

## الخطوة 5: فك الضغط وتثبيت (على السيرفر)

```bash
cd /var/www/auto-poster-hub

# Frontend
cd frontend
unzip ../frontend-deploy.zip
cd ..

# Backend
cd backend
unzip ../backend-deploy.zip
npm install

# إنشاء ملف البيئة
cat > .env << 'EOF'
PORT=5000
DB_TYPE=local
JWT_SECRET=your-super-secret-jwt-key-change-this-123456
NODE_ENV=production
EOF

### إعدادات البيئة لمسار KUWICK

```bash
# Backend
cat > /home/web/KUWICK.SITE/public_html/backend/.env << 'EOF'
DB_TYPE=local
PORT=5000
EOF

# Frontend (Vite يضع البناء في dist وليس build)
cat > /home/web/KUWICK.SITE/public_html/.env.production << 'EOF'
VITE_API_URL=https://kuwick.site/api
EOF
```
```

---

## الخطوة 6: تشغيل Backend مع PM2

```bash
cd /var/www/auto-poster-hub/backend
pm2 start index.js --name auto-poster-api
pm2 save
pm2 startup
```

### تشغيل Backend لمسار KUWICK

```bash
cd /home/web/KUWICK.SITE/public_html/backend
npm install
pm2 start index.js --name kuwik-backend
pm2 save
pm2 startup
```

### أوامر PM2 مفيدة:
```bash
pm2 status              # حالة التطبيقات
pm2 logs auto-poster-api  # سجلات التطبيق
pm2 restart auto-poster-api  # إعادة تشغيل
pm2 stop auto-poster-api     # إيقاف
```

---

## الخطوة 7: إعداد HestiaCP للدومين

### 7.1 إنشاء موقع في HestiaCP:
1. ادخل HestiaCP: https://148.230.71.158:8083
2. **WEB** → **Add Web Domain**
3. Domain: `ahmad-almohammad.site`
4. ✅ Enable SSL (Let's Encrypt)

### 7.2 إعداد Nginx Proxy:
1. اذهب إلى **WEB** → اضغط على `ahmad-almohammad.site`
2. **Advanced Options** → **Proxy Template** → اختر `Node.js` أو `default`
3. أو عدّل يدوياً:

```bash
nano /home/admin/conf/web/ahmad-almohammad.site/nginx.conf
```

أضف هذا المحتوى:

```nginx
server {
    listen 80;
    server_name ahmad-almohammad.site www.ahmad-almohammad.site;
    
    # Frontend - ملفات React
    root /var/www/auto-poster-hub/frontend;
    index index.html;
    
    # React Router - SPA
    location / {
        try_files $uri $uri/ /index.html;
    }
    
    # API Proxy to Node.js
    location /api {
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # Static files caching
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}

### قالب Nginx مخصص لدومين KUWICK
> ملاحظة: ناتج بناء Vite يكون في `dist`، لذا سننسخ محتوى `dist` إلى `public_html` أو نضبط الجذر ليشير إلى `dist` مباشرة.

```nginx
server {
    listen 80;
    server_name kuwick.site www.kuwick.site;

    # خيار 1: الخدمة من public_html بعد نسخ محتوى dist
    root /home/web/KUWICK.SITE/public_html;
    index index.html;

    client_max_body_size 50M;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api {
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    error_page 404 /index.html;
}
```

### نشر React لمسار KUWICK بأمان

```bash
cd /home/web/KUWICK.SITE/public_html/frontend
npm install
npm run build
# نسخ محتوى dist إلى public_html دون حذف backend
rsync -a /home/web/KUWICK.SITE/public_html/frontend/dist/ /home/web/KUWICK.SITE/public_html/
```
```

### 7.3 إعادة تشغيل Nginx:
```bash
nginx -t
systemctl restart nginx
```

---

## الخطوة 8: شهادة SSL (Let's Encrypt)

من HestiaCP:
1. WEB → ahmad-almohammad.site → Edit
2. ✅ SSL Support
3. ✅ Let's Encrypt

أو من سطر الأوامر:
```bash
certbot --nginx -d ahmad-almohammad.site -d www.ahmad-almohammad.site
```

---

## ✅ اختبار التطبيق

```bash
# اختبار Backend
curl http://localhost:5000/api/health

# اختبار من الخارج
curl https://ahmad-almohammad.site/api/health
```

---

## 🔧 استكشاف الأخطاء

### Backend لا يعمل:
```bash
pm2 logs auto-poster-api
pm2 restart auto-poster-api
```

### مشكلة في Nginx:
```bash
nginx -t
tail -f /var/log/nginx/error.log
```

### مشكلة في الصلاحيات:
```bash
chown -R www-data:www-data /var/www/auto-poster-hub
chmod -R 755 /var/www/auto-poster-hub
```

---

## 📞 ملخص الروابط

| الخدمة | الرابط |
|--------|--------|
| الموقع | https://ahmad-almohammad.site |
| API | https://ahmad-almohammad.site/api |
| HestiaCP | https://148.230.71.158:8083 |

### 📎 روابط KUWICK
| الخدمة | الرابط |
|--------|--------|
| الموقع | https://kuwick.site |
| API | https://kuwick.site/api |
