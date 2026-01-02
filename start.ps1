# سكريبت تشغيل Nitter
Write-Host "=== تشغيل Nitter ===" -ForegroundColor Cyan
Write-Host ""

# التحقق من Docker
Write-Host "التحقق من Docker..." -ForegroundColor Yellow
try {
    $dockerCheck = docker ps 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Docker Desktop غير قيد التشغيل!" -ForegroundColor Red
        Write-Host ""
        Write-Host "يرجى:" -ForegroundColor Yellow
        Write-Host "1. تشغيل Docker Desktop من قائمة Start" -ForegroundColor White
        Write-Host "2. انتظر حتى يظهر أيقونة Docker في شريط المهام" -ForegroundColor White
        Write-Host "3. شغّل هذا السكريبت مرة أخرى" -ForegroundColor White
        exit 1
    }
    Write-Host "✓ Docker يعمل" -ForegroundColor Green
} catch {
    Write-Host "✗ خطأ في الاتصال بـ Docker" -ForegroundColor Red
    exit 1
}

Write-Host ""

# التحقق من الملفات
Write-Host "التحقق من الملفات المطلوبة..." -ForegroundColor Yellow
if (-not (Test-Path "nitter.conf")) {
    Write-Host "✗ ملف nitter.conf غير موجود!" -ForegroundColor Red
    Copy-Item "nitter.example.conf" "nitter.conf"
    Write-Host "✓ تم إنشاء nitter.conf" -ForegroundColor Green
} else {
    Write-Host "✓ ملف nitter.conf موجود" -ForegroundColor Green
}

if (-not (Test-Path "sessions.jsonl")) {
    Write-Host "⚠ ملف sessions.jsonl غير موجود (سيتم إنشاء ملف فارغ)" -ForegroundColor Yellow
    New-Item -ItemType File -Path "sessions.jsonl" -Force | Out-Null
    Write-Host "⚠ تحذير: يجب إضافة جلسات مصادقة للعمل!" -ForegroundColor Red
    Write-Host "   راجع README_AR.md لمعرفة كيفية إنشاء الجلسات" -ForegroundColor Yellow
} else {
    Write-Host "✓ ملف sessions.jsonl موجود" -ForegroundColor Green
}

Write-Host ""

# إيقاف الحاويات القديمة إن وجدت
Write-Host "إيقاف الحاويات القديمة إن وجدت..." -ForegroundColor Yellow
docker compose down 2>&1 | Out-Null

Write-Host ""

# تشغيل المشروع
Write-Host "جارٍ تشغيل Nitter..." -ForegroundColor Cyan
docker compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✓ تم تشغيل Nitter بنجاح!" -ForegroundColor Green
    Write-Host ""
    Write-Host "=== معلومات الوصول ===" -ForegroundColor Cyan
    Write-Host "الرابط: http://localhost:8080" -ForegroundColor White
    Write-Host ""
    Write-Host "=== الأوامر المفيدة ===" -ForegroundColor Cyan
    Write-Host "رؤية السجلات: docker compose logs -f" -ForegroundColor White
    Write-Host "إيقاف المشروع: docker compose down" -ForegroundColor White
    Write-Host "إعادة التشغيل: docker compose restart" -ForegroundColor White
    Write-Host ""
    Write-Host "⚠ تذكر: يجب إضافة جلسات مصادقة إلى sessions.jsonl للعمل!" -ForegroundColor Yellow
} else {
    Write-Host ""
    Write-Host "✗ فشل تشغيل المشروع" -ForegroundColor Red
    Write-Host "راجع السجلات أعلاه للتفاصيل" -ForegroundColor Yellow
}

