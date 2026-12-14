import {generateAssignment} from './assignment.js';
import express from 'express';
import {randomBytes,randomUUID} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {initializeApp} from 'firebase-admin/app';
import {getAuth} from 'firebase-admin/auth';
import {getFirestore,FieldValue} from 'firebase-admin/firestore';
import {getStorage} from 'firebase-admin/storage';
import {onRequest} from 'firebase-functions/v2/https';
import {Problem,demand,text,validateCampaign,publicQuestion,publicCampaign,lessonsOf,grade,validAnswer,weekKey,dayKey,digest,storeItems,reward,emptyProfile,streak} from './domain.js';
initializeApp();const db=getFirestore();
const assignmentBucket=()=>getStorage().bucket(process.env.ASSIGNMENT_BUCKET||`${process.env.GCLOUD_PROJECT}.appspot.com`);const app=express();app.disable('x-powered-by');
const allowed=(process.env.ALLOWED_ORIGINS||'http://localhost:8082,http://127.0.0.1:8082,http://localhost:5055,http://127.0.0.1:5055').split(',');
app.use((req,res,next)=>{const origin=req.headers.origin;if(origin&&allowed.includes(origin)){res.set('Access-Control-Allow-Origin',origin);res.set('Vary','Origin');res.set('Access-Control-Allow-Headers','Authorization,Content-Type');res.set('Access-Control-Allow-Methods','GET,POST,PUT,DELETE,OPTIONS');}if(req.method==='OPTIONS')return res.sendStatus(origin&&!allowed.includes(origin)?403:204);next();});
app.use((req,res,next)=>{if(req.url.startsWith('/api/'))req.url=req.url.slice(4);next();});
app.use(express.json({limit:'12mb'}));
app.get('/health',(_,res)=>res.json({ok:true}));
app.use(async(req,res,next)=>{try {const token=req.headers.authorization?.match(/^Bearer (.+)$/)?.[1];demand(token,'Sign in first',401);req.user=await getAuth().verifyIdToken(token,true);next();}catch(e){next(e instanceof Problem?e:new Problem(401,'Your session expired. Sign in again.'));}});
const windows=new Map();app.use((req,res,next)=>{const now=Date.now();const key=req.user.uid;let w=windows.get(key);if(!w||now-w.start>60000){w={start:now,count:0};windows.set(key,w);}if(++w.count>120)return res.status(429).json({error:'Too many requests. Please wait a minute.'});if(windows.size>10000)for(const [k,v]of windows)if(now-v.start>60000)windows.delete(k);next();});
const route=(method,path,fn)=>app[method](path,async(req,res,next)=>{try{res.json(await fn(req));}catch(e){next(e);}});
const profileRef=uid=>db.doc(`profiles/${uid}`);
async function profile(uid){const s=await profileRef(uid).get();demand(s.exists,'Complete account setup first',409);const p=s.data();p.streak=streak({...p.days,...Object.fromEntries((p.frozenDays||[]).map(d=>[d,1]))});return p;}
async function instructor(req){const p=await profile(req.user.uid);demand(p.role==='instructor','Instructor access required',403);return p;}
async function owner(req){await instructor(req);const ref=db.doc(`classes/${req.params.classId}`);const s=await ref.get();demand(s.exists&&s.data().owner===req.user.uid,'Class not found',404);return ref;}
route('post','/account',async req=>{const ref=profileRef(req.user.uid);return db.runTransaction(async tx=>{const s=await tx.get(ref);if(s.exists)return s.data();const p=emptyProfile(text(req.body.name,'name',30));const emails=(process.env.INSTRUCTOR_EMAILS||'').split(',').map(v=>v.trim().toLowerCase());if(req.user.email_verified&&emails.includes(req.user.email?.toLowerCase()))p.role='instructor';tx.create(ref,p);return p;});});
// Private Classic saves are independent of server-graded class and league scores.
const classicSave = uid => profileRef(uid).collection('saves').doc('classic');
route('get','/saves/classic',async req => {
  const doc = await classicSave(req.user.uid).get();
  return doc.data() ?? {revision:0, snapshot:null};
});
route('put','/saves/classic',async req => {
  const {revision, snapshot} = req.body ?? {};
  demand(Number.isSafeInteger(revision) && revision >= 0, 'Invalid revision');
  demand(typeof snapshot === 'string' && Buffer.byteLength(snapshot) <= 512000, 'Invalid save size');
  let data;
  try { data = JSON.parse(snapshot); } catch { throw new Problem(400,'Invalid save'); }
  demand(data?.schemaVersion === 1 && typeof data.name === 'string' &&
      Array.isArray(data.completedLessonIds) && Number.isSafeInteger(data.xp), 'Invalid save');
  const ref = classicSave(req.user.uid);
  return db.runTransaction(async tx => {
    const current = (await tx.get(ref)).data();
    if (current?.snapshot === snapshot) return {revision:current.revision};
    demand((current?.revision ?? 0) === revision, 'Progress changed on another device.', 409);
    tx.set(ref,{revision:revision+1,snapshot});
    return {revision:revision+1};
  });
});
route('get','/me',async req=>profile(req.user.uid));
route('put','/me',async req=>{const patch={};if(req.body.name!=null)patch.name=text(req.body.name,'name',30);if(req.body.dailyGoal!=null){demand([5,10,15].includes(req.body.dailyGoal),'Invalid daily goal');patch.dailyGoal=req.body.dailyGoal;}if(req.body.sound!=null){demand(typeof req.body.sound==='boolean','Invalid sound preference');patch.sound=req.body.sound;}
if(req.body.leagueOptIn!=null){
  demand(typeof req.body.leagueOptIn==='boolean','Invalid league preference');
  patch.leagueOptIn=req.body.leagueOptIn;
}
const p=await profile(req.user.uid);for(const key of ['avatar','theme'])if(req.body[key]!=null){const v=req.body[key];demand((key==='avatar'?['hex']:['default']).includes(v)||p.inventory.includes(v),'Unlock this customization first');patch[key]=v;}if(Object.keys(patch).length){const rankRef=db.doc(`leagues/${weekKey()}/members/${req.user.uid}`);await db.runTransaction(async tx=>{
  const rank=await tx.get(rankRef);
  tx.update(profileRef(req.user.uid),patch);
  if(rank.exists){
    const update={};
    if(patch.name!=null)update.name=patch.name;
    if(patch.leagueOptIn!=null)update.visible=patch.leagueOptIn;
    if(Object.keys(update).length)tx.update(rankRef,update);
  }
});}return profile(req.user.uid);});
route('post','/store/buy',async req=>{const item=storeItems[req.body.item];demand(item,'Unknown reward');return db.runTransaction(async tx=>{const ref=profileRef(req.user.uid),s=await tx.get(ref),p=s.data();demand(p,'Account missing',409);demand(p.gems>=item.cost,'Not enough gems');demand(req.body.item==='freeze'||!p.inventory.includes(req.body.item),'Already owned');p.gems-=item.cost;p.inventory.push(req.body.item);tx.set(ref,p);return p;});});
route('get','/classes',async req=>{const p=await profile(req.user.uid);const teaching=p.role==='instructor'&&req.query.view!=='learner';const docs=teaching?(await db.collection('classes').where('owner','==',req.user.uid).get()).docs:await Promise.all(p.joined.map(id=>db.doc(`classes/${id}`).get()));return docs.filter(d=>d.exists).map(d=>({id:d.id,title:d.data().title,...(teaching?{code:d.data().code}:{} )}));});
route('post','/classes',async req=>{await instructor(req);const id=randomUUID();for(let n=0;n<5;n++){const code=randomBytes(5).toString('hex').toUpperCase();try{await db.runTransaction(async tx=>{const codeRef=db.doc(`codes/${code}`);demand(!(await tx.get(codeRef)).exists,'Code collision',409);tx.create(codeRef,{classId:id});tx.create(db.doc(`classes/${id}`),{owner:req.user.uid,title:text(req.body.title,'class title',100),code,createdAt:Date.now()});});return {id,code,title:req.body.title};}catch(e){if(e.message!=='Code collision')throw e;}}throw new Problem(503,'Please try creating the class again');});
route('post','/classes/join',async req=>{const code=text(req.body.code,'lobby code',20).toUpperCase();demand(/^[A-F0-9]{10}$/.test(code),'Enter the 10-character lobby code');const s=await db.doc(`codes/${code}`).get();demand(s.exists,'Lobby code not found',404);const {classId:id,campaignId}=s.data();
 if(campaignId){
   const sheet=await db.doc(`classes/${id}/campaigns/${campaignId}`).get();
   demand(released(sheet.data())&&sheet.data().joinCode===code,'This assignment is not available yet.',404);
 }
 await profileRef(req.user.uid).update({joined:FieldValue.arrayUnion(id)});
 return {id,...(campaignId?{campaignId}:{})};});
