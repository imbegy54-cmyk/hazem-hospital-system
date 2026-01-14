// test_railway_db.js
require('dotenv').config();
const { query, getTableCounts } = require('./database.js');

async function testRailwayConnection() {
    try {
        console.log('🔍 اختبار الاتصال بـ Railway MySQL...');
        
        // اختبار 1: الاتصال الأساسي
        const test1 = await query('SELECT 1 + 1 AS result');
        console.log('✅ اختبار الرياضيات:', test1[0].result);
        
        // اختبار 2: معلومات قاعدة البيانات
        const test2 = await query('SELECT DATABASE() as db, VERSION() as version');
        console.log('✅ قاعدة البيانات:', test2[0].db);
        console.log('✅ إصدار MySQL:', test2[0].version);
        
        // اختبار 3: عدد المستخدمين
        const users = await query('SELECT COUNT(*) as user_count FROM users');
        console.log('✅ عدد المستخدمين:', users[0].user_count);
        
        // اختبار 4: جلب بعض البيانات
        const sampleDoctors = await query(`
            SELECT d.doctor_id, u.full_name, d.specialization 
            FROM doctors d 
            JOIN users u ON d.user_id = u.user_id 
            LIMIT 3
        `);
        
        console.log('✅ عينة من الأطباء:');
        sampleDoctors.forEach(doctor => {
            console.log(`   👨‍⚕️ ${doctor.full_name} - ${doctor.specialization}`);
        });
        
        console.log('\n🎉 كل الاختبارات نجحت! قاعدة البيانات الأونلاين تعمل.');
        
    } catch (error) {
        console.error('❌ فشل الاختبار:', error.message);
        console.error('🔍 تأكد من:');
        console.error('   1. الاتصال بالإنترنت');
        console.error('   2. بيانات الاتصال في .env صحيحة');
        console.error('   3. قاعدة البيانات مستوردة');
    }
}

testRailwayConnection();