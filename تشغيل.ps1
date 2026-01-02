# سكريبت تشغيل Nitter
Write-Host "=== Nitter Setup Script ===" -ForegroundColor Cyan
Write-Host ""

# التحقق من Docker
Write-Host "التحقق من Docker..." -ForegroundColor Yellow
$dockerExists = Get-Command docker -ErrorAction SilentlyContinue
if ($dockerExists) {
    Write-Host "✓ Docker موجود" -ForegroundColor Green
    Write-Host ""
    Write-Host "جارٍ تشغيل Nitter باستخدام Docker Compose..." -ForegroundColor Cyan
    
    # التحقق من وجود الملفات المطلوبة
    if (-not (Test-Path "nitter.conf")) {
        Write-Host "✗ ملف nitter.conf غير موجود!" -ForegroundColor Red
        Write-Host "جارٍ إنشاء الملف..." -ForegroundColor Yellow
        Copy-Item "nitter.example.conf" "nitter.conf"
        Write-Host "✓ تم إنشاء nitter.conf" -ForegroundColor Green
    }
    
    if (-not (Test-Path "sessions.jsonl")) {
        Write-Host "⚠ ملف sessions.jsonl غير موجود (سيتم إنشاء ملف فارغ)" -ForegroundColor Yellow
        New-Item -ItemType File -Path "sessions.jsonl" -Force | Out-Null
        Write-Host "⚠ تحذير: يجب إضافة جلسات مصادقة للعمل!" -ForegroundColor Red
    }
    
    Write-Host ""
    Write-Host "تشغيل Docker Compose..." -ForegroundColor Cyan
    docker-compose up -d
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✓ تم تشغيل Nitter بنجاح!" -ForegroundColor Green
        Write-Host "افتح المتصفح على: http://localhost:8080" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "لرؤية السجلات: docker-compose logs -f" -ForegroundColor Yellow
        Write-Host "لإيقاف المشروع: docker-compose down" -ForegroundColor Yellow
    } else {
        Write-Host "✗ فشل تشغيل Docker Compose" -ForegroundColor Red
        Write-Host "تأكد من تشغيل Docker Desktop" -ForegroundColor Yellow
    }
} else {
    Write-Host "✗ Docker غير مثبت" -ForegroundColor Red
    Write-Host ""
    Write-Host "=== الخيارات المتاحة ===" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "الخيار 1: تثبيت Docker Desktop (موصى به)" -ForegroundColor Yellow
    Write-Host "  1. قم بتحميل Docker Desktop من: https://www.docker.com/products/docker-desktop"
    Write-Host "  2. قم بتثبيته وإعادة تشغيل الكمبيوتر"
    Write-Host "  3. شغّل هذا السكريبت مرة أخرى"
    Write-Host ""
    Write-Host "الخيار 2: التثبيت المحلي (يتطلب المزيد من الإعداد)" -ForegroundColor Yellow
    Write-Host "  - تثبيت Nim: https://nim-lang.org/install.html"
    Write-Host "  - تثبيت Redis: https://redis.io/download"
    Write-Host "  - بناء المشروع: nimble build -d:danger --mm:refc"
    Write-Host ""
    Write-Host "راجع ملف 'تعليمات_التشغيل.md' للتفاصيل الكاملة" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "=== ملاحظات مهمة ===" -ForegroundColor Cyan
Write-Host "⚠ Nitter يحتاج إلى جلسات مصادقة (sessions.jsonl) للعمل!" -ForegroundColor Red
Write-Host "  راجع ملف 'تعليمات_التشغيل.md' لمعرفة كيفية إنشاء الجلسات" -ForegroundColor Yellow