route('delete','/classes/:classId',async req=>{const ref=await owner(req);const c=(await ref.get()).data();await assignmentBucket().deleteFiles({prefix:`assignments/${req.params.classId}/`});const codes=await db.collection('codes').where('classId','==',ref.id).get();
 await Promise.all(codes.docs.map(d=>d.ref.delete()));await db.recursiveDelete(ref);return {ok:true};});
route('post','/classes/:classId/campaigns/:campaignId/source',async req=>{await owner(req);const name=text(req.body.name,'filename',180);demand(/\.(pdf|txt|md|json)$/i.test(name),'Upload a PDF, text, Markdown or exercise JSON assignment');demand(typeof req.body.base64==='string'&&req.body.base64.length<=11184812,'Assignment exceeds 8 MB');const bytes=Buffer.from(req.body.base64,'base64');demand(bytes.length>0&&bytes.length<=8*1024*1024,'Assignment exceeds 8 MB');if(name.toLowerCase().endsWith('.pdf'))demand(bytes.subarray(0,5).toString()==='%PDF-','Invalid PDF');const sourceRef=db.doc(`classes/${req.params.classId}/sources/${req.params.campaignId}`);const previous=await sourceRef.get();const path=`assignments/${req.params.classId}/${req.params.campaignId}/${randomUUID()}`;const bucket=assignmentBucket();await bucket.file(path).save(bytes,{contentType:name.toLowerCase().endsWith('.pdf')?'application/pdf':'text/plain',resumable:false,metadata:{metadata:{originalName:name}}});await sourceRef.set({path,name,bytes:bytes.length,uploadedAt:Date.now()});if(previous.exists)await bucket.file(previous.data().path).delete({ignoreNotFound:true});return {name,bytes:bytes.length};});
route('post','/classes/:classId/campaigns/:campaignId/generate',async req=>{
  await owner(req);
  const source=await db.doc(`classes/${req.params.classId}/sources/${req.params.campaignId}`).get();
  demand(source.exists,'Attach an assignment sheet first.',404);
  const {path,name}=source.data();
  const [bytes]=await assignmentBucket().file(path).download();
  const draft=await generateAssignment(bytes,name);
  return {...draft,generator:'template',sample:draft.content.units[0].lessons[0].title.startsWith('Sample level ·')};
});
route('get','/classes/:classId/campaigns/:campaignId/source',async req=>{await owner(req);const s=await db.doc(`classes/${req.params.classId}/sources/${req.params.campaignId}`).get();demand(s.exists,'No source uploaded',404);const bucket=assignmentBucket();const [bytes]=await bucket.file(s.data().path).download();return {name:s.data().name,base64:bytes.toString('base64')};});
function released(sheet) {
  return !!sheet?.published && (sheet.releaseAt ?? 0) <= Date.now();
}
function schedule(body) {
  const {week=null,releaseAt=null}=body;
  demand(week===null || (Number.isInteger(week) && week>=1 && week<=52),'Choose a week from 1 to 52');
  demand(releaseAt===null || (Number.isSafeInteger(releaseAt) && releaseAt>0 && releaseAt<=8640000000000000),'Invalid release date');
  return {week,releaseAt};
}
route('get','/classes/:classId/campaigns',async req=>{const p=await profile(req.user.uid),c=await db.doc(`classes/${req.params.classId}`).get();demand(c.exists&&(p.joined.includes(c.id)||c.data().owner===req.user.uid),'Join this class first',403);const own=c.data().owner===req.user.uid&&req.query.view!=='learner';const docs=(await db.collection(`classes/${c.id}/campaigns`).get()).docs;return docs.filter(d=>own||released(d.data())).map(d=>({id:d.id,title:d.data().content.title,published:d.data().published,week:d.data().week??null,releaseAt:d.data().releaseAt??null,version:d.data().version,publishedAt:d.data().publishedAt||d.data().updatedAt||0})).sort((a,b)=>(a.releaseAt??a.publishedAt)-(b.releaseAt??b.publishedAt));});
route('get','/classes/:classId/campaigns/:campaignId',async req=>{const p=await profile(req.user.uid),c=await db.doc(`classes/${req.params.classId}`).get(),s=await db.doc(`classes/${req.params.classId}/campaigns/${req.params.campaignId}`).get();const own=c.exists&&c.data().owner===req.user.uid&&req.query.view!=='learner';demand(s.exists&&(own||(p.joined.includes(req.params.classId)&&released(s.data()))),'Campaign unavailable',404);return own?s.data():{...s.data(),content:publicCampaign(s.data().content)};});
route('put','/classes/:classId/campaigns/:campaignId',async req=>{await owner(req);const content=validateCampaign(req.body.content);const ref=db.doc(`classes/${req.params.classId}/campaigns/${req.params.campaignId}`);return db.runTransaction(async tx=>{const s=await tx.get(ref);const version=s.exists?s.data().version:0;demand(req.body.version===version,'Someone changed this draft. Reload before saving.',409);const value={content,...schedule(req.body),version:version+1,published:false,updatedAt:Date.now()};if(s.data()?.joinCode) tx.delete(db.doc('codes/'+s.data().joinCode));
 tx.set(ref,value);return value;});});
