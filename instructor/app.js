import {unitForLesson,addLevel,removeOption,appendOption,validateImport} from './authoring.mjs';
const $=id=>document.getElementById(id);let auth=JSON.parse(sessionStorage.getItem('ptcAuth')||'null');let selectedClass,selectedCampaign,draft,version=0,li=0,qi=0,dirty=false,campaignPublished=false;
const local=['127.0.0.1','localhost'].includes(location.hostname);
const defaults={apiKey:local?'demo-key':'',apiUrl:local?'http://127.0.0.1:5001/demo-playtocode/us-central1/api':'/api',emulator:local,...window.PLAYTOCODE_CONFIG};
const config=JSON.parse(localStorage.getItem('ptcConfig')||JSON.stringify(defaults));
$('apiKey').value=config.apiKey;$('apiUrl').value=config.apiUrl;$('emulator').checked=config.emulator;
function notice(t,error=false){$('notice').textContent=t;$('notice').className=error?'error':'';}
async function run(fn){try{await fn();}catch(e){notice(e.message,true);}}
const authBase=()=>config.emulator?'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1':'https://identitytoolkit.googleapis.com/v1';
async function identity(action,data){const r=await fetch(`${authBase()}/accounts:${action}?key=${encodeURIComponent(config.apiKey)}`,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)});const j=await r.json();if(!r.ok)throw Error(j.error?.message||'Sign in failed');return j;}
async function token(){if(!auth)throw Error('Sign in first');if(Date.now()<auth.expires)return auth.idToken;const base=config.emulator?'http://127.0.0.1:9099/securetoken.googleapis.com/v1/token':'https://securetoken.googleapis.com/v1/token';const r=await fetch(`${base}?key=${encodeURIComponent(config.apiKey)}`,{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:new URLSearchParams({grant_type:'refresh_token',refresh_token:auth.refreshToken})});const j=await r.json();if(!r.ok){signout();throw Error('Please sign in again');}auth={...auth,idToken:j.id_token,refreshToken:j.refresh_token,expires:Date.now()+3500000};sessionStorage.setItem('ptcAuth',JSON.stringify(auth));return auth.idToken;}
async function api(path,method='GET',body){const r=await fetch(config.apiUrl+path,{method,headers:{Authorization:'Bearer '+await token(),'Content-Type':'application/json'},body:body===undefined?undefined:JSON.stringify(body)});const j=await r.json();if(!r.ok)throw Error(j.error||'Request failed');return j;}
$('connect').onclick=()=>{Object.assign(config,{apiKey:$('apiKey').value.trim(),apiUrl:$('apiUrl').value.trim().replace(/\/$/,''),emulator:$('emulator').checked});localStorage.setItem('ptcConfig',JSON.stringify(config));notice('Connection saved.');};
$('auth').onsubmit=e=>{e.preventDefault();run(async()=>{const j=await identity('signInWithPassword',{email:$('email').value,password:$('password').value,returnSecureToken:true});auth={idToken:j.idToken,refreshToken:j.refreshToken,expires:Date.now()+3500000};sessionStorage.setItem('ptcAuth',JSON.stringify(auth));$('password').value='';await openStudio();});};
$('reset').onclick=()=>run(async()=>{await identity('sendOobCode',{requestType:'PASSWORD_RESET',email:$('email').value});notice('Password reset requested. Check your email (or the emulator terminal for local accounts).');});
function signout(){auth=null;sessionStorage.removeItem('ptcAuth');$('studio').hidden=true;$('login').hidden=false;$('signout').hidden=true;} $('signout').onclick=signout;
async function openStudio(){const p=await api('/me');if(p.role!=='instructor')throw Error('This account is not an instructor. Ask the project administrator to grant instructor access.');$('login').hidden=true;$('studio').hidden=false;$('signout').hidden=false;await loadClasses();notice('Welcome, '+p.name);}
function button(label,fn){const b=document.createElement('button');b.textContent=label;b.onclick=()=>run(fn);return b;}
async function loadClasses(){const rows=await api('/classes');$('classes').replaceChildren(...rows.map(c=>button(c.title,()=>chooseClass(c))));}
$('newClass').onsubmit=e=>{e.preventDefault();run(async()=>{const c=await api('/classes','POST',{title:$('classTitle').value});$('classTitle').value='';await loadClasses();await chooseClass(c);});};
async function chooseClass(c){if(dirty&&!confirm('Discard unsaved edits?'))return;selectedClass=c.id;selectedCampaign=null;draft=null;dirty=false;campaignPublished=false;$('deleteClass').hidden=false;$('lobby').textContent='Lobby code: '+c.code;$('newCampaign').hidden=false;$('editor').hidden=true;$('empty').hidden=false;await loadCampaigns();}
function schedule(){
  const week=$('week'),date=$('releaseAt');
  if(!week.reportValidity()||!date.reportValidity())throw Error('Check the release settings.');
  return {week:week.value?week.valueAsNumber:null,releaseAt:date.value?new Date(date.value).getTime():null};
}
function timing(){
  const date=$('releaseAt').value;
  const future=date && new Date(date).getTime()>Date.now();
  $('timing').textContent=future?'Scheduled release on '+new Date(date).toLocaleString()+' after publication.':'Visible immediately when published.';
  $('publish').textContent=future?'Schedule':'Publish';
}
function setupRelease(value={}){
  $('week').value=value.week??'';
  const date=new Date(value.releaseAt);
  $('releaseAt').value=value.releaseAt?new Date(date.getTime()-date.getTimezoneOffset()*60000).toISOString().slice(0,16):'';
  $('report').open=false;
  $('progress').replaceChildren();
  timing();
}
for(const field of ['week','releaseAt'])$(field).oninput=timing;
async function progress(){
  const id=selectedCampaign,room=selectedClass,output=$('progress');
  if(!version){output.textContent='Save the draft to start tracking this version.';return;}
  output.textContent='Loading progress…';
  const data=await api(`/classes/${room}/campaigns/${id}/progress`);
  if(id!==selectedCampaign||room!==selectedClass||data.version!==version)return;
  output.replaceChildren();
  function line(tag,copy){
    const node=document.createElement(tag);node.textContent=copy;output.append(node);return node;
  }
  line('h3',data.finished+' of '+data.enrolled+' learners finished version '+data.version);
  for(const level of data.levels){
    line('p',level.title+' · '+level.done+' of '+data.enrolled);
    const bar=line('progress','');bar.max=data.enrolled||1;bar.value=level.done;
    bar.setAttribute('aria-label',level.title+' completion');
  }
  line('h3','Most missed on the first try');
  if(!data.difficulties.length)line('p','No missed questions recorded for this version.');
  for(const q of data.difficulties){
    line('strong',q.lesson+' · Question '+q.number+' · '+q.missed+' of '+q.attempted+' missed');
    line('p',q.prompt);
  }
}
$('refreshProgress').onclick=()=>run(progress);
$('report').ontoggle=()=>{if($('report').open)run(progress);};
async function loadCampaigns(){const rows=await api(`/classes/${selectedClass}/campaigns`);$('campaigns').replaceChildren(...rows.map(c=>button(`${c.title} · ${c.published?(c.releaseAt>Date.now()?'Scheduled':'Published'):'Draft'}`,()=>loadCampaign(c.id))));}
const uid=p=>p+'-'+crypto.randomUUID();
function newQuestion(){return {id:uid('q'),type:'choice',prompt:'Enter the question',code:null,options:['First option','Second option','Third option','Fourth option'],answer:0,hint:'Add a helpful hint',explanation:'Explain why the correct answer works',optionFeedback:['Explain option 1','Explain option 2','Explain option 3','Explain option 4']};}
function newLesson(){return {id:uid('lesson'),title:'New level',description:'Practice this concept',intro:'Explain the concept before practice',example:'',concepts:[],questions:[newQuestion()]};}
$('newCampaign').onclick=()=>{if(dirty&&!confirm('Discard unsaved edits?'))return;$('conversion').textContent='';setupRelease();selectedCampaign=uid('week');draft={schemaVersion:1,id:selectedCampaign,title:'Weekly practice',units:[{id:uid('unit'),title:'This week',description:'Lecture practice',lessons:[newLesson()]}]};version=0;li=qi=0;dirty=true;campaignPublished=false;render();};
async function loadCampaign(id){if(dirty&&!confirm('Discard unsaved edits?'))return;const j=await api(`/classes/${selectedClass}/campaigns/${id}`);$('conversion').textContent='';selectedCampaign=id;setupRelease(j);draft=j.content;version=j.version;li=qi=0;dirty=false;render(j.published);}
function lessons(){return draft.units.flatMap(u=>u.lessons);}function lesson(){return lessons()[li];}function question(){return lesson().questions[qi];}
function fillSelect(el,items,index){el.replaceChildren(...items.map((v,i)=>{const o=document.createElement('option');o.value=i;o.textContent=v;return o;}));el.value=index;}
function render(published=campaignPublished){campaignPublished=published;$('editor').hidden=false;$('empty').hidden=true;$('title').value=draft.title;$('unitTitle').value=unitForLesson(draft,lesson()).title;fillSelect($('lessonSelect'),lessons().map(l=>l.title),li);const l=lesson();for(const k of ['description','intro','example'])$(k).value=l[k];$('lessonTitle').value=l.title;$('concepts').value=l.concepts.join(', ');fillSelect($('questionSelect'),l.questions.map((q,i)=>`${i+1}. ${q.prompt.slice(0,40)}`),qi);const q=question();for(const k of ['type','prompt','hint','explanation'])$(k).value=q[k];$('code').value=q.code||'';fillSelect($('answer'),q.options.map((_,i)=>`Option ${i+1}`),q.answer||0);$('correctOrder').value=(q.correctOrder||q.options.map((_,i)=>i)).map(i=>i+1).join(',');$('answerLabel').hidden=q.type==='order';$('orderLabel').hidden=q.type!=='order';renderOptions();$('status').textContent=`${published?($('releaseAt').value&&new Date($('releaseAt').value)>new Date()?'Scheduled':'Published'):'Draft'} · version ${version}${dirty?' · Unsaved changes':''}`;$('json').value=JSON.stringify(draft,null,2);preview();}
function renderOptions(){const q=question();$('options').replaceChildren(...q.options.map((v,i)=>{const d=document.createElement('div');d.className='option';const a=document.createElement('textarea');a.value=v;a.setAttribute('aria-label',`Option ${i+1}`);a.oninput=()=>{q.options[i]=a.value;changed();};const f=document.createElement('textarea');f.value=q.optionFeedback?.[i]||'';f.setAttribute('aria-label',`Feedback for option ${i+1}`);f.oninput=()=>{q.optionFeedback??=q.options.map(()=>'');q.optionFeedback[i]=f.value;changed();};const rm=button('Remove',async()=>{if(q.options.length<=2)throw Error('Keep at least two options');removeOption(q,i);dirty=true;render();});d.append(a,f,rm);return d;}));}
function changed(){dirty=true;$('status').textContent=`${campaignPublished?'Published':'Draft'} · version ${version} · Unsaved changes`;$('json').value=JSON.stringify(draft,null,2);preview();}
for(const k of ['prompt','hint','explanation','type'])$(k).oninput=()=>{question()[k]=$(k).value;if(k==='type'){if(question().type==='order'){question().correctOrder=question().options.map((_,i)=>i);delete question().answer;}else{question().answer=0;delete question().correctOrder;}render();}changed();};
$('code').oninput=()=>{question().code=$('code').value||null;changed();};$('answer').onchange=()=>{question().answer=Number($('answer').value);changed();};$('correctOrder').oninput=()=>{question().correctOrder=$('correctOrder').value.split(',').map(v=>Number(v.trim())-1);changed();};
for(const k of ['description','intro','example'])$(k).oninput=()=>{lesson()[k]=$(k).value;changed();};$('title').oninput=()=>{draft.title=$('title').value;changed();};$('unitTitle').oninput=()=>{unitForLesson(draft,lesson()).title=$('unitTitle').value;changed();};$('lessonTitle').oninput=()=>{lesson().title=$('lessonTitle').value;changed();};$('concepts').oninput=()=>{lesson().concepts=$('concepts').value.split(',').map(v=>v.trim()).filter(Boolean);changed();};
$('lessonSelect').onchange=()=>{li=Number($('lessonSelect').value);qi=0;render();};$('questionSelect').onchange=()=>{qi=Number($('questionSelect').value);render();};
$('addLesson').onclick=()=>{li=addLevel(draft,lesson(),newLesson());qi=0;dirty=true;render();};$('removeLesson').onclick=()=>run(async()=>{if(lessons().length===1)throw Error('Keep at least one level');const l=lesson();for(const u of draft.units)u.lessons=u.lessons.filter(x=>x!==l);draft.units=draft.units.filter(u=>u.lessons.length);li=qi=0;dirty=true;render();});
$('addQuestion').onclick=()=>{lesson().questions.push(newQuestion());qi=lesson().questions.length-1;dirty=true;render();};$('removeQuestion').onclick=()=>run(async()=>{if(lesson().questions.length===1)throw Error('Keep at least one question');lesson().questions.splice(qi,1);qi=0;dirty=true;render();});$('addOption').onclick=()=>run(async()=>{const q=question();if(q.options.length===8)throw Error('Maximum eight options');appendOption(q);dirty=true;render();});
function preview(){const q=question();const title=document.createElement('p');title.textContent=q.prompt;const code=document.createElement('pre');code.textContent=q.code||'';const feedback=document.createElement('p');const options=q.options.map((v,i)=>button(v,async()=>{feedback.textContent=q.type==='order'?'Correct order: '+q.correctOrder?.map(i=>i+1).join(', '):(i===q.answer?'Correct. ':'Try again. ')+(q.optionFeedback?.[i]||q.explanation);}));$('preview').replaceChildren(title,code,...options,feedback);}
$('upload').onchange=()=>run(async()=>{const f=$('upload').files[0];if(!f)return;if(f.size>850000)throw Error('File must be smaller than 850 KB');const j=JSON.parse(await f.text());validateImport(j);if(dirty&&!confirm('Replace your unsaved edits with this file?')){$('upload').value='';return;}draft=j;li=qi=0;dirty=true;render();notice('Imported. Review every level and save the draft before publishing.');});
$('applyJson').onclick=()=>run(async()=>{const j=JSON.parse($('json').value);validateImport(j);draft=j;li=qi=0;dirty=true;render();});
$('save').onclick=()=>run(async()=>{const j=await api(`/classes/${selectedClass}/campaigns/${selectedCampaign}`,'PUT',{content:draft,version,...schedule()});setupRelease(j);draft=j.content;version=j.version;dirty=false;render(false);await loadCampaigns();notice('Draft saved. It is private until published.');});
for(const [id,published] of [['publish',true],['unpublish',false]])$(id).onclick=()=>run(async()=>{if(dirty)throw Error('Save your edits first');await api(`/classes/${selectedClass}/campaigns/${selectedCampaign}/publish`,'POST',{version,published,...schedule()});render(published);await loadCampaigns();notice(published?(schedule().releaseAt>Date.now()?'Scheduled for '+new Date(schedule().releaseAt).toLocaleString():'Published to enrolled students.'):'Campaign unpublished.');});
$('export').onclick=()=>{const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(draft,null,2)],{type:'application/json'}));a.download='campaign.json';a.click();URL.revokeObjectURL(a.href);};
window.addEventListener('beforeunload',e=>{if(dirty){e.preventDefault();e.returnValue='';}});if(auth)run(openStudio);
$('sourceUpload').onchange=()=>run(async()=>{const f=$('sourceUpload').files[0];if(!f)return;if(f.size>8*1024*1024)throw Error('Assignment must be smaller than 8 MB');const bytes=new Uint8Array(await f.arrayBuffer());let binary='';for(let i=0;i<bytes.length;i+=8192)binary+=String.fromCharCode(...bytes.subarray(i,i+8192));await api(`/classes/${selectedClass}/campaigns/${selectedCampaign}/source`,'POST',{name:f.name,base64:btoa(binary)});notice('Original assignment attached. It is visible only to the class instructor.');});
$('generate').onclick=()=>run(async()=>{
  const original=JSON.stringify(draft), target=selectedCampaign, lobby=selectedClass;
  const result=await api(`/classes/${lobby}/campaigns/${target}/generate`,'POST',{});
  if(lobby!==selectedClass||target!==selectedCampaign||original!==JSON.stringify(draft))throw Error('The editor changed. Generate again.');
  validateImport(result.content);
  const levels=result.content.units.flatMap(u=>u.lessons);
  const summary=levels.length+' levels, '+levels.reduce((n,l)=>n+l.questions.length,0)+' questions.'+
    (result.skipped.length?' Skipped exercises by position: '+result.skipped.join(', ')+'. Add them manually.':'');
  if(!confirm(summary+' Replace the current editor contents? Saved work stays unchanged until you save.'))return;
  draft=result.content;li=qi=0;dirty=true;render();
  $('conversion').textContent=summary;
  notice('Review the draft before saving and publishing.');
});
$('downloadSource').onclick=()=>run(async()=>{const j=await api(`/classes/${selectedClass}/campaigns/${selectedCampaign}/source`);const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([Uint8Array.from(atob(j.base64),c=>c.charCodeAt(0))]));a.download=j.name;a.click();URL.revokeObjectURL(a.href);});

$('deleteClass').onclick=()=>run(async()=>{if(!confirm('Permanently delete this class, its campaigns and original assignment files?'))return;await api(`/classes/${selectedClass}`,'DELETE');selectedClass=null;dirty=false;$('editor').hidden=true;$('empty').hidden=false;$('newCampaign').hidden=true;$('deleteClass').hidden=true;$('lobby').textContent='';$('campaigns').replaceChildren();await loadClasses();notice('Class deleted.');});

