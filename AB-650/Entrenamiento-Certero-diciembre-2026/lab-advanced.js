(function(){
'use strict';
const by=id=>document.getElementById(id);
const tenant=by('tenant'),alias=by('alias'),root=by('rootFolder'),status=document.querySelector('.tenant-status');
const valid=s=>/^[a-z0-9][a-z0-9-]{0,62}\.onmicrosoft\.com$/i.test(s)&&!/^(tu-tenant|yourtenant|your-tenant|tenant-example|tenant)\./i.test(s);
const validAlias=s=>/^[a-z0-9][a-z0-9._-]{0,63}$/i.test(s);
const absolute=s=>/^(?:[A-Za-z]:[\\/]|\\\\)/.test(s);
const q=s=>"'"+s.replace(/'/g,"''")+"'";
const params=new URLSearchParams(location.hash.slice(1));
const inherited=(params.get('tenant')||'').trim();
if(valid(inherited)){tenant.value=inherited;tenant.readOnly=true;tenant.title='Heredado del índice. Usa Cambiar tenant para editar.';}
const extras=['connectionId','itemId','objectId'];
const commands=[...document.querySelectorAll('pre[data-command]')];
function refresh(){
  const t=tenant.value.trim(),r=root.value.trim(),a=alias?.value.trim()||'';
  status.textContent=valid(t)?(tenant.readOnly?'Tenant heredado del índice.':'Dominio válido. Confirma que sea el tenant autorizado.'):'El comando pedirá el dominio autorizado si lo necesita.';
  for(const pre of commands){
    const raw=pre.dataset.command;
    const prefix=['$course = '+(absolute(r)?q(r):"(Read-Host 'Ruta COMPLETA de la carpeta AB-650 del curso').Trim().Trim([char]34)"),"if (!(Test-Path -LiteralPath (Join-Path $course 'index.html')) -or !(Test-Path -LiteralPath (Join-Path $course 'lab-07\\README.md'))) { throw 'Carpeta del curso incorrecta.' }","Set-Location -LiteralPath $course -ErrorAction Stop"];
    if(raw.includes('$tenant')) prefix.push('$tenant = '+(valid(t)?q(t):"(Read-Host 'Dominio autorizado .onmicrosoft.com').Trim()"));
    if(raw.includes('$alias')){
      prefix.push('$alias = '+(validAlias(a)?q(a):"(Read-Host 'Alias autorizado (antes de @)').Trim()"));
    }
    for(const name of extras){
      if(raw.includes('$'+name)){
        const value=by(name)?.value.trim()||'';
        const good=name==='objectId'?/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(value):value.length>0&&value.length<=512&& !/[\r\n]/.test(value);
        prefix.push('$'+name+' = '+(good?q(value):"(Read-Host '"+name+" de laboratorio autorizado').Trim()"));
      }
    }
    pre.textContent=prefix.join('\n')+'\n'+raw;
  }
}
function fallback(pre,status){
  let ta=pre.parentElement.querySelector('.manual-copy');
  if(!ta){ta=document.createElement('textarea');ta.className='manual-copy';ta.readOnly=true;ta.setAttribute('aria-label','Comando para copiar manualmente');pre.after(ta)}
  ta.value=pre.textContent;ta.focus();ta.select();
  let ok=false;try{ok=document.execCommand('copy')}catch{}
  status.textContent=ok?'Copiado.':'Seleccionado; pulsa Ctrl+C.';
  if(ok)ta.remove();
}
for(const pre of commands){
  const area=pre.nextElementSibling,btn=area.querySelector('.copy'),msg=area.querySelector('.copy-status');
  btn.addEventListener('click',()=>{
    if(navigator.clipboard?.writeText){navigator.clipboard.writeText(pre.textContent).then(()=>{msg.textContent='Copiado.'},()=>fallback(pre,msg));}
    else fallback(pre,msg);
  });
}
[tenant,root,alias,...extras.map(by)].filter(Boolean).forEach(el=>el.addEventListener('input',refresh));
const toggle=by('toggleVisual');
toggle.addEventListener('click',()=>{
 const guides=[...document.querySelectorAll('details.ab650-visual-guide')];
 const open=guides.some(g=>!g.open);guides.forEach(g=>g.open=open);toggle.textContent=open?'Ocultar todas las rutas gráficas':'Mostrar todas las rutas gráficas';
});
refresh();
})();