route('post','/classes/:classId/campaigns/:campaignId/publish',async req=>{await owner(req);const ref=db.doc(`classes/${req.params.classId}/campaigns/${req.params.campaignId}`);return db.runTransaction(async tx=>{const s=await tx.get(ref);demand(s.exists,'Save the draft first',404);demand(req.body.version===s.data().version,'Draft changed. Review the current version.',409);validateCampaign(s.data().content);demand(typeof req.body.published==='boolean','Choose a publication state');
const update={published:req.body.published,publishedAt:Date.now(),...schedule({...s.data(),...req.body})};
const previous=s.data().joinCode;
 if(update.published){
   update.joinCode=previous||randomBytes(5).toString('hex').toUpperCase();
   if(!previous) tx.create(db.doc('codes/'+update.joinCode),{classId:req.params.classId,campaignId:ref.id});
 }else{
   if(previous) tx.delete(db.doc('codes/'+previous));
   update.joinCode=null;
 }
 tx.update(ref,update);return update;});});
route('delete','/classes/:classId/campaigns/:campaignId',async req=>{await owner(req);await assignmentBucket().deleteFiles({prefix:`assignments/${req.params.classId}/${req.params.campaignId}/`});await db.doc(`classes/${req.params.classId}/sources/${req.params.campaignId}`).delete();const sheet=db.doc(`classes/${req.params.classId}/campaigns/${req.params.campaignId}`);
 await db.runTransaction(async tx=>{const current=await tx.get(sheet);if(current.data()?.joinCode)tx.delete(db.doc('codes/'+current.data().joinCode));tx.delete(sheet);});return {ok:true};});
