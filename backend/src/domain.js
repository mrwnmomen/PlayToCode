import {createHash} from 'node:crypto';
export class Problem extends Error { constructor(status,message){super(message);this.status=status;} }
export const demand=(ok,message,status=400)=>{if(!ok)throw new Problem(status,message);};
export function text(value,label,max=5000){demand(typeof value==='string'&&value.trim().length>0&&value.length<=max,`Invalid ${label}`);return value.trim();}
export function validateCampaign(raw){
 demand(raw&&raw.schemaVersion===1,'Unsupported campaign schema');
 const ids=new Set(); const id=(v,label)=>{v=text(v,label,100);demand(/^[a-zA-Z0-9_-]+$/.test(v),'IDs may contain letters, digits, underscores and hyphens');demand(!ids.has(v),`Duplicate ID ${v}`);ids.add(v);return v;};
 const out={schemaVersion:1,id:id(raw.id,'campaign ID'),title:text(raw.title,'campaign title',160),units:[]};
 demand(Array.isArray(raw.units)&&raw.units.length>0&&raw.units.length<=40,'Campaign needs 1–40 units');let count=0;
 for(const u of raw.units){demand(u&&typeof u==='object'&&!Array.isArray(u),'Invalid unit');const unit={id:id(u.id,'unit ID'),title:text(u.title,'unit title',160),description:text(u.description,'unit description'),lessons:[]};
 demand(Array.isArray(u.lessons)&&u.lessons.length>0&&u.lessons.length<=30,'Unit needs 1–30 lessons');
 for(const l of u.lessons){demand(l&&typeof l==='object'&&!Array.isArray(l),'Invalid level');const lesson={id:id(l.id,'lesson ID'),title:text(l.title,'lesson title',160),description:text(l.description,'lesson description'),intro:text(l.intro,'lesson introduction'),example:typeof l.example==='string'?l.example:'',concepts:[],questions:[]};
 if(l.walkthrough!=null){
   demand(Array.isArray(l.walkthrough)&&l.walkthrough.length>0&&l.walkthrough.length<=60,'Use 1–60 example steps');
   const lines=lesson.example.split('\n');
   lesson.walkthrough=l.walkthrough.map(step=>{
     demand(Number.isInteger(step?.line)&&lines[step.line-1]?.trim(),'Walkthrough refers to an invalid code line');
     return {line:step.line,note:text(step.note,'step explanation',1000),state:text(step.state,'example state',1000)};
   });
 }
 demand(Array.isArray(l.concepts)&&l.concepts.every(c=>typeof c==='string'&&c.length<=100),'Invalid concept tags');lesson.concepts=l.concepts;
 demand(Array.isArray(l.questions)&&l.questions.length>0&&l.questions.length<=30,'Lesson needs 1–30 questions');
 for(const q of l.questions){demand(q&&typeof q==='object'&&!Array.isArray(q),'Invalid question');demand(['choice','output','blank','order','typed','blocks'].includes(q.type),'Unknown question type');demand(Array.isArray(q.options)&&(q.type==='typed'?q.options.length===1:q.options.length>=2&&q.options.length<=(q.type==='blocks'?12:8)),'Invalid number of options');const options=q.options.map(o=>text(o,'option',3000));demand(new Set(options).size===options.length,'Options must be distinct');
 const item={id:id(q.id,'question ID'),type:q.type,prompt:text(q.prompt,'question'),code:q.code==null?null:text(q.code,'code',10000),options,hint:text(q.hint,'hint'),explanation:text(q.explanation,'explanation')};
 const slots=item.code?.split('___').length-1;
 if(q.type==='typed') demand(slots===1,'Typed answers need one ___ in the code');
 if(q.type==='order'||q.type==='blocks'){demand(Array.isArray(q.correctOrder)&&(q.type==='blocks'?slots>=2&&q.correctOrder.length===slots:q.correctOrder.length===options.length)&&new Set(q.correctOrder).size===q.correctOrder.length&&q.correctOrder.every(i=>Number.isInteger(i)&&i>=0&&i<options.length),'Invalid correctOrder');item.correctOrder=q.correctOrder;}
 else {demand(Number.isInteger(q.answer)&&q.answer>=0&&q.answer<options.length,'Invalid answer index');item.answer=q.answer;}
 if(q.optionFeedback!=null){demand(Array.isArray(q.optionFeedback)&&q.optionFeedback.length===options.length,'Feedback must match options');item.optionFeedback=q.optionFeedback.map(f=>text(f,'option feedback'));}
 lesson.questions.push(item);count++;demand(count<=1200,'Campaign exceeds 1200 questions');}
 demand(Buffer.byteLength(JSON.stringify(lesson))<250000,'Level exceeds 250 KB');unit.lessons.push(lesson);}out.units.push(unit);}
 demand(Buffer.byteLength(JSON.stringify(out))<850000,'Campaign exceeds document size limit');return out;
}
export const lessonsOf=c=>c.units.flatMap(u=>u.lessons);
export function publicQuestion({answer,correctOrder,explanation,optionFeedback,...question}){
 if(question.type==='typed') question.options=[];
 return question;
}
export function publicCampaign(c){return {...c,units:c.units.map(u=>({...u,lessons:u.lessons.map(l=>({...l,questions:l.questions.map(publicQuestion)}))}))};}
export function grade(q,answer){
 if(q.type==='typed') return typeof answer==='string' && answer.trim()===q.options[q.answer];
 if(q.correctOrder) return Array.isArray(answer)&&answer.length===q.correctOrder.length&&answer.every((v,i)=>v===q.correctOrder[i]);
 return Number.isInteger(answer)&&answer===q.answer;
}
export function validAnswer(q,a,draft=false){
 if(q.type==='typed') return demand(typeof a==='string'&&a.trim().length>0&&a.length<=3000,'Enter an answer');
 if(q.correctOrder){
   demand(Array.isArray(a)&&a.length===q.correctOrder.length,'Invalid number of pieces');
   const placed=draft&&q.type==='blocks'?a.filter(i=>i!==-1):a;
   return demand(new Set(placed).size===placed.length&&placed.every(i=>Number.isInteger(i)&&i>=0&&i<q.options.length),'Invalid submitted pieces');
 }
 demand(Number.isInteger(a)&&a>=0&&a<q.options.length,'Invalid submitted answer');
}
export function weekKey(date=new Date()){const d=new Date(Date.UTC(date.getUTCFullYear(),date.getUTCMonth(),date.getUTCDate()));d.setUTCDate(d.getUTCDate()-((d.getUTCDay()+6)%7));return d.toISOString().slice(0,10);}
export const dayKey=(date=new Date())=>date.toISOString().slice(0,10);
export const digest=v=>createHash('sha256').update(JSON.stringify(v)).digest('hex');
export function streak(days,date=new Date()){const d=new Date(dayKey(date)+'T00:00:00Z');if(!days[dayKey(d)])d.setUTCDate(d.getUTCDate()-1);let n=0;while(days[dayKey(d)]){n++;d.setUTCDate(d.getUTCDate()-1);}return n;}
export const storeItems={cap:{cost:80,label:'Explorer cap'},robot:{cost:120,label:'Robot avatar'},ocean:{cost:60,label:'Ocean theme'},sunset:{cost:60,label:'Sunset theme'},freeze:{cost:100,label:'Streak freeze'}};
export function reward(previous,session,date=new Date()){
 const p=structuredClone(previous);const perfect=session.correct===session.total;const first=session.completionKey!=null&&!p.completed.includes(session.completionKey);const earned=first?40+(perfect?10:0):0;
 if(first){p.completed.push(session.completionKey);p.xp+=earned;p.gems+=perfect?15:10;}
 const day=dayKey(date);p.frozenDays??=[];const yesterday=new Date(day+'T00:00:00Z');yesterday.setUTCDate(yesterday.getUTCDate()-1);const gap=dayKey(yesterday);const before=new Date(yesterday);before.setUTCDate(before.getUTCDate()-1);const covered={...p.days,...Object.fromEntries(p.frozenDays.map(d=>[d,1]))};if(!covered[gap]&&covered[dayKey(before)]&&p.inventory.includes('freeze')){p.inventory.splice(p.inventory.indexOf('freeze'),1);p.frozenDays.push(gap);}p.days[day]=(p.days[day]||0)+session.total;p.streak=streak({...p.days,...Object.fromEntries(p.frozenDays.map(d=>[d,1]))},date);
 p.claimedRewards??=[];let bonus=0;for(const [key,condition,gems] of [[`daily:${day}`,p.days[day]>=p.dailyGoal,5],['lessons:3',p.completed.length>=3,25],['lessons:10',p.completed.length>=10,50],['lessons:30',p.completed.length>=30,100]]){if(condition&&!p.claimedRewards.includes(key)){p.claimedRewards.push(key);p.gems+=gems;bonus+=gems;}}return {profile:p,xpEarned:earned,gemsEarned:(first?(perfect?15:10):0)+bonus};
}
export function emptyProfile(name){return {name,role:'student',leagueOptIn:false,xp:0,gems:0,completed:[],days:{},streak:0,dailyGoal:10,sound:true,avatar:'hex',theme:'default',inventory:[],joined:[]};}
