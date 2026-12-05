const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const target = path.join(root, 'dist');
fs.mkdirSync(target, {recursive: true});
for (const name of ['index.html','login.html','protect.html','register-user.html','register.html',
    'search.html','user.html','main.js','protection-debug.js','js','resources']) {
    fs.cpSync(path.join(root, name), path.join(target, name), {recursive: true});
}