let classic;function classicContent(){return classic??=validateCampaign(JSON.parse(readFileSync(new URL('../content/classic.json',import.meta.url),'utf8')));}
route('get','/classic',async()=>publicCampaign(classicContent()));
async function availableScopes(uid,scopes){
  const person=await profile(uid);
  const valid=new Set(['classic']);
  await Promise.all([...new Set(scopes)].filter(scope=>scope!=='classic').map(async scope=>{
    const [room,assignment,version]=scope.split(':');
    if(!person.joined.includes(room)||!assignment)return;
    const doc=await db.doc(`classes/${room}/campaigns/${assignment}`).get();
    if(released(doc.data()) && version==='v'+doc.data().version)valid.add(scope);
  }));
  return valid;
}
async function reviewPlan(uid){
  const root=profileRef(uid);
  const [missed,scheduled]=await Promise.all([
    root.collection('mistakes').get(),root.collection('practice').orderBy('due').get()
  ]);
  const valid=await availableScopes(uid,[...missed.docs,...scheduled.docs].map(d=>d.data().scope));
  const allowed=d=>valid.has(d.data().scope);
  const mistakes=missed.docs.filter(allowed);
  const pool=scheduled.docs.filter(allowed);
  const due=pool.filter(d=>d.data().due<=dayKey());
  const rows=mistakes.length?mistakes:due.length?due:pool;
  return {rows:rows.slice(0,10),count:mistakes.length,due:due.length,available:rows.length};
}
route('get','/review',async req=>{
  const {count,due,available}=await reviewPlan(req.user.uid);
  return {count,due,available};
});
route('post','/review',async req=>{
  const {rows}=await reviewPlan(req.user.uid);
  demand(rows.length,'Answer a question to unlock practice');
  const id=randomUUID();const questions=rows.map(d=>d.data().question);const data={uid:req.user.uid,scope:rows[0].data().scope,review:true,reviewScopes:rows.map(d=>d.data().scope),lesson:{id:'review',questions},index:0,correct:0,total:questions.length,answers:[],completionKey:null,createdAt:Date.now(),finished:false};await db.runTransaction(async tx=>{const pr=profileRef(req.user.uid),ps=await tx.get(pr);demand(!ps.data().activeSession,'Resume or discard your active lesson first',409);tx.create(db.doc(`sessions/${id}`),data);tx.update(pr,{activeSession:id});});const question=publicQuestion(questions[0]);return {id,total:questions.length,question,review:true};});
