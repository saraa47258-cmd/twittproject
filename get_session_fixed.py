#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
سكريبت محسّن لجلب جلسات Twitter - يستخدم curl_cffi (أكثر موثوقية)
"""
import sys
import os
import subprocess
import getpass

# إصلاح الترميز لـ Windows
if sys.platform == 'win32':
    import io
    try:
        sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
        sys.stderr = io.TextIOWrapper(sys.stderr.buffer, encoding='utf-8')
    except:
        pass

def main():
    print("=" * 60)
    print("جلب جلسات Twitter تلقائياً (طريقة محسّنة)")
    print("=" * 60)
    print()
    
    # التحقق من وجود الأداة
    script_path = os.path.join("tools", "create_session_curl.py")
    if not os.path.exists(script_path):
        print("✗ ملف create_session_curl.py غير موجود!")
        sys.exit(1)
    
    # التحقق من curl_cffi
    try:
        import curl_cffi
        print("✓ curl_cffi مثبت")
    except ImportError:
        print("✗ curl_cffi غير مثبت!")
        print("جارٍ التثبيت...")
        subprocess.run([sys.executable, "-m", "pip", "install", "curl_cffi", "pyotp"], check=True)
        print("✓ تم التثبيت")
    
    print()
    
    # استخدام البيانات
    username = "asudent6277262"
    print(f"اسم المستخدم: {username}")
    print()
    
    # طلب كلمة المرور
    password = getpass.getpass("أدخل كلمة المرور: ").strip()
    if not password:
        print("✗ يجب إدخال كلمة المرور!")
        sys.exit(1)
    
    # طلب TOTP (اختياري)
    print()
    has_2fa = input("هل لديك مصادقة ثنائية (2FA)? (y/n): ").strip().lower()
    totp_secret = ""
    if has_2fa in ["y", "yes"]:
        totp_secret = input("أدخل TOTP Secret (اضغط Enter للتخطي): ").strip()
    
    print()
    print("=" * 60)
    print("جارٍ إنشاء الجلسة...")
    print("(هذه الطريقة لا تحتاج متصفح - أسرع وأكثر موثوقية)")
    print("=" * 60)
    print()
    
    # بناء الأمر
    cmd = [sys.executable, script_path, username, password]
    if totp_secret:
        cmd.append(totp_secret)
    cmd.append("--append")
    cmd.append("sessions.jsonl")
    
    # تنفيذ الأمر
    try:
        print("جارٍ تسجيل الدخول...")
        result = subprocess.run(cmd, check=True, capture_output=False)
        print()
        print("=" * 60)
        print("✓ تم إنشاء الجلسة بنجاح!")
        print("=" * 60)
        print()
        
        # التحقق من الجلسة
        sessions_file = "sessions.jsonl"
        if os.path.exists(sessions_file):
            with open(sessions_file, 'r', encoding='utf-8') as f:
                lines = [line.strip() for line in f if line.strip()]
            print(f"✓ تم إضافة {len(lines)} جلسة إلى {sessions_file}")
        
        print()
        print("جارٍ إعادة تشغيل Nitter...")
        os.system("docker compose restart nitter")
        
        print()
        print("=" * 60)
        print("✓ تم بنجاح!")
        print("=" * 60)
        print()
        print("افتح المتصفح على: http://localhost:8081")
        print()
        
        return 0
    except subprocess.CalledProcessError as e:
        print()
        print("=" * 60)
        print(f"✗ فشل إنشاء الجلسة (كود الخطأ: {e.returncode})")
        print("=" * 60)
        print()
        print("الأسباب المحتملة:")
        print("  - اسم المستخدم أو كلمة المرور غير صحيحة")
        print("  - مشكلة في الاتصال بالإنترنت")
        print("  - Twitter طلب التحقق الإضافي")
        print("  - الحساب محظور أو معلق")
        print()
        return 1
    except KeyboardInterrupt:
        print()
        print("تم الإلغاء من قبل المستخدم")
        return 1
    except Exception as e:
        print()
        print(f"✗ خطأ غير متوقع: {e}")
        return 1

if __name__ == "__main__":
    sys.exit(main())

