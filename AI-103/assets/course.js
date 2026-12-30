"use strict";
const PREFIX="AI103.v1.", $=(q,root=document)=>root.querySelector(q), $$=(q,root=document)=>Array.from(root.querySelectorAll(q));
const label={preparada:"Preparada · sin ejecutar","en-prueba":"En prueba",validada:"Validada por instructor",pendiente:"Pendiente"};
const initialState=id=>({status:["00","01"].includes(id)?"preparada":"pendiente",evidence:""});
function readState(id){try{return JSON.parse(localStorage.getItem(PREFIX+id)||"null")||initialState(id)}catch{return initialState(id)}}
function writeState(id, value){try{localStorage.setItem(PREFIX+id,JSON.stringify(value));return true}catch{return false}}
function showStatus(el,id){const state=readState(id);el.textContent=label[state.status]||label.preparada;el.dataset.kind=state.status}
function copyText(t){if(navigator.clipboard&&window.isSecureContext){return navigator.clipboard.writeText(t).catch(()=>fallback(t))}return fallback(t)}
function fallback(t){const ta=document.createElement("textarea");ta.value=t;ta.style.position="fixed";ta.style.left="-9999px";document.body.append(ta);ta.select();let ok=false;try{ok=document.execCommand("copy")}finally{ta.remove()}return ok?Promise.resolve():Promise.reject(Error("No se pudo copiar"))}
for(const pre of $$("pre[data-copy]")){
  if(pre.closest(".codebox"))continue;
  const box=document.createElement("div");box.className="codebox";
  const bar=document.createElement("div");bar.className="codehead";
  const btn=document.createElement("button");btn.type="button";btn.textContent="Copiar bloque";
  const status=document.createElement("span");status.className="copy-status";status.setAttribute("role","status");
  bar.append(btn,status);pre.before(box);box.append(bar,pre);
  btn.addEventListener("click",async()=>{
    const text=pre.querySelector("code")?.textContent??pre.textContent;
    if(/\baz\s+(group\s+delete|.*\bdelete\b|.*\bpurge\b|role\s+assignment\s+create|provider\s+register|account\s+set|login)|\bkubectl\s+delete|\bDROP\s+(TABLE|DATABASE|INDEX)\b/i.test(text)&&!window.confirm("Bloque con cambios o eliminación. Revisa el alcance del laboratorio y el contexto antes de pegar. ¿Copiar?"))return;
    try{await copyText(text);status.textContent="Copiado"}catch{status.textContent="Selecciona y copia manualmente"}
  });
}
const profileNames={azure:"TENANT AZURE",copilot:"TENANT COPILOT MCT (nuevo)",antiguo:"TENANT ANTIGUO (AB-650)"};
async function profiles(){
  const targets=$$("[data-profile-summary]");if(!targets.length)return;
  try{
    if(location.protocol!=="http:"||location.hostname!=="127.0.0.1")throw Error("inicia el servidor local");
    const res=await fetch("/__ai103/profiles",{cache:"no-store"});if(!res.ok)throw Error("servidor");
    const data=await res.json();
    for(const el of targets){const p=data.profiles?.[el.dataset.profileSummary];el.textContent=p?.configured?("Configurado · "+p.maskedId+(p.maskedSubscriptionId?" · "+p.maskedSubscriptionId:"")+(p.region?" · "+p.region:"")):"No configurado / conflicto. Consulta perfiles de SC-500."}
  }catch{for(const el of targets)el.textContent="Sin comprobar · inicia Start-AI103.cmd con tu cuenta Windows."}
}
profiles();
const profileSelect=$("#profileSelect");
if(profileSelect){const update=()=>{for(const tile of $$(".environment-tile"))tile.classList.toggle("selected",tile.dataset.profile===profileSelect.value);$("#profileNote").textContent=profileSelect.value==="azure"?"TENANT AZURE es el único perfil de ejecución para este curso. Verifica cuenta, tenant, suscripción y región.":"Perfil de consulta; no ejecuta laboratorios Azure ni cambia la sesión."};profileSelect.addEventListener("change",update);update()}
const cards=$$("[data-card]");
if(cards.length){
 const search=$("#search"), classFilter=$("#classFilter"), topicFilter=$("#topicFilter"), tenantFilter=$("#tenantFilter"), stateFilter=$("#stateFilter"), count=$("#count"), viewer=$("#viewer"), frame=$("#labFrame");
 let active=-1;
 function render(){let visible=0,validated=0;for(const c of cards){const state=readState(c.dataset.id);showStatus($(".status",c),c.dataset.id);if(state.status==="validada")validated++;
   const query=search.value.trim().toLocaleLowerCase("es");const match=(!query||c.dataset.search.toLocaleLowerCase("es").includes(query))&&(classFilter.value==="all"||c.dataset.day===classFilter.value)&&(topicFilter.value==="all"||c.dataset.topic===topicFilter.value)&&(tenantFilter.value==="all"||c.dataset.tenant===tenantFilter.value)&&(stateFilter.value==="all"||state.status===stateFilter.value);
   c.hidden=!match;if(match)visible++;
 }for(const group of $$("[data-day-group]"))group.hidden=!$("[data-card]:not([hidden])",group);count.textContent=visible+" de "+cards.length+" laboratorios";$("#validatedCount").textContent=validated+"/"+cards.length;$("#empty").hidden=visible!==0}
 for(const x of [search,classFilter,topicFilter,tenantFilter,stateFilter])x.addEventListener(x===search?"input":"change",render);
 function openLab(idx){if(idx<0||idx>=cards.length)return;active=idx;const card=cards[idx];viewer.hidden=false;$("#viewerTitle").textContent=card.dataset.title;frame.src=card.dataset.url;$("#openNew").href=card.dataset.url;$("#prev").disabled=idx===0;$("#next").disabled=idx===cards.length-1;history.replaceState(null,"","#lab="+card.dataset.id);viewer.scrollIntoView({block:"start"});}
 frame.addEventListener("load",()=>{try{const match=frame.contentWindow.location.pathname.match(/demo-(\d{2})\.html$/);if(!match)return;const idx=cards.findIndex(c=>c.dataset.id===match[1]);if(idx<0)return;active=idx;const card=cards[idx];$("#viewerTitle").textContent=card.dataset.title;$("#openNew").href=card.dataset.url;$("#prev").disabled=idx===0;$("#next").disabled=idx===cards.length-1;history.replaceState(null,"","#lab="+card.dataset.id)}catch{}});
 for(const [idx,c] of cards.entries())$(".open",c).addEventListener("click",e=>{e.preventDefault();openLab(idx)});
 $("#prev").addEventListener("click",()=>openLab(active-1));$("#next").addEventListener("click",()=>openLab(active+1));
 $("#closeViewer").addEventListener("click",()=>{viewer.hidden=true;frame.src="about:blank";active=-1;history.replaceState(null,"",location.pathname+location.search);render()});
 $("#fullscreen").addEventListener("click",async()=>{try{if(document.fullscreenElement)await document.exitFullscreen();else await viewer.requestFullscreen()}catch{$("#viewerStatus").textContent="Usa Abrir en otra pestaña para presentar."}});
 addEventListener("storage",render);addEventListener("focus",render);render();
 const start=new URLSearchParams(location.hash.slice(1)).get("lab");if(start){const idx=cards.findIndex(c=>c.dataset.id===start);if(idx>=0)openLab(idx)}
}
const stateForm=$("#stateForm");
if(stateForm){
 const id=stateForm.dataset.lab, stateInput=$("#stateInput"), evidence=$("#evidence"), msg=$("#saveStatus"), current=readState(id);
 stateInput.value=current.status;evidence.value=current.evidence||""; const heading=$("#labStatus");if(heading)showStatus(heading,id);
 stateForm.addEventListener("submit",e=>{e.preventDefault();const note=evidence.value.trim();
 if(stateInput.value==="validada"&&(!["00","01"].includes(id)||note.length<12)){msg.textContent="Antes de validar un lab preparado, escribe evidencia concreta de la prueba (mín. 12 caracteres).";return}
 const ok=writeState(id,{status:stateInput.value,evidence:note,updated:new Date().toISOString()});if(ok&&heading)showStatus(heading,id);msg.textContent=ok?"Guardado localmente. No se ha verificado Azure desde este portal.":"No se pudo guardar en este navegador.";
 });
}