// A draft is an ungraded selection for the current question only.
route('put','/sessions/:sessionId/draft',async req=>db.runTransaction(async tx=>{
  const ref=db.doc(`sessions/${req.params.sessionId}`);
  const snap=await tx.get(ref);
  demand(snap.exists&&snap.data().uid===req.user.uid,'Session not found',404);
  const v=snap.data();
  demand(Date.now()-v.createdAt<86400000,'Session expired',410);
  demand(!v.finished&&req.body.index===v.index,'Question changed. Resume the lesson again.',409);
  validAnswer(v.lesson.questions[v.index],req.body.answer,true);
  tx.update(ref,{draft:req.body.answer});
  return {index:v.index};
}));
route('get','/sessions/:sessionId',async req=>{const s=await db.doc(`sessions/${req.params.sessionId}`).get();demand(s.exists&&s.data().uid===req.user.uid,'Session not found',404);const v=s.data();demand(Date.now()-v.createdAt<86400000,'Session expired',410);let question=null;if(!v.finished){question=publicQuestion(v.lesson.questions[v.index]);}return {id:s.id,review:!!v.review,draft:v.draft??null,index:v.index,total:v.total,question,finished:v.finished,score:v.correct};});

async function campaignFor(req){if(!req.body.classId)return {content:classicContent(),scope:'classic'};const classId=text(req.body.classId,'class',100),id=text(req.body.campaignId,'campaign',100);const p=await profile(req.user.uid);demand(p.joined.includes(classId),'Join this class first',403);const s=await db.doc(`classes/${classId}/campaigns/${id}`).get();demand(s.exists&&released(s.data()),'Campaign is not published',404);return {content:s.data().content,scope:`${classId}:${id}:v${s.data().version}`};}
route('post','/sessions',async req=>{const {content,scope}=await campaignFor(req);const lessons=lessonsOf(content),index=lessons.findIndex(l=>l.id===req.body.lessonId);demand(index>=0,'Lesson not found',404);const p=await profile(req.user.uid);demand(index===0||p.completed.includes(`${scope}:${lessons[index-1].id}`),'Finish the preceding lesson first',403);const l=lessons[index],id=randomUUID();const data={uid:req.user.uid,scope,lesson:l,index:0,correct:0,total:l.questions.length,answers:[],completionKey:`${scope}:${l.id}`,createdAt:Date.now(),finished:false};await db.runTransaction(async tx=>{const pr=profileRef(req.user.uid);const ps=await tx.get(pr);if(ps.data().activeSession){const active=await tx.get(db.doc(`sessions/${ps.data().activeSession}`));demand(!active.exists||active.data().finished||Date.now()-active.data().createdAt>=86400000,'Resume or discard your active lesson first',409);}tx.create(db.doc(`sessions/${id}`),data);tx.update(pr,{activeSession:id});});return {id,total:data.total,question:publicCampaign({units:[{lessons:[l]}]}).units[0].lessons[0].questions[0]};});
route('delete','/sessions/:sessionId',async req=>db.runTransaction(async tx=>{const ref=db.doc(`sessions/${req.params.sessionId}`),s=await tx.get(ref);demand(s.exists&&s.data().uid===req.user.uid,'Session not found',404);const pr=profileRef(req.user.uid),ps=await tx.get(pr);tx.delete(ref);if(ps.data().activeSession===s.id)tx.update(pr,{activeSession:null});return {ok:true};}));
route('post','/sessions/:sessionId/answer',async req=>db.runTransaction(async tx=>{const ref=db.doc(`sessions/${req.params.sessionId}`),s=await tx.get(ref);demand(s.exists&&s.data().uid===req.user.uid,'Session not found',404);const v=s.data();demand(Date.now()-v.createdAt<86400000,'Session expired. Restart the lesson.',410);demand(Number.isInteger(req.body.index)&&req.body.index>=0,'Invalid question index');if(req.body.index<v.index)return v.answers[req.body.index];demand(!v.finished&&req.body.index===v.index,'Question changed; reload the session',409);const q=v.lesson.questions[v.index];validAnswer(q,req.body.answer);const correct=grade(q,req.body.answer);delete v.draft;v.correct+=correct?1:0;v.index++;v.finished=v.index===v.total;let rewards={xpEarned:0,gemsEarned:0};
 const scope=v.review?v.reviewScopes[v.index-1]:v.scope;
 const key=digest([scope,q.id]);
 const practice=profileRef(req.user.uid).collection('practice').doc(key);
 const saved=correct?await tx.get(practice):null;
 if(v.finished){const pr=profileRef(req.user.uid),ps=await tx.get(pr);rewards=reward(ps.data(),v.review?{...v,completionKey:null}:v);const wk=weekKey();const leagueRef=db.doc(`leagues/${wk}/members/${req.user.uid}`),ls=await tx.get(leagueRef);rewards.profile.activeSession=null;tx.set(pr,rewards.profile);tx.set(leagueRef,{visible:rewards.profile.leagueOptIn===true,uid:req.user.uid,name:rewards.profile.name,xp:(ls.data()?.xp||0)+rewards.xpEarned});}
 const mistakeRef=profileRef(req.user.uid).collection('mistakes').doc(key);
 if(correct){
   tx.delete(mistakeRef);
   if(!saved.exists||saved.data().due<=dayKey()){
     const intervals=[1,3,7,14,30], level=Math.min((saved.data()?.level??-1)+1,intervals.length-1);
     tx.set(practice,{question:q,scope,level,due:dayKey(new Date(Date.now()+intervals[level]*86400000))});
   }
 }else{
   tx.delete(practice);
   tx.set(mistakeRef,{question:q,scope,updatedAt:Date.now()});
 }
 const result={correct,explanation:q.optionFeedback&&Number.isInteger(req.body.answer)?q.optionFeedback[req.body.answer]:q.explanation,correctAnswer:q.type==='typed'?q.options[q.answer]:q.correctOrder??q.answer,finished:v.finished,index:v.index,score:v.correct,total:v.total,xpEarned:rewards.xpEarned,gemsEarned:rewards.gemsEarned};if(!v.finished){result.question=publicQuestion(v.lesson.questions[v.index]);}v.answers.push(result);tx.set(ref,v);return result;}));
