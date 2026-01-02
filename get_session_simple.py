#!/usr/bin/env python3
"""
سكريبت بسيط لجلب جلسات Twitter تلقائياً
يستخدم الأداة المدمجة create_session_browser.py
"""
import sys
import os
import subprocess

def main():
    print("=" * 50)
    print("جلب جلسات Twitter تلقائياً")
    print("=" * 50)
    print()
    
    # التحقق من وجود الأداة
    script_path = os.path.join("tools", "create_session_browser.py")
    if not os.path.exists(script_path):
        print("✗ ملف create_session_browser.py غير موجود!")
        sys.exit(1)
    
    # طلب البيانات
    username = input("أدخل اسم مستخدم Twitter (أو البريد الإلكتروني): ").strip()
    if not username:
        print("✗ يجب إدخال اسم المستخدم!")
        sys.exit(1)
    
    import getpass
    password = getpass.getpass("أدخل كلمة المرور: ").strip()
    if not password:
        print("✗ يجب إدخال كلمة المرور!")
        sys.exit(1)
    
    # طلب TOTP (اختياري)
    has_2fa = input("هل لديك مصادقة ثنائية (2FA)? (y/n): ").strip().lower()
    totp_secret = ""
    if has_2fa in ["y", "yes"]:
        totp_secret = input("أدخل TOTP Secret (اضغط Enter للتخطي): ").strip()
    
    print()
    print("جارٍ إنشاء الجلسة...")
    print("سيتم فتح متصفح تلقائياً، يرجى الانتظار...")
    print()
    
    # بناء الأمر
    cmd = [sys.executable, script_path, username, password]
    if totp_secret:
        cmd.append(totp_secret)
    cmd.append("--append")
    cmd.append("sessions.jsonl")
    
    # تنفيذ الأمر
    try:
        result = subprocess.run(cmd, check=True)
        print()
        print("✓ تم إنشاء الجلسة بنجاح!")
        print()
        print("الآن قم بإعادة تشغيل Nitter:")
        print("  docker compose restart nitter")
        return 0
    except subprocess.CalledProcessError as e:
        print()
        print(f"✗ فشل إنشاء الجلسة (كود الخطأ: {e.returncode})")
        return 1
    except KeyboardInterrupt:
        print()
        print("تم الإلغاء من قبل المستخدم")
        return 1

if __name__ == "__main__":
    sys.exit(main())

