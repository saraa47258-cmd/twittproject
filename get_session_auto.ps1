# سكريبت تلقائي لجلب جلسات Twitter
# يتطلب: Python و pip install -r tools/requirements.txt

Write-Host "=== جلب جلسات Twitter تلقائياً ===" -ForegroundColor Cyan
Write-Host ""

# التحقق من Python
$python = Get-Command python -ErrorAction SilentlyContinue
if (-not $python) {
    Write-Host "✗ Python غير مثبت!" -ForegroundColor Red
    Write-Host "قم بتثبيت Python من: https://www.python.org/downloads/" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Python موجود" -ForegroundColor Green

# التحقق من المتطلبات
Write-Host ""
Write-Host "التحقق من المتطلبات..." -ForegroundColor Yellow
$requirements = Test-Path "tools\requirements.txt"
if (-not $requirements) {
    Write-Host "✗ ملف requirements.txt غير موجود!" -ForegroundColor Red
    exit 1
}

# تثبيت المتطلبات
Write-Host "جارٍ تثبيت المتطلبات..." -ForegroundColor Yellow
pip install -q -r tools/requirements.txt
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ فشل تثبيت المتطلبات" -ForegroundColor Red
    Write-Host "حاول يدوياً: pip install -r tools/requirements.txt" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ تم تثبيت المتطلبات" -ForegroundColor Green

Write-Host ""
Write-Host "=== إدخال بيانات Twitter ===" -ForegroundColor Cyan
Write-Host ""

# طلب اسم المستخدم
$username = Read-Host "أدخل اسم مستخدم Twitter (أو البريد الإلكتروني)"
if ([string]::IsNullOrWhiteSpace($username)) {
    Write-Host "✗ يجب إدخال اسم المستخدم!" -ForegroundColor Red
    exit 1
}

# طلب كلمة المرور
$securePassword = Read-Host "أدخل كلمة المرور" -AsSecureString
$password = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
)

if ([string]::IsNullOrWhiteSpace($password)) {
    Write-Host "✗ يجب إدخال كلمة المرور!" -ForegroundColor Red
    exit 1
}

# طلب TOTP (اختياري)
Write-Host ""
$has2FA = Read-Host "هل لديك مصادقة ثنائية (2FA)? (y/n)"
$totpSecret = ""
if ($has2FA -eq "y" -or $has2FA -eq "Y" -or $has2FA -eq "yes") {
    $totpSecret = Read-Host "أدخل TOTP Secret (اختياري، اضغط Enter للتخطي)"
}

Write-Host ""
Write-Host "جارٍ إنشاء الجلسة..." -ForegroundColor Yellow
Write-Host "سيتم فتح متصفح تلقائياً، يرجى الانتظار..." -ForegroundColor Cyan
Write-Host ""

# بناء الأمر
$command = "python tools/create_session_browser.py `"$username`" `"$password`""
if (-not [string]::IsNullOrWhiteSpace($totpSecret)) {
    $command += " `"$totpSecret`""
}
$command += " --append sessions.jsonl"

# تنفيذ الأمر
Invoke-Expression $command

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✓ تم إنشاء الجلسة بنجاح!" -ForegroundColor Green
    Write-Host ""
    Write-Host "جارٍ إعادة تشغيل Nitter..." -ForegroundColor Yellow
    docker compose restart nitter
    
    Write-Host ""
    Write-Host "✓ تم إعادة تشغيل Nitter" -ForegroundColor Green
    Write-Host ""
    Write-Host "افتح المتصفح على: http://localhost:8081" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "✗ فشل إنشاء الجلسة" -ForegroundColor Red
    Write-Host "راجع الأخطاء أعلاه" -ForegroundColor Yellow
}

# تنظيف كلمة المرور من الذاكرة
$password = $null
$securePassword = $null

