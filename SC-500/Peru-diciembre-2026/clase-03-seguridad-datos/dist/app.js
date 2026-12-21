const lab=document.body.dataset.lab;
const checks=[...document.querySelectorAll('.donebox')];
const key=`sc500-${lab}-progress`;
function update(){const n=checks.filter(c=>c.checked).length;const pct=checks.length?Math.round(n/checks.length*100):0;document.querySelectorAll('.bar').forEach(b=>b.style.width=pct+'%');document.querySelectorAll('.progressText').forEach(e=>e.textContent=`${n} de ${checks.length} tareas · ${pct}%`);localStorage.setItem(key,JSON.stringify(checks.map(c=>c.checked)))}
try{const saved=JSON.parse(localStorage.getItem(key)||'[]');checks.forEach((c,i)=>c.checked=!!saved[i])}catch(e){}checks.forEach(c=>c.addEventListener('change',update));update();
document.querySelectorAll('[data-view]').forEach(btn=>btn.addEventListener('click',()=>{document.querySelectorAll('[data-view]').forEach(b=>b.classList.remove('active'));btn.classList.add('active');document.querySelectorAll('.step').forEach(s=>s.dataset.view=btn.dataset.view)}));
document.querySelectorAll('.copy').forEach(btn=>btn.addEventListener('click',async()=>{const code=btn.closest('pre').querySelector('code').innerText;await navigator.clipboard.writeText(code);const old=btn.textContent;btn.textContent='Copiado';setTimeout(()=>btn.textContent=old,1200)}));
document.querySelectorAll('[data-reset]').forEach(b=>b.addEventListener('click',()=>{checks.forEach(c=>c.checked=false);update()}));
