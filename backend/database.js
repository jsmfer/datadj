/**
 * 数据库连接配置
 * 天津数据产权登记服务平台 - SQLite数据库
 */

const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const DB_PATH = process.env.DB_PATH || path.join(__dirname, 'data', 'tj_data_property.db');

// 创建数据库连接
const db = new sqlite3.Database(DB_PATH, (err) => {
    if (err) {
        console.error('数据库连接失败:', err.message);
    } else {
        console.log('✅ 数据库连接成功');
    }
});

// 启用外键约束
db.run('PRAGMA foreign_keys = ON');

// 数据库查询封装 - Promise版本
const wrapConnection = db => ({
    run: (sql, params = []) => {
        return new Promise((resolve, reject) => {
            db.run(sql, params, function(err) {
                if (err) reject(err);
                else resolve({ id: this.lastID, changes: this.changes });
            });
        });
    },
    
    get: (sql, params = []) => {
        return new Promise((resolve, reject) => {
            db.get(sql, params, (err, row) => {
                if (err) reject(err);
                else resolve(row);
            });
        });
    },
    
    all: (sql, params = []) => {
        return new Promise((resolve, reject) => {
            db.all(sql, params, (err, rows) => {
                if (err) reject(err);
                else resolve(rows);
            });
        });
    }
});
const dbAsync = wrapConnection(db);
async function withTransaction(work) {
    const connection = new sqlite3.Database(DB_PATH);
    const tx = wrapConnection(connection);
    try {
        await tx.run('PRAGMA foreign_keys = ON');
        await tx.run('PRAGMA busy_timeout = 5000');
        await tx.run('BEGIN IMMEDIATE');
        try {
            const result = await work(tx);
            await tx.run('COMMIT');
            return result;
        } catch (err) {
            await tx.run('ROLLBACK');
            throw err;
        }
    } finally {
        await new Promise((resolve, reject) => connection.close(err => err ? reject(err) : resolve()));
    }
}
module.exports = { db, dbAsync, withTransaction };
