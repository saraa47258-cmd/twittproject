# تشغيل Nitter - دليل سريع

## ⚠️ المتطلبات الأساسية

لتشغيل Nitter، تحتاج إلى أحد الخيارات التالية:

### الخيار 1: Docker (الأسهل والأسرع) ⭐

#### خطوات التثبيت:

1. **تثبيت Docker Desktop**
   - تحميل من: https://www.docker.com/products/docker-desktop
   - تثبيت التطبيق
   - إعادة تشغيل الكمبيوتر
   - تشغيل Docker Desktop

2. **تشغيل Nitter**
   ```powershell
   # في مجلد المشروع
   docker-compose up -d
   ```

3. **الوصول للتطبيق**
   - افتح المتصفح على: http://localhost:8080

---

### الخيار 2: التثبيت المحلي

#### المتطلبات:
- **Nim** (2.0.0+): https://nim-lang.org/install.html
- **Redis**: https://redis.io/download
- **libsass**: `choco install libsass` (على Windows)

#### خطوات البناء:
```powershell
# بناء المشروع
nimble build -d:danger --mm:refc

# توليد CSS
nimble scss

# معالجة Markdown
nimble md

# تشغيل Redis (في نافذة منفصلة)
redis-server

# تشغيل Nitter
.\nitter.exe
```

---

## 📝 إعداد الملفات

### 1. ملف التكوين (nitter.conf)
✅ تم إنشاؤه تلقائياً من `nitter.example.conf`

### 2. ملف الجلسات (sessions.jsonl)
✅ تم إنشاء ملف فارغ

⚠️ **مهم جداً**: يجب إضافة جلسات مصادقة للعمل!

#### كيفية إنشاء الجلسات:

**الطريقة 1: استخدام الأداة المدمجة**
```powershell
# تثبيت المتطلبات
pip install -r tools/requirements.txt

# إنشاء جلسة
python tools/create_session_browser.py
```

**الطريقة 2: يدوياً**
1. افتح Twitter في المتصفح
2. اضغط F12 (Developer Tools)
3. اذهب إلى: Application > Cookies > https://twitter.com
4. انسخ قيم:
   - `auth_token`
   - `ct0`
5. أضفها إلى `sessions.jsonl` بالصيغة:
   ```
   {"authToken":"YOUR_AUTH_TOKEN","ct0":"YOUR_CT0_TOKEN"}
   ```

---

## 🚀 التشغيل السريع

### باستخدام Docker:
```powershell
# تشغيل
docker-compose up -d

# رؤية السجلات
docker-compose logs -f

# إيقاف
docker-compose down
```

### محلياً:
```powershell
# في نافذة 1: تشغيل Redis
redis-server

# في نافذة 2: تشغيل Nitter
.\nitter.exe
```

---

## 🌐 الوصول للتطبيق

بعد التشغيل الناجح:
- **الرابط**: http://localhost:8080
- **مثال**: http://localhost:8080/Jack

---

## ❗ مشاكل شائعة

### "No sessions available"
**الحل**: أضف جلسات مصادقة إلى `sessions.jsonl`

### "Cannot connect to Redis"
**الحل**: 
- تأكد من تشغيل Redis
- تحقق من `redisHost` في `nitter.conf` (يجب أن يكون `nitter-redis` لـ Docker)

### Docker غير موجود
**الحل**: 
- قم بتثبيت Docker Desktop
- أو استخدم التثبيت المحلي

---

## 📚 ملفات مهمة

- `nitter.conf` - ملف التكوين
- `sessions.jsonl` - جلسات المصادقة
- `docker-compose.yml` - إعدادات Docker
- `تعليمات_التشغيل.md` - دليل مفصل
- `تحليل_المشروع.md` - تحليل المشروع

---

## 💡 نصائح

1. **ابدأ بـ Docker** - أسهل طريقة
2. **أضف جلسات متعددة** - لتجنب Rate Limiting
3. **استخدم HTTPS** - في الإنتاج
4. **راقب السجلات** - لمعرفة المشاكل

---

## 📞 المساعدة

- الويكي: https://github.com/zedeus/nitter/wiki
- Issues: https://github.com/zedeus/nitter/issues
- Matrix: https://matrix.to/#/#nitter:matrix.org