route('get','/classes/:classId/campaigns/:campaignId/progress',async req=>{
  await owner(req);
  const {classId,campaignId}=req.params;
  const sheet=await db.doc(`classes/${classId}/campaigns/${campaignId}`).get();
  demand(sheet.exists,'Save the campaign first',404);
  const {content,version}=sheet.data();
  const scope=classId+':'+campaignId+':v'+version;
  const [people,attempts]=await Promise.all([
    db.collection('profiles').where('joined','array-contains',classId).select('completed').get(),
    db.collection('sessions').where('scope','==',scope).select('uid','createdAt','review','lesson.id','answers').get()
  ]);
  const roster=new Set(people.docs.map(row=>row.id));
  const lessons=lessonsOf(content);
  const byId=new Map(lessons.map(l=>[l.id,l]));
  const completed=people.docs.map(row=>new Set(row.data().completed));
  const count=l=>completed.filter(keys=>keys.has(scope+':'+l.id)).length;
  const first=new Map();
  for(const row of attempts.docs) {
    const v=row.data(), lesson=byId.get(v.lesson.id);
    if(v.review || !roster.has(v.uid) || !lesson) continue;
    v.answers.forEach((a,i)=>{
      const q=lesson.questions[i];
      if(!q)return;
      if(!first.has(q.id))first.set(q.id,new Map());
      const group=first.get(q.id);
      if(!group.has(v.uid)||group.get(v.uid).time>v.createdAt)
        group.set(v.uid,{time:v.createdAt,correct:a.correct});
    });
  }
  const difficulties=lessons.flatMap(l=>l.questions.map((q,i)=>{
    const answers=[...(first.get(q.id)?.values()??[])];
    const missed=answers.filter(a=>!a.correct).length;
    return {lesson:l.title,number:i+1,prompt:q.prompt,attempted:answers.length,missed};
  })).filter(q=>q.missed).sort((a,b)=>b.missed-a.missed||a.attempted-b.attempted);
  return {version,enrolled:people.size,
    finished:completed.filter(keys=>lessons.every(l=>keys.has(scope+':'+l.id))).length,
    levels:lessons.map(l=>({title:l.title,done:count(l)})),difficulties};
});
route('get','/classes/:classId/campaigns/:campaignId/standings',async req=>{
  const {classId,campaignId}=req.params;
  const me=await profile(req.user.uid);
  const lobby=db.collection('classes').doc(classId);
  const [room,sheet]=await Promise.all([lobby.get(),lobby.collection('campaigns').doc(campaignId).get()]);
  demand(room.exists && (me.joined.includes(classId)||room.data().owner===req.user.uid),'Join this class first',403);
  demand(sheet.exists && released(sheet.data()),'Campaign unavailable',404);
  const {content,version}=sheet.data();
  const keys=new Set(lessonsOf(content).map(l=>classId+':'+campaignId+':v'+version+':'+l.id));
  const people=await db.collection('profiles').where('joined','array-contains',classId).select('name','completed').get();
  const members=people.docs.map(d=>{
    const {name,completed}=d.data();
    return {name,self:d.id===req.user.uid,done:completed.filter(key=>keys.has(key)).length};
  }).sort((a,b)=>b.done-a.done||a.name.localeCompare(b.name));
  let rank=0;
  members.forEach((row,i)=>{if(!i||members[i-1].done!==row.done)rank=i+1;row.rank=rank;});
  return {members,total:keys.size,version};
});
route('get','/league',async req=>{const week=weekKey();const ranked=await db.collection(`leagues/${week}/members`).where('visible','==',true).select('name','xp').get();
const sorted=ranked.docs.sort((a,b)=>b.data().xp-a.data().xp||a.id.localeCompare(b.id));
let rank=0;
const rows=sorted.slice(0,100).map((d,i)=>{
  const {name,xp}=d.data();
  if(!i||sorted[i-1].data().xp!==xp)rank=i+1;
  return {name,xp,rank,self:d.id===req.user.uid};
});
return {week,endsAt:new Date(new Date(week).getTime()+7*86400000).toISOString(),members:rows};});
route('delete','/account',async req=>{const classes=await db.collection('classes').where('owner','==',req.user.uid).get();demand(classes.empty,'Delete your instructor classes before deleting your account',409);const sessions=await db.collection('sessions').where('uid','==',req.user.uid).get();for(const s of sessions.docs)await s.ref.delete();const ranks=await db.collectionGroup('members').where('uid','==',req.user.uid).get();for(const s of ranks.docs)await s.ref.delete();await db.recursiveDelete(profileRef(req.user.uid));await getAuth().deleteUser(req.user.uid);return {ok:true};});
app.use((e,req,res,next)=>{console.error(e.message);res.status(e.status||500).json({error:e.status?e.message:'Something went wrong. Please try again.'});});
export const api=onRequest({region:'us-central1',maxInstances:10},app);
