# نشر Nitter على Firebase App Hosting

## 📋 نظرة عامة

**Firebase App Hosting** هو خدمة جديدة من Google مصممة لتطبيقات Backend الديناميكية، لكن...

### ⚠️ القيود الحالية:

1. **لا يدعم Docker Containers مباشرة**
   - Firebase App Hosting مصمم لأطر عمل محددة (Next.js, Angular)
   - يعتمد على Cloud Run تحت الغطاء
   - لكن واجهته مصممة لـ Node.js/Next.js بشكل أساسي

2. **Nitter مكتوب بـ Nim**
   - Nitter ليس تطبيق Node.js
   - يحتاج Docker container للعمل
   - Firebase App Hosting لا يدعم Docker مباشرة

---

## ✅ الحل البديل: استخدام Google Cloud Run مباشرة

بما أن Firebase App Hosting يعتمد على Cloud Run، يمكنك استخدام **Cloud Run مباشرة** - نفس البنية التحتية!

### الخطوات:

#### 1. تثبيت Google Cloud SDK

```powershell
# تحميل من: https://cloud.google.com/sdk/docs/install
# أو استخدام Chocolatey
choco install gcloudsdk
```

#### 2. تسجيل الدخول وإعداد المشروع

```powershell
# تسجيل الدخول
gcloud auth login

# إنشاء مشروع جديد (أو استخدام موجود)
gcloud projects create nitter-project --name="Nitter Project"

# تحديد المشروع
gcloud config set project nitter-project

# تفعيل APIs المطلوبة
gcloud services enable cloudbuild.googleapis.com
gcloud services enable run.googleapis.com
gcloud services enable redis.googleapis.com
```

#### 3. بناء ورفع Docker Image

```powershell
# بناء الصورة
docker build -t gcr.io/nitter-project/nitter:latest .

# تفعيل Container Registry
gcloud auth configure-docker

# رفع الصورة
docker push gcr.io/nitter-project/nitter:latest
```

#### 4. نشر على Cloud Run

```powershell
# نشر Nitter
gcloud run deploy nitter \
  --image gcr.io/nitter-project/nitter:latest \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --port 8080 \
  --memory 512Mi \
  --cpu 1 \
  --min-instances 0 \
  --max-instances 10 \
  --set-env-vars "REDIS_HOST=YOUR_REDIS_HOST"
```

#### 5. إعداد Redis (Memorystore)

```powershell
# إنشاء Redis instance
gcloud redis instances create nitter-redis \
  --size=1 \
  --region=us-central1 \
  --tier=basic

# الحصول على عنوان Redis
gcloud redis instances describe nitter-redis --region=us-central1
```

#### 6. ربط Redis بـ Nitter

```powershell
# تحديث Cloud Run service مع Redis host
gcloud run services update nitter \
  --set-env-vars "REDIS_HOST=YOUR_REDIS_IP" \
  --region us-central1
```

---

## 🔄 استخدام Cloud Build (أتمتة)

### إنشاء `cloudbuild.yaml`:

```yaml
steps:
  # بناء Docker image
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '-t', 'gcr.io/$PROJECT_ID/nitter:$SHORT_SHA', '.']
  
  # رفع الصورة
  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'gcr.io/$PROJECT_ID/nitter:$SHORT_SHA']
  
  # نشر على Cloud Run
  - name: 'gcr.io/google.com/cloudsdktool/cloud-sdk'
    entrypoint: gcloud
    args:
      - 'run'
      - 'deploy'
      - 'nitter'
      - '--image'
      - 'gcr.io/$PROJECT_ID/nitter:$SHORT_SHA'
      - '--region'
      - 'us-central1'
      - '--platform'
      - 'managed'

images:
  - 'gcr.io/$PROJECT_ID/nitter:$SHORT_SHA'
```

### تفعيل Cloud Build:

```powershell
# ربط GitHub repository
gcloud builds triggers create github \
  --repo-name=YOUR_REPO \
  --repo-owner=YOUR_USERNAME \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml
```

---

## 📝 إعداد الملفات

### 1. تعديل `nitter.conf`:

```conf
[Server]
hostname = "nitter-XXXXX.run.app"  # Cloud Run URL
port = 8080
https = true
address = "0.0.0.0"

[Cache]
redisHost = "YOUR_REDIS_IP"  # من Memorystore
redisPort = 6379
```

### 2. إنشاء `.gcloudignore`:

```
.git
.gitignore
*.md
.env
sessions.jsonl
archived_tweets/
```

---

## 💰 التكلفة

- **Cloud Run**: 
  - مجاني: 2 مليون طلب/شهر
  - بعد ذلك: $0.40 لكل مليون طلب
  - الذاكرة: $0.0000025/GB-second

- **Memorystore (Redis)**:
  - Basic tier: ~$30/شهر
  - Standard tier: ~$55/شهر

**التكلفة الإجمالية**: ~$30-60/شهر

---

## 🆚 مقارنة مع Firebase App Hosting

| الميزة | Firebase App Hosting | Cloud Run |
|--------|---------------------|-----------|
| دعم Docker | ❌ لا | ✅ نعم |
| دعم Nim | ❌ لا | ✅ نعم |
| سهولة الاستخدام | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| المرونة | ⭐⭐ | ⭐⭐⭐⭐⭐ |
| التكلفة | منخفضة | متوسطة |

---

## ✅ الخلاصة

**Firebase App Hosting لا يدعم Docker/Nim**، لكن يمكنك استخدام **Cloud Run** (نفس البنية التحتية) مباشرة!

### الخطوات السريعة:

1. ✅ استخدم Cloud Run بدلاً من Firebase App Hosting
2. ✅ ارفع Docker image
3. ✅ أضف Redis (Memorystore)
4. ✅ انشر!

---

## 🔗 روابط مفيدة

- Cloud Run Docs: https://cloud.google.com/run/docs
- Cloud Run Pricing: https://cloud.google.com/run/pricing
- Memorystore: https://cloud.google.com/memorystore/docs/redis

---

## 💡 نصيحة

إذا كنت تريد سهولة أكبر، استخدم **Railway** أو **Render** - يدعمان Docker مباشرة بدون تعقيدات!

