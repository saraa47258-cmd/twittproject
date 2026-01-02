# سكريبت لإضافة جلسة إلى sessions.jsonl
Write-Host "=== إضافة جلسة Twitter ===" -ForegroundColor Cyan
Write-Host ""

# طلب القيم
Write-Host "انسخ القيم من Developer Tools:" -ForegroundColor Yellow
Write-Host ""

$authToken = Read-Host "أدخل auth_token (انسخ القيمة الكاملة)"
if ([string]::IsNullOrWhiteSpace($authToken)) {
    Write-Host "✗ يجب إدخال auth_token!" -ForegroundColor Red
    exit 1
}

$ct0 = Read-Host "أدخل ct0 (انسخ القيمة الكاملة)"
if ([string]::IsNullOrWhiteSpace($ct0)) {
    Write-Host "✗ يجب إدخال ct0!" -ForegroundColor Red
    exit 1
}

$username = "asudent6277262"
Write-Host ""
Write-Host "اسم المستخدم: $username" -ForegroundColor Cyan

# إنشاء JSON
$sessionJson = @{
    kind = "cookie"
    username = $username
    id = 0
    authToken = $authToken.Trim()
    ct0 = $ct0.Trim()
} | ConvertTo-Json -Compress

# إضافة إلى الملف
$sessionsFile = "sessions.jsonl"
$sessionJson | Add-Content -Path $sessionsFile -Encoding UTF8

Write-Host ""
Write-Host "✓ تم إضافة الجلسة بنجاح إلى $sessionsFile" -ForegroundColor Green
Write-Host ""
Write-Host "المحتوى المضاف:" -ForegroundColor Cyan
Write-Host $sessionJson -ForegroundColor White
Write-Host ""
Write-Host "جارٍ إعادة تشغيل Nitter..." -ForegroundColor Yellow
docker compose restart nitter

Write-Host ""
Write-Host "✓ تم بنجاح!" -ForegroundColor Green
Write-Host "افتح المتصفح على: http://localhost:8081" -ForegroundColor Cyan

