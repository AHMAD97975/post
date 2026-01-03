# دليل رفع التطبيق على Hostinger

## 📁 الملفات الجاهزة للرفع

لديك الآن مجلدين جاهزين:

### 1. Frontend (مجلد `dist/`)
يحتوي على ملفات الواجهة الأمامية المبنية

### 2. Backend (مجلد `server-deploy/`)
يحتوي على ملفات السيرفر

---

## 🚀 خطوات الرفع على Hostinger

### الخيار 1: استضافة الواجهة الأمامية فقط (أبسط طريقة)

إذا كان لديك **استضافة مشتركة (Shared Hosting)**:

1. **ادخل إلى لوحة تحكم Hostinger**
2. **اذهب إلى File Manager**
3. **افتح مجلد `public_html`**
4. **احذف الملفات الموجودة** (احتفظ بنسخة احتياطية)
5. **ارفع جميع محتويات مجلد `dist/`**:
   - `index.html`
   - `assets/` (مجلد)
   - `.htaccess`

6. **تحديث API URL**:
   قبل الرفع، عدّل ملف `services/apiService.ts` ليشير إلى API خارجي أو استخدم بديل

---

### الخيار 2: استضافة كاملة (Frontend + Backend)

إذا كان لديك **VPS أو Hostinger Cloud**:

#### أ. رفع Backend:
1. اتصل بالسيرفر عبر SSH
2. أنشئ مجلد للتطبيق:
   ```bash
   mkdir -p /var/www/auto-poster-api
   cd /var/www/auto-poster-api
   ```
3. ارفع ملفات `server-deploy/`
4. ثبّت الحزم:
   ```bash
   npm install
   ```
5. أنشئ ملف `.env`:
   ```bash
   cp .env.example .env
   nano .env
   ```
6. شغّل بـ PM2:
   ```bash
   npm install -g pm2
   pm2 start index.js --name "auto-poster-api"
   pm2 save
   pm2 startup
   ```

#### ب. رفع Frontend:
1. ارفع محتويات `dist/` إلى `/var/www/html` أو `public_html`

#### ج. إعداد Nginx (إذا كان متاحاً):
```nginx
server {
    listen 80;
    server_name yourdomain.com;
    
    # Frontend
    location / {
        root /var/www/html;
        try_files $uri $uri/ /index.html;
    }
    
    # Backend API
    location /api {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

---

### الخيار 3: استخدام Hostinger Node.js Hosting

إذا كان لديك **خطة Node.js**:

1. **ادخل لوحة التحكم** → **Websites** → **Node.js**
2. **أنشئ تطبيق Node.js جديد**
3. **اختر**:
   - Node.js version: 18.x أو أحدث
   - Application root: `/server`
   - Application startup file: `index.js`
4. **ارفع ملفات `server-deploy/`** عبر File Manager
5. **اضغط "Restart"**

---

## ⚠️ ملاحظات مهمة

### 1. تحديث API URL في Frontend
قبل رفع Frontend، عدّل الرابط في `services/apiService.ts`:

```typescript
// من
const API_BASE_URL = 'http://localhost:5000/api';

// إلى
const API_BASE_URL = 'https://yourdomain.com/api';
// أو
const API_BASE_URL = 'https://api.yourdomain.com';
```

ثم أعد البناء:
```bash
npm run build
```

### 2. إضافة الدومين في CORS
عدّل `server/index.js` وأضف دومينك:
```javascript
cors({
  origin: [
    'https://yourdomain.com',
    'https://www.yourdomain.com'
  ],
  credentials: true
})
```

### 3. مفتاح API
- **لا ترفع** ملف `.env` الذي يحتوي على المفتاح
- أنشئ `.env` جديد على السيرفر بالمفتاح الصحيح

---

## 📞 هل تحتاج مساعدة؟

أخبرني:
1. ما نوع استضافة Hostinger لديك؟ (Shared / VPS / Cloud / Node.js)
2. هل لديك دومين مخصص؟
3. هل تريد استخدام قاعدة بيانات MongoDB السحابية؟

وسأساعدك بالخطوات التفصيلية!
