@echo off
echo ========================================
echo  إنشاء قاعدة بيانات نظام العيادات CM5
echo ========================================

REM تنظيف شاشة MySQL إذا لزم الأمر
echo جاري إنشاء قاعدة البيانات...

REM تنفيذ ملف SQL
"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql" -u root -p < database.sql

if %errorlevel% equ 0 (
    echo ✅ تم إنشاء قاعدة البيانات بنجاح!
    echo 📊 قاعدة البيانات: clinic_management
    echo 📋 تم إنشاء 5 جداول
    echo 👥 تم إضافة 3 مستخدمين و 3 مرضى
) else (
    echo ❌ حدث خطأ في إنشاء قاعدة البيانات
)

pause