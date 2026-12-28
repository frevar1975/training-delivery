// Offline unit test for the shared copy function: no browser or real clipboard.
const fs=require('node:fs'), path=require('node:path'), vm=require('node:vm'), assert=require('node:assert/strict');
const source=fs.readFileSync(path.join(__dirname,'..','lab-download.js'),'utf8');
const body=source.slice(source.indexOf('async function copyBlock('),source.indexOf('global.AB650Manual='));
assert.ok(body.includes('navigator.clipboard.writeText(text)'));
(async()=>{
 let writes=[],manual=[],notices=[];
 const context=vm.createContext({
  window:{isSecureContext:true},
  navigator:{clipboard:{writeText:async text=>writes.push(text)}},
  showManual:(...args)=>{manual.push(args);return 'manual'},
  manualNotice:(...args)=>notices.push(args)
 });
 vm.runInContext(body,context);
 const code="$tenant = 'example.onmicrosoft.com'\nGet-MgContext\n", status={};
 assert.equal(await context.copyBlock(code,null,status),true);
 assert.deepEqual(writes,[code]);
 assert.match(status.textContent,/Copiado/);
 assert.equal(manual.length,0);
 context.navigator.clipboard.writeText=async()=>{throw Error('denied')};
 assert.equal(await context.copyBlock(code,null,status),'manual');
 assert.equal(manual[0][0],code);
 context.window.isSecureContext=false;
 assert.equal(await context.copyBlock(code,null,status),'manual');
 assert.equal(writes.length,1);
 assert.equal(await context.copyBlock('',null,status),'manual');
 console.log('Native copy, exact multiline text, denial, insecure context and empty block: OK');
})().catch(e=>{console.error(e);process.exitCode=1});
