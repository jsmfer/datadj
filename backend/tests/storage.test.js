const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawnSync} = require('node:child_process');

test('初始化保护现有数据，事务失败时回滚', async t => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'datadj-test-'));
    process.env.DB_PATH = path.join(dir, 'test.db');
    t.after(() => fs.rmSync(dir, {recursive:true, force:true}));
    const init = () => spawnSync(process.execPath, [path.join(__dirname, '../scripts/initDatabase.js')]);
    assert.equal(init().status, 0);
    const {db, dbAsync, withTransaction} = require('../database');
    t.after(() => new Promise(resolve => db.close(resolve)));
    await dbAsync.run('CREATE TABLE probe(value INTEGER)');
    await withTransaction(tx => tx.run('INSERT INTO probe VALUES (1)'));
    await assert.rejects(withTransaction(async tx => {
        await tx.run('INSERT INTO probe VALUES (2)');
        throw Error('模拟写入中断');
    }));
    assert.notEqual(init().status, 0);
    assert.deepEqual(await dbAsync.all('SELECT * FROM probe'), [{value:1}]);
    await dbAsync.run("INSERT INTO users(username,phone,password,role) VALUES ('tester','000','unused','data_holder')");
    for (const status of ['approved', 'pending']) {
        await dbAsync.run(`INSERT INTO registrations(registration_no,title,category,data_type,holder_id,holder_name,status)
            VALUES (?, ?, 'other','structured',1,'tester',?)`, [status,status,status]);
    }
    const router = require('../routes/registrations');
    const invoke = async (path, req) => {
        const route = router.stack.find(layer => layer.route?.path === path && layer.route.methods.get).route;
        const response = {code:200, status(code) {this.code=code; return this;}, json(body) {this.body=body;}};
        await route.stack.at(-1).handle(req,response);
        return response;
    };
    const list = await invoke('/', {query:{status:'pending'}});
    assert.deepEqual(list.body.data.list.map(row => row.status), ['approved']);
    assert.ok(!('holder_phone' in list.body.data.list[0]));
    assert.equal((await invoke('/:id', {params:{id:'pending'}})).code,404);
});
