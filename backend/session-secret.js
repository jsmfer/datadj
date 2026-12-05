const crypto = require('crypto');

const configured = (process.env.JWT_SECRET || '').trim();
const acceptable = configured.length >= 32 && !/default-secret|change-this|your-secret/i.test(configured);
if (!acceptable && process.env.NODE_ENV === 'production') {
    throw new Error('生产环境需要通过 JWT_SECRET 注入独立随机密钥（至少 32 字符）');
}
module.exports = acceptable ? configured : crypto.randomBytes(48).toString('hex');
