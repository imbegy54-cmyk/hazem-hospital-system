// test_railway_real.js
require('dotenv').config();
console.log('🔍 التحقق من إعدادات .env:');
console.log('DB_HOST:', process.env.DB_HOST);
console.log('DB_PORT:', process.env.DB_PORT);
console.log('DB_NAME:', process.env.DB_NAME);
console.log('DB_USER:', process.env.DB_USER);

const mysql = require('mysql2');

console.log('\n🚀 محاولة الاتصال بـ Railway...');

// اتصال مباشر بدون pool
const connection = mysql.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    port: process.env.DB_PORT
});

connection.connect((err) => {
    if (err) {
        console.error('❌ فشل الاتصال مع Railway:', err.message);
        
        // إذا كان localhost متصل، فهذا يعني .env خاطئ
        if (process.env.DB_HOST === 'localhost') {
            console.log('\n⚠️ تحذير: تستخدم localhost بدلاً من Railway!');
            console.log('💡 قم بتعديل .env وإضافة:');
            console.log('   DB_HOST=centerbeam.proxy.rlwy.net');
            console.log('   DB_PORT=38259');
            console.log('   DB_NAME=railway');
            console.log('   DB_USER=root');
            console.log('   DB_PASSWORD=tUHipnQYknLQtqNGGRpEhxNuIvXCjEIX');
        }
    } else {
        console.log('✅ متصل بـ Railway MySQL بنجاح!');
        
        // اختبار البيانات
        connection.query(`
            SELECT 
                'users' as table_name, COUNT(*) as count FROM users
            UNION ALL
            SELECT 'doctors', COUNT(*) FROM doctors
            UNION ALL
            SELECT 'patients', COUNT(*) FROM patients
        `, (err, results) => {
            if (err) {
                console.error('❌ خطأ في جلب البيانات:', err.message);
            } else {
                console.log('\n📊 بيانات قاعدة البيانات الأونلاين:');
                results.forEach(row => {
                    console.log(`   ${row.table_name}: ${row.count} سجل`);
                });
                
                // تحقق من أن البيانات هي بيانات Railway وليست محلية
                connection.query('SELECT @@hostname as server_name', (err, hostResult) => {
                    if (err) {
                        console.error('❌ خطأ في جلب اسم السيرفر:', err.message);
                    } else {
                        console.log(`\n🖥️  اسم السيرفر: ${hostResult[0].server_name}`);
                        if (hostResult[0].server_name.includes('railway')) {
                            console.log('✅ أنت متصل بقاعدة بيانات Railway الأونلاين!');
                        } else {
                            console.log('⚠️ تحذير: قد تكون متصلاً بقاعدة بيانات محلية');
                        }
                    }
                    connection.end();
                });
            }
        });
    }
});