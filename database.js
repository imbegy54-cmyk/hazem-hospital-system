// database.js
require('dotenv').config();
const mysql = require('mysql2');

// إعدادات خاصة بـ Railway
const pool = mysql.createPool({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    port: process.env.DB_PORT || 3306,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    enableKeepAlive: true,
    keepAliveInitialDelay: 0,
    // Railway لا يحتاج SSL
    ssl: process.env.SSL_ENABLED === 'true' ? { rejectUnauthorized: false } : undefined
});

// اختبار الاتصال بقاعدة البيانات الأونلاين
pool.getConnection((err, connection) => {
    if (err) {
        console.error('❌ فشل الاتصال بقاعدة البيانات الأونلاين:', err.message);
        console.log('🔍 تفاصيل الإعدادات:');
        console.log('   Host:', process.env.DB_HOST);
        console.log('   Port:', process.env.DB_PORT);
        console.log('   Database:', process.env.DB_NAME);
        console.log('   User:', process.env.DB_USER);
    } else {
        console.log('✅ تم الاتصال بقاعدة البيانات الأونلاين على Railway!');
        console.log(`📊 قاعدة البيانات: ${process.env.DB_NAME}`);
        console.log(`🌐 العنوان: ${process.env.DB_HOST}:${process.env.DB_PORT}`);
        
        // اختبار بسيط
        connection.query('SELECT NOW() as server_time, DATABASE() as db_name', (err, results) => {
            if (err) {
                console.error('❌ خطأ في اختبار الاستعلام:', err.message);
            } else {
                console.log(`🕒 وقت السيرفر: ${results[0].server_time}`);
                console.log(`🗃️ اسم قاعدة البيانات: ${results[0].db_name}`);
            }
            connection.release();
        });
    }
});

// وظيفة الاستعلام
const query = (sql, params) => {
    return new Promise((resolve, reject) => {
        pool.execute(sql, params, (err, results) => {
            if (err) {
                console.error('❌ خطأ في الاستعلام:', err.message);
                console.error('🔍 SQL:', sql);
                reject(err);
            } else {
                resolve(results);
            }
        });
    });
};

// الحصول على إحصائيات الجداول
const getTableCounts = async () => {
    try {
        const tables = await query(`
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = ?
        `, [process.env.DB_NAME]);
        
        console.log('📋 الجداول الموجودة في قاعدة البيانات:');
        
        for (const table of tables) {
            const countResult = await query(`SELECT COUNT(*) as count FROM ${table.table_name}`);
            console.log(`   ${table.table_name}: ${countResult[0].count} صفوف`);
        }
        
        return tables;
    } catch (error) {
        console.error('❌ خطأ في جلب إحصائيات الجداول:', error.message);
    }
};

module.exports = {
    pool,
    query,
    getTableCounts
};