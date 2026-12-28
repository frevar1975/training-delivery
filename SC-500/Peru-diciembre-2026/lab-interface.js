(() => {
  'use strict';
  const q=(s,root=document)=>root.querySelector(s), qa=(s,root=document)=>Array.from(root.querySelectorAll(s));
  const read=(k,d)=>{try{return JSON.parse(localStorage.getItem(k)||'null')??d}catch{return d}};
  const save=(k,v)=>{try{localStorage.setItem(k,JSON.stringify(v));return true}catch{return false}};
  // Separate configuration keys; migrate existing Azure-only data without copying it into MCT.
  const key='sc500-pe-profiles-v2', form=q('#config');
  const azureFields=['tenant','subscription','domain','azureAdmin','testUser','location'];
  const mctFields=['mctTenant','mctDomain','mctAdmin','mctTestUser','mctComparisonUser'];
  let defaults={};
  if(form) defaults=Object.fromEntries(new FormData(form));
  const old=read('sc500-pe-config-v1',{});
  const migrated={};
  for(const field of [...azureFields,'rootFolder'])if(typeof old?.[field]==='string')migrated[field]=old[field];
  let config={...defaults,...migrated,...read(key,{})};
  const quote=s=>"'"+String(s).replaceAll("'","''")+"'";
  const guid=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  const upn=/^[^\s@]+@[^\s@]+$/;
  const domain=/^[a-z0-9._-]+\.onmicrosoft\.com$/i;
  const arg=(value,label,regex)=>value&&regex.test(value)?quote(value):"(Read-Host "+quote(label)+")";
  const demo=document.body.dataset.demo, env=document.body.dataset.environment||'azure';
  const progressStorageKey=(id,version)=>'sc500-pe-progress-'+id+(version?'-'+version:'');
  const selector=q('#configProfile');
  const last=read('sc500-pe-config-profile','mct');
  let profile=selector?(last==='azure'?'azure':'mct'):env;
  // Only the selected alias is persisted; the real identifiers stay in the private JSON file.
  let localProfiles=null;
  const selectedTenant='copilot'; // Las prácticas MCT siempre usan el beneficio nuevo.
  const served=/^https?:$/.test(window.location.protocol);
  const localTenant=()=>localProfiles?.tenants?.copilot;
  const fileOwns=which=>which==='mct'?!!localTenant():!!localProfiles?.azure?.configured&&!localProfiles?.azure?.sameAs;
  const mask=value=>guid.test(value||'')?String(value).slice(0,4)+'****-****-****-****-********'+String(value).slice(-4):'Sin configurar';
  const visibleCommand=s=>s.replace(/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/gi,m=>mask(m));
  const summary=which=>{
    if(served&&!localProfiles)return 'Perfil privado pendiente de cargar; no se reutiliza la configuración antigua del navegador.';
    if(which==='mct'&&fileOwns('mct')){
      const p=localTenant();
      return `TENANT COPILOT MCT | ID: ${p.maskedId} | Admin: ${p.admin} | Test: ${p.testUser||'sin configurar'} | Comparación: ${p.comparisonUser||'opcional'}`;
    }
    if(which==='azure'&&fileOwns('azure')){
      const a=localProfiles.azure;
      return `TENANT AZURE | Directorio: ${a.domain||'verificar en Entra'} | Tenant: ${a.maskedId} | Suscripción: ${a.maskedSubscriptionId} | Cuenta: ${a.admin||'verificar al iniciar sesión'}`;
    }
    if(which==='old'){
      const p=localProfiles?.tenants?.antiguo;
      return p?`TENANT ANTIGUO (AB-650) | ID: ${p.maskedId} | Admin: ${p.admin} | Solo consulta`:'TENANT ANTIGUO (AB-650) · Sin configurar';
    }
    if(which==='azure'&&localProfiles)return localProfiles.azure?.reason==='conflict'||localProfiles.azure?.sameAs?'TENANT AZURE · CONFIGURACIÓN EN CONFLICTO: corrige el archivo; no se usa otro directorio.':'TENANT AZURE · pendiente de guardar la suscripción independiente.';
    return which==='mct'?`Tenant MCT (manual): ${mask(config.mctTenant)} | Admin: ${config.mctAdmin||'sin configurar'} | Test: ${config.mctTestUser||'sin configurar'} | Comparación: ${config.mctComparisonUser||'opcional'}`:`Tenant Azure: ${mask(config.tenant)} | Suscripción: ${mask(config.subscription)} | Cuenta: ${config.azureAdmin||'verificar al iniciar sesión'}`;
  };
  const sameTenant=()=>((guid.test(config.tenant||'')&&guid.test(config.mctTenant||'')&&config.tenant.toLowerCase()===config.mctTenant.toLowerCase())||(config.domain&&config.mctDomain&&config.domain.toLowerCase()===config.mctDomain.toLowerCase()));
  const tenantLabel=which=>{
    if(which==='mct')return 'TENANT COPILOT MCT';
    if(fileOwns('azure'))return 'TENANT AZURE';
    if(localProfiles?.azure?.reason==='conflict'||localProfiles?.azure?.sameAs)return 'TENANT AZURE · CORREGIR';
    return 'TENANT AZURE · CONFIGURAR';
  };
  const renderTenantLabels=()=>{
    qa('[data-tenant-label]').forEach(el=>{
      const which=el.dataset.tenantLabel;
      const label=tenantLabel(which);
      const count=el.dataset.tenantCount;
      el.textContent=label+(count?' ('+count+')':'');
      const id=which==='mct'?(localProfiles?.tenants?.copilot?.maskedId||(!served?mask(config.mctTenant):'Sin configurar')):(fileOwns('azure')?localProfiles.azure.maskedId:(!served?mask(config.tenant):'Sin configurar'));
      el.title='Perfil requerido: '+label+' | Tenant ID: '+id+' | Verifica la sesión antes de ejecutar.';
    });
  };
  const renderContext=()=>{
    renderTenantLabels();
    qa('[data-active-context]').forEach(el=>el.textContent=summary(env)+' · Perfil fijo de esta demo; verifica la sesión antes de operar.');
    qa('[data-profile-summary]').forEach(el=>el.textContent=summary(el.dataset.profileSummary));
  };
  const command=(action,write)=>{
    const root=config.rootFolder||defaults.rootFolder;
    const prefix="Set-Location -LiteralPath "+quote(root)+"\n";
    if(served&&!localProfiles)return prefix+"throw 'No se pudo leer el archivo de perfiles privados. Recarga el archivo e inicia el servidor actualizado; no se usan valores antiguos del navegador.'";
    if(env==='azure'&&localProfiles&&!fileOwns('azure'))return prefix+"throw 'TENANT AZURE no está configurado o tiene conflicto. Guarda la suscripción independiente con Set-SC500AzureProfile.ps1 y recarga.'";
    if(env==='azure'&&!localProfiles&&sameTenant())return prefix+"throw 'TENANT AZURE coincide con MCT; no se permite usar ese contexto.'";
    if(env==='mct'&&fileOwns('mct')){
      const p=localTenant();
      const header=prefix+"$sc500Tenant = & .\\Get-SC500LocalProfile.ps1 -Profile "+quote(selectedTenant)+"\nif (-not $sc500Tenant) { throw 'Perfil privado no disponible.' }\n";
      const common=" -TenantId $sc500Tenant.tenantId -ExpectedAccount $sc500Tenant.admin";
      if(action==='jwt-local'){
        return header+"Set-Location -LiteralPath .\\demo-04-app-registration-jwt\npython -m venv .venv\n.\\.venv\\Scripts\\python.exe -m pip install -r requirements.txt\n$env:TENANT_ID = $sc500Tenant.tenantId\n$env:APP_ID = (Read-Host 'Client ID de la app del TENANT COPILOT MCT')\n.\\.venv\\Scripts\\python.exe demo_jwt.py";
      }
      const required=(demo==='14'&&action==='Inspect')||(demo==='03'&&action==='Validate');
      const base=(action==='preflight'?"& .\\Test-MCTTenant.ps1":"& .\\Invoke-SC500MCT.ps1 -Demo "+quote(demo)+" -Action "+action)+common;
      if(required&&!p.testUser)return header+"throw 'El usuario de prueba no está guardado en el archivo local. Completa testUser una vez.'";
      const useTest=required||(p.testUser&&(['00','13','22'].includes(demo)||action==='preflight'));
      let result=header+base+(useTest?" -TestUser $sc500Tenant.testUser":"");
      if(useTest&&p.comparisonUser&&(required||(demo==='00'&&action==='preflight')))result+="\n"+base+" -TestUser $sc500Tenant.comparisonUser";
      return result;
    }
    if(env==='mct'){
      const tenant=arg(config.mctTenant,'Tenant ID MCT (GUID)',guid);
      const admin=arg(config.mctAdmin,'UPN administrador MCT',upn);
      if(action==='jwt-local'){
        return prefix+"Set-Location -LiteralPath .\\demo-04-app-registration-jwt\npython -m venv .venv\n.\\.venv\\Scripts\\python.exe -m pip install -r requirements.txt\n$env:TENANT_ID = "+tenant+"\n$env:APP_ID = (Read-Host 'Client ID de la app del NUEVO MCT')\n.\\.venv\\Scripts\\python.exe demo_jwt.py";
      }
      let result=prefix+(action==='preflight'?"& .\\Test-MCTTenant.ps1":"& .\\Invoke-SC500MCT.ps1 -Demo "+quote(demo)+" -Action "+action)+" -TenantId "+tenant+" -ExpectedAccount "+admin;
      const testRequired=(demo==='14'&&action==='Inspect')||(demo==='03'&&action==='Validate');
      const withTest=testRequired||(config.mctTestUser&&upn.test(config.mctTestUser)&&(['00','13','22'].includes(demo)||action==='preflight'));
      if(withTest){
        const base=result;
        result+=" -TestUser "+arg(config.mctTestUser,'UPN usuario test MCT',upn);
        if((testRequired||demo==='00'&&action==='preflight')&&config.mctComparisonUser&&upn.test(config.mctComparisonUser)){
          result+="\n"+base.slice(prefix.length)+" -TestUser "+quote(config.mctComparisonUser);
        }
      }
      return result;
    }
    if(env==='azure'&&fileOwns('azure')){
      const a=localProfiles.azure;
      const header=prefix+"$sc500Azure = & .\\Get-SC500LocalProfile.ps1 -Profile 'azure'\nif (-not $sc500Azure) { throw 'Perfil Azure privado no disponible.' }\n";
      if(action==='login'||action==='select-subscription')return header+"& .\\Connect-SC500AzureProfile.ps1";
      const userTestAction=demo==='01'&&['TestReader','Validate'].includes(action);
      const expected=userTestAction?' -ExpectedAccount $sc500Azure.testUser':(a.admin?" -ExpectedAccount $sc500Azure.admin":"");
      const common=" -TenantId $sc500Azure.tenantId -SubscriptionId $sc500Azure.subscriptionId"+expected;
      if(action==='preflight')return header+"& .\\Test-DemoRequisitos.ps1"+common;
      if(demo==='01'&&!a.testUser)return header+"throw 'Guarda el UPN de prueba Azure en la propiedad azure.testUser del archivo local; no uses por defecto al usuario MCT.'";
      let result=header+"& .\\Invoke-SC500Demo.ps1 -Demo "+quote(demo)+" -Action "+action+common;
      if(a.location)result+=" -Location $sc500Azure.location";
      if(a.testUser)result+=" -TestUser $sc500Azure.testUser";
      if(a.domain)result+=" -TenantDomain $sc500Azure.domain";
      if(write)result+=" -Apply";
      return result;
    }
    const tenant=arg(config.tenant,'Tenant ID Azure (GUID)',guid);
    const sub=arg(config.subscription,'Subscription ID Azure (GUID)',guid);
    if(action==='login')return "az login --tenant "+tenant;
    if(action==='select-subscription')return "az account set --subscription "+sub;
    const userTestAction=demo==='01'&&['TestReader','Validate'].includes(action);
    const account=userTestAction?config.testUser:config.azureAdmin;
    const expectedAzure=account&&upn.test(account)?" -ExpectedAccount "+quote(account):"";
    if(action==='preflight')return prefix+"& .\\Test-DemoRequisitos.ps1 -TenantId "+tenant+" -SubscriptionId "+sub+expectedAzure;
    let result=prefix+"& .\\Invoke-SC500Demo.ps1 -Demo "+quote(demo)+" -Action "+action+" -TenantId "+tenant+" -SubscriptionId "+sub+expectedAzure;
    if(config.location&&/^[a-z0-9]+$/.test(config.location))result+=" -Location "+quote(config.location);
    if(demo==='01')result+=" -TestUser "+arg(config.testUser,'UPN usuario de prueba Azure',upn);
    else if(config.testUser&&upn.test(config.testUser))result+=" -TestUser "+quote(config.testUser);
    if(config.domain&&domain.test(config.domain))result+=" -TenantDomain "+quote(config.domain);
    if(write)result+=" -Apply";
    return result;
  };
  // El bloque copiado funciona desde Windows PowerShell 5.1 y PowerShell 7.
  // En una sesión 7 reutilizamos Graph; si es 5.1 iniciamos 7 y mantenemos el prompt.
  const ensurePowerShell7=body=>[
    '$sc500Step = {',
    ...body.split('\n').map(line=>'    '+line),
    '}',
    'if ($PSVersionTable.PSVersion.Major -ge 7) {',
    '    & $sc500Step',
    '} else {',
    '    $sc500Pwsh = Get-Command pwsh.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1',
    '    if (-not $sc500Pwsh) {',
    "        throw 'PowerShell 7 (pwsh.exe) no encontrado. Instala o abre PowerShell 7 y vuelve a copiar el paso.'",
    '    }',
    '    & $sc500Pwsh.Source -NoProfile -NoExit -Command ($sc500Step.ToString())',
    '}'
  ].join('\n');
  const completeCommands=new WeakMap();
  const renderCommands=()=>qa('pre[data-action]').forEach(pre=>{
    const full=ensurePowerShell7(command(pre.dataset.action,pre.dataset.write==='true'));
    completeCommands.set(pre,full);
    pre.textContent=visibleCommand(full);
  });
  const showProfile=()=>{
    qa('[data-config-profile]').forEach(el=>el.hidden=el.dataset.configProfile!==profile||!!localProfiles||served);
    const hint=q('#localProfileHint');
    if(hint){hint.hidden=!served;hint.textContent=profile==='azure'&&!fileOwns('azure')?'Guarda o corrige TENANT AZURE con Set-SC500AzureProfile.ps1 (ver PERFILES.md); no copies los datos del MCT.':'Los IDs, dominio y usuarios se leen del archivo privado; aquí solo se aplica la carpeta local.';}
    for(const name of ['tenant','subscription','mctTenant']){
      const input=form?.elements.namedItem(name);
      if(input){input.type='password';input.autocomplete='off'}
    }
    if(selector)selector.value=profile;
  };
  const populate=()=>{if(form)for(const [k,v]of Object.entries(config))if(form.elements.namedItem(k))form.elements.namedItem(k).value=v;showProfile();renderCommands();renderContext()};
  populate();
  // The Python server sends only masked summaries. The actual GUIDs are read
  // from the local file by PowerShell when you execute a copied block.
  const main=q('main');
  if(main){
    const panel=document.createElement('section');
    panel.className='tenant-file-panel';
    panel.innerHTML='<div class="sectiontop"><div><h2>Tres tenants independientes</h2><p>El entorno requerido por la demo se selecciona automáticamente. El antiguo queda reservado para consulta.</p></div><button type="button" class="secondary tenant-reload">Recargar archivo</button></div><div class="tenant-choice-grid"><div class="tenant-choice" data-tenant-card="copilot"><b>TENANT COPILOT MCT</b><span class="tenant-choice-id">Sin configurar</span><span class="tenant-choice-users">6 demos + Lab 00</span><span class="tenant-use">Microsoft 365 / Graph</span></div><div class="tenant-choice" data-tenant-card="antiguo"><b>TENANT ANTIGUO (AB-650)</b><span class="tenant-choice-id">Sin configurar</span><span class="tenant-choice-users">Solo consulta</span><button type="button" class="secondary old-query-toggle" aria-expanded="false" disabled>Consultar perfil antiguo</button></div><div class="tenant-choice" data-tenant-card="azure"><b>TENANT AZURE</b><span class="tenant-choice-id">Sin configurar</span><span class="tenant-choice-users">20 demos Azure</span><span class="tenant-use">Azure CLI / ARM</span></div></div><div class="old-query" hidden><p class="note">Consulta de solo lectura independiente; no cambia el perfil de ningún demo.</p><div class="codebox"><div class="code-top"><button class="copy" type="button">Copiar comando</button><span class="copy-status" role="status"></span></div><pre></pre></div></div><p class="tenant-file-status" role="status">Buscando archivo privado…</p>';
    main.insertBefore(panel,main.firstChild);
    const cards=qa('[data-tenant-card]',panel),oldToggle=q('.old-query-toggle',panel),oldQuery=q('.old-query',panel);
    const status=q('.tenant-file-status',panel);
    const updatePanel=()=>{
      for(const card of cards){
        const k=card.dataset.tenantCard,p=k==='azure'?(fileOwns('azure')?localProfiles.azure:null):localProfiles?.tenants?.[k];
        const active=demo?(env==='azure'?k==='azure':k==='copilot'):k==='copilot'||k==='azure';
        card.classList.toggle('required-profile',active);
        q('.tenant-choice-id',card).textContent=p?.maskedId||'Sin configurar';
        q('.tenant-choice-users',card).textContent=p?(k==='azure'?`Directorio: ${p.domain||'verificar en Entra'} | Suscripción: ${p.maskedSubscriptionId} | Cuenta: ${p.admin||'verificar'} | Prueba: ${p.testUser||'pendiente'}`:`Dominio: ${p.domain||'sin configurar'} | Admin: ${p.admin} | Prueba: ${p.testUser||'no configurada'}`):(k==='azure'?(localProfiles?.azure?.reason==='conflict'||localProfiles?.azure?.sameAs?'Conflicto: Azure no puede ser el mismo directorio de M365.':'Pendiente de guardar la suscripción independiente.'):k==='copilot'?'6 demos + Lab 00':'Conservar · solo consulta');
      }
      oldToggle.disabled=!localProfiles?.tenants?.antiguo;
      if(!oldToggle.disabled){
        const root=config.rootFolder||defaults.rootFolder;
        const body="Set-Location -LiteralPath "+quote(root)+"\n$old = & .\\Get-SC500LocalProfile.ps1 -Profile 'antiguo'\n& .\\Test-MCTTenant.ps1 -TenantId $old.tenantId -ExpectedAccount $old.admin";
        q('pre',oldQuery).textContent=ensurePowerShell7(body);
      }else{oldQuery.hidden=true;oldToggle.setAttribute('aria-expanded','false')}
      if(localProfiles)status.textContent='Archivo privado cargado · '+(demo?'Perfil automático para este demo: '+tenantLabel(env)+'. ':'Los demos seleccionan automáticamente su directorio. ')+(fileOwns('azure')?'TENANT AZURE configurado.':'Configura TENANT AZURE con Set-SC500AzureProfile.ps1. No se utilizarán los valores anteriores del navegador.');
      populate();
    };
    const reload=async()=>{
      status.textContent='Leyendo perfiles locales…';
      try{
        if(!/^https?:$/.test(window.location.protocol))throw Error('file-protocol');
        const response=await fetch('/__sc500/profiles',{cache:'no-store',credentials:'same-origin'});
        if(!response.ok)throw Error('HTTP '+response.status);
        let data;
        try{data=await response.json()}catch{throw Error('invalid-response')}
        localProfiles=data.available&&data.tenants?.copilot&&data.tenants?.antiguo?data:null;
        if(!localProfiles){
          status.textContent=data.reason==='invalid'?'Archivo inválido. Revisa profiles.json (JSON y perfiles completos); no lo sobrescribas automáticamente.'
            :data.reason==='unreadable'?'El servidor no tiene permiso para leer profiles.json. Inícialo con tu misma cuenta de Windows.'
            :data.reason==='missing'?'El servidor no encuentra profiles.json en el perfil de Windows que lo ejecuta. Comprueba la ruta que imprime su consola y tu usuario de Windows.'
            :'Respuesta de perfiles incompleta. Reinicia el servidor actualizado.';
        }
      }catch(err){
        localProfiles=null;
        const reason=err?.message||'';
        status.textContent=reason==='HTTP 404'||reason==='invalid-response'
          ?'El servidor no ofrece el lector de perfiles (versión anterior o respuesta incorrecta). Ejecuta Restart-SC500Server.ps1 y recarga con Ctrl+F5.'
          :reason==='HTTP 403'?'Acceso local rechazado. Abre http://127.0.0.1:8500/index.html y recarga.'
          :reason==='file-protocol'?'Estás abriendo el HTML como archivo. Usa Start-SC500.cmd con Python y abre http://127.0.0.1:8500/index.html.'
          :'No se pudo conectar al lector de perfiles'+(reason.startsWith('HTTP ')?' ('+reason+')':'')+'. Comprueba el servidor actualizado con Restart-SC500Server.ps1; reinicia el servidor para cargar la configuración privada.';
      }
      updatePanel();
    };
    oldToggle.addEventListener('click',()=>{oldQuery.hidden=!oldQuery.hidden;oldToggle.setAttribute('aria-expanded',String(!oldQuery.hidden));});
    q('.tenant-reload',panel).addEventListener('click',reload);
    reload();
  }
  if(form){
    if(selector)selector.addEventListener('change',()=>{
      // Do not silently copy/overwrite the other tenant profile.
      profile=selector.value==='mct'?'mct':'azure';save('sc500-pe-config-profile',profile);populate();
      q('#configStatus').textContent='Editando perfil '+(profile==='mct'?'Tenant MCT':'Azure')+'. Aplica para guardar; los comandos de cada demo usan su perfil asignado.';
    });
    form.addEventListener('submit',e=>{
      e.preventDefault();
      const values=Object.fromEntries(Array.from(new FormData(form),([k,v])=>[k,String(v).trim()]));
      const status=q('#configStatus');
      if(served||localProfiles){
        if(!values.rootFolder){status.textContent='Indica la carpeta local del curso.';return}
        config.rootFolder=values.rootFolder;save(key,config);populate();
        status.textContent='Carpeta aplicada. Los IDs y usuarios se leen del archivo privado; no se editan desde el formulario.';
        return;
      }
      if(profile==='azure'){
        if((values.tenant&&!guid.test(values.tenant))||(values.subscription&&!guid.test(values.subscription))){status.textContent='GUID incorrecto. Corrige Tenant ID Azure o Subscription ID.';return}
        if(values.location&&!/^[a-z0-9]+$/.test(values.location)){status.textContent='La región debe ser el nombre CLI (p. ej. eastus2).';return}
        if(values.domain&&!domain.test(values.domain)){status.textContent='Dominio .onmicrosoft.com incorrecto.';return}
        if(values.testUser&&!upn.test(values.testUser)){status.textContent='UPN de prueba Azure inválido.';return}
        if(values.azureAdmin&&!upn.test(values.azureAdmin)){status.textContent='UPN de cuenta Azure inválido.';return}
      }else{
        if(values.mctTenant&&!guid.test(values.mctTenant)){status.textContent='Tenant ID MCT debe ser GUID.';return}
        if(values.mctDomain&&!domain.test(values.mctDomain)){status.textContent='Dominio MCT .onmicrosoft.com incorrecto.';return}
        if((values.mctAdmin&&!upn.test(values.mctAdmin))||(values.mctTestUser&&!upn.test(values.mctTestUser))){status.textContent='UPN MCT inválido.';return}
        if(values.mctComparisonUser&&!upn.test(values.mctComparisonUser)){status.textContent='UPN de comparación MCT inválido.';return}
        const users=[values.mctAdmin,values.mctTestUser,values.mctComparisonUser].filter(Boolean).map(x=>x.toLowerCase());
        if(new Set(users).size!==users.length){status.textContent='Administrador y usuarios de prueba MCT deben ser cuentas distintas.';return}
      }
      if(!values.rootFolder){status.textContent='Indica la carpeta local del curso.';return}
      for(const k of profile==='mct'?mctFields:azureFields)config[k]=values[k]||'';
      config.rootFolder=values.rootFolder;
      const stored=save(key,config);populate();status.textContent=(profile==='mct'?'Perfil Tenant MCT':'Perfil Azure')+(stored?' aplicado y guardado en este navegador. El otro perfil no fue modificado.':' aplicado en esta página. Almacenamiento no disponible.');
    });
    q('#clearConfig')?.addEventListener('click',()=>{
      if(served||localProfiles){q('#configStatus').textContent='Perfil del archivo privado: no se borra desde el navegador. Edita el archivo local de forma explícita.';return}
      if(!confirm('¿Restablecer únicamente el perfil '+(profile==='mct'?'Tenant MCT':'Azure')+'?'))return;
      for(const k of profile==='mct'?mctFields:azureFields)config[k]=defaults[k]||'';
      save(key,config);populate();q('#configStatus').textContent='Perfil restablecido. El otro perfil quedó intacto.';
    });
  }
  qa('button.copy').forEach(btn=>btn.addEventListener('click',async()=>{
    const pre=q('pre',btn.closest('.codebox')),status=q('.copy-status',btn.closest('.codebox'));
    const full=completeCommands.get(pre)||pre.textContent;
    try {await navigator.clipboard.writeText(full);status.textContent='Copiado ✓';}
    catch {
      if(full!==pre.textContent){status.textContent='Copia bloqueada por el navegador. Abre Start-SC500.cmd para copiar los parámetros reales sin mostrarlos.';return}
      const range=document.createRange();range.selectNodeContents(pre);const sel=window.getSelection();sel.removeAllRanges();sel.addRange(range);status.textContent='Texto seleccionado; presiona Ctrl+C.';
    }
  }));
  if(document.body.dataset.index){
    const cards=qa('.lab-card'),groups=qa('.class-group');let done=0,total=0;
    qa('[data-status]').forEach(el=>{const n=Number(el.dataset.total);const marks=read(progressStorageKey(el.dataset.status,el.dataset.progressVersion),[]);const d=Array.isArray(marks)?Math.min(n,marks.filter(Boolean).length):0;el.textContent=d+'/'+n;done+=d;total+=n;});
    q('#totalDone').textContent=done+'/'+total;
    const filter=()=>{const term=q('#search').value.trim().toLowerCase(),cl=q('#classFilter').value,envFilter=q('#environmentFilter').value;let shown=0;groups.forEach(g=>{const applies=cl==='all'||g.dataset.cl===cl;let count=0;qa('.lab-card',g).forEach(c=>{c.hidden=!applies||!c.dataset.search.includes(term)||(envFilter!=='all'&&c.dataset.environment!==envFilter);if(!c.hidden)count++});g.hidden=count===0;shown+=count});q('#resultCount').textContent=shown+' de '+cards.length+' demos';};
    q('#search').addEventListener('input',filter);q('#classFilter').addEventListener('change',filter);q('#environmentFilter').addEventListener('change',filter);filter();
    return;
  }
  if(!demo)return;
  const steps=qa('.step'),boxes=qa('.done'),nav=q('#stepNav'),progressKey=progressStorageKey(demo,document.body.dataset.progressVersion);
  const marks=read(progressKey,[]);
  boxes.forEach((b,i)=>{b.checked=Array.isArray(marks)&&!!marks[i]});
  const targetStep=steps.findIndex(s=>'#'+s.id===location.hash);
  let current=targetStep>=0?targetStep:Math.max(0,boxes.findIndex(b=>!b.checked)),all=false,technical=false;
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
