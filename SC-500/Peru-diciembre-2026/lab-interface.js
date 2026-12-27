(() => {
  'use strict';
  const q=(s,root=document)=>root.querySelector(s), qa=(s,root=document)=>Array.from(root.querySelectorAll(s));
  const read=(k,d)=>{try{return JSON.parse(localStorage.getItem(k)||'null')??d}catch{return d}};
  const save=(k,v)=>{try{localStorage.setItem(k,JSON.stringify(v));return true}catch{return false}};
  const key='sc500-pe-config-v1', form=q('#config');
  let defaults={};
  if(form) defaults=Object.fromEntries(new FormData(form));
  let config={...defaults,...read(key,{})};
  const quote=s=>"'"+String(s).replaceAll("'","''")+"'";
  const guid=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  const arg=(value,label,regex)=>value&&regex.test(value)?quote(value):"(Read-Host "+quote(label)+")";
  const demo=document.body.dataset.demo;
  const command=(action,write)=>{
    const root=config.rootFolder||defaults.rootFolder;
    const prefix="Set-Location -LiteralPath "+quote(root)+"\n";
    const tenant=arg(config.tenant,'Tenant ID (GUID)',guid);
    const sub=arg(config.subscription,'Subscription ID (GUID)',guid);
    if(action==='preflight')return prefix+"& .\\Test-DemoRequisitos.ps1 -TenantId "+tenant+" -SubscriptionId "+sub;
    let result=prefix+"& .\\Invoke-SC500Demo.ps1 -Demo "+demo+" -Action "+action+" -TenantId "+tenant+" -SubscriptionId "+sub;
    if(config.location&&/^[a-z0-9]+$/.test(config.location))result+=" -Location "+quote(config.location);
    if(['01','14'].includes(demo))result+=" -TestUser "+arg(config.testUser,'UPN usuario de prueba',/^[^\s@]+@[^\s@]+$/);
    else if(config.testUser&&/^[^\s@]+@[^\s@]+$/.test(config.testUser))result+=" -TestUser "+quote(config.testUser);
    if(config.domain&&/^[a-z0-9._-]+\.onmicrosoft\.com$/i.test(config.domain))result+=" -TenantDomain "+quote(config.domain);
    if(write)result+=" -Apply";
    return result;
  };
  const renderCommands=()=>qa('pre[data-action]').forEach(pre=>pre.textContent=command(pre.dataset.action,pre.dataset.write==='true'));
  const populate=()=>{if(form)for(const [k,v]of Object.entries(config))if(form.elements.namedItem(k))form.elements.namedItem(k).value=v;renderCommands()};
  populate();
  if(form){
    form.addEventListener('submit',e=>{
      e.preventDefault();
      const next=Object.fromEntries(Array.from(new FormData(form),([k,v])=>[k,String(v).trim()]));
      const status=q('#configStatus');
      if((next.tenant&&!guid.test(next.tenant))||(next.subscription&&!guid.test(next.subscription))){status.textContent='GUID incorrecto. Corrige Tenant ID o Subscription ID.';return}
      if(next.location&&!/^[a-z0-9]+$/.test(next.location)){status.textContent='La región debe ser el nombre CLI (p. ej. eastus2).';return}
      if(next.domain&&!/^[a-z0-9._-]+\.onmicrosoft\.com$/i.test(next.domain)){status.textContent='Dominio .onmicrosoft.com incorrecto.';return}
      if(next.testUser&&!/^[^\s@]+@[^\s@]+$/.test(next.testUser)){status.textContent='UPN inválido.';return}
      if(!next.rootFolder){status.textContent='Indica la carpeta local del curso.';return}
      config=next;const stored=save(key,config);renderCommands();status.textContent=stored?'Configuración aplicada y guardada en este navegador.':'Configuración aplicada en esta página. Almacenamiento no disponible.';
    });
    q('#clearConfig')?.addEventListener('click',()=>{config={...defaults};save(key,config);populate();q('#configStatus').textContent='Configuración restablecida.'});
  }
  qa('button.copy').forEach(btn=>btn.addEventListener('click',async()=>{
    const pre=q('pre',btn.closest('.codebox')),status=q('.copy-status',btn.closest('.codebox'));
    try {await navigator.clipboard.writeText(pre.textContent);status.textContent='Copiado ✓';}
    catch {const range=document.createRange();range.selectNodeContents(pre);const sel=window.getSelection();sel.removeAllRanges();sel.addRange(range);status.textContent='Texto seleccionado; presiona Ctrl+C.';}
  }));
  if(document.body.dataset.index){
    const cards=qa('.lab-card'),groups=qa('.class-group');let done=0,total=0;
    qa('[data-status]').forEach(el=>{const n=Number(el.dataset.total);const marks=read('sc500-pe-progress-'+el.dataset.status,[]);const d=Array.isArray(marks)?Math.min(n,marks.filter(Boolean).length):0;el.textContent=d+'/'+n;done+=d;total+=n;});
    q('#totalDone').textContent=done+'/'+total;
    const filter=()=>{const term=q('#search').value.trim().toLowerCase(),cl=q('#classFilter').value;let shown=0;groups.forEach(g=>{const applies=cl==='all'||g.dataset.cl===cl;let count=0;qa('.lab-card',g).forEach(c=>{c.hidden=!applies||!c.dataset.search.includes(term);if(!c.hidden)count++});g.hidden=count===0;shown+=count});q('#resultCount').textContent=shown+' de '+cards.length+' demos';};
    q('#search').addEventListener('input',filter);q('#classFilter').addEventListener('change',filter);filter();
    return;
  }
  if(!demo)return;
  const steps=qa('.step'),boxes=qa('.done'),nav=q('#stepNav'),progressKey='sc500-pe-progress-'+demo;
  const marks=read(progressKey,[]);
  boxes.forEach((b,i)=>{b.checked=Array.isArray(marks)&&!!marks[i]});
  let current=Math.max(0,boxes.findIndex(b=>!b.checked)),all=false,technical=false;
  const buttons=steps.map((step,i)=>{const b=document.createElement('button');b.type='button';b.textContent=String(i+1);b.title=q('.stephead label span',step).textContent;b.addEventListener('click',()=>{current=i;render(true)});nav.append(b);return b});
  const render=(scroll=false)=>{
    const completed=boxes.filter(b=>b.checked).length;
    q('#progressText').textContent=completed+' de '+boxes.length+' pasos';q('#progress').value=completed;
    steps.forEach((s,i)=>{s.hidden=!all&&i!==current;buttons[i].classList.toggle('complete',boxes[i].checked);if(i===current)buttons[i].setAttribute('aria-current','step');else buttons[i].removeAttribute('aria-current')});
    q('#prev').disabled=current===0;q('#next').disabled=current===steps.length-1;
    q('#current').textContent=q('.stephead label span',steps[current]).textContent;
    save(progressKey,boxes.map(b=>b.checked));
    if(scroll)steps[current].scrollIntoView({behavior:'smooth',block:'start'});
  };
  boxes.forEach(b=>b.addEventListener('change',()=>render()));
  q('#prev').addEventListener('click',()=>{current=Math.max(0,current-1);render(true)});
  q('#next').addEventListener('click',()=>{current=Math.min(steps.length-1,current+1);render(true)});
  q('#all').addEventListener('click',()=>{all=!all;q('#all').setAttribute('aria-pressed',all);q('#all').textContent=all?'Paso a paso':'Ver todos';render()});
  const mode=t=>{technical=t;q('#teach').setAttribute('aria-pressed',!t);q('#tech').setAttribute('aria-pressed',t);qa('details.command-details').forEach(d=>d.open=technical)};
  q('#teach').addEventListener('click',()=>mode(false));q('#tech').addEventListener('click',()=>mode(true));
  q('#showRoutes').addEventListener('click',()=>{const b=q('#showRoutes'),open=b.getAttribute('aria-pressed')!=='true';qa('.visual-guide').forEach(d=>d.open=open);b.setAttribute('aria-pressed',open);b.textContent=open?'Ocultar rutas gráficas':'Mostrar rutas gráficas'});
  q('#reset').addEventListener('click',()=>{if(confirm('¿Borrar marcas de progreso de esta demo? No cambia recursos.')){boxes.forEach(b=>b.checked=false);current=0;render()}});
  render();
})();
