import {test} from 'node:test';import assert from 'node:assert/strict';import {readFileSync} from 'node:fs';
import {validateCampaign,publicCampaign,grade,validAnswer,reward,emptyProfile,weekKey,streak} from '../src/domain.js';
const raw=()=>JSON.parse(readFileSync(new URL('../content/classic.json',import.meta.url)));
test('classic content validates; public responses omit every answer',()=>{const c=validateCampaign(raw()),pub=publicCampaign(c);for(const u of pub.units)for(const l of u.lessons)for(const q of l.questions){assert(!('answer'in q));assert(!('correctOrder'in q));assert(!('explanation'in q));}});
test('reject duplicate IDs, duplicate options, missing feedback, invalid orders',()=>{for(const mutate of [c=>c.units[0].lessons[0].id=c.id,c=>c.units[0].lessons[0].questions[0].options=['same','same'],c=>c.units[0].lessons[0].questions[0].optionFeedback=['one'],c=>{let q=c.units[0].lessons[0].questions[0];q.type='order';q.correctOrder=[0,0];}]){const c=raw();mutate(c);assert.throws(()=>validateCampaign(c));}});
test('reward replay cannot farm XP or gems',()=>{const s={completionKey:'classic:l1',correct:5,total:5},a=reward({...emptyProfile('A'),dailyGoal:15},s,new Date('2026-12-09Z')),b=reward(a.profile,s,new Date('2026-12-09Z'));assert.equal(a.xpEarned,50);assert.equal(b.xpEarned,0);assert.equal(b.profile.gems,15);});
test('UTC Monday week and yesterday grace streak',()=>{assert.equal(weekKey(new Date('2026-12-13T23:00:00Z')),'2026-12-07');assert.equal(weekKey(new Date('2026-12-14T00:00:00Z')),'2026-12-14');assert.equal(streak({'2026-12-08':1,'2026-12-07':2},new Date('2026-12-09Z')),2);});
test('order answer must be complete permutation',()=>{const q={type:'order',options:['a','b','c'],correctOrder:[2,0,1]};validAnswer(q,[2,0,1]);assert(grade(q,[2,0,1]));assert(!grade(q,[0,1,2]));assert.throws(()=>validAnswer(q,[2,2,1]));});
test('streak freeze bridges exactly one missed day and is consumed',()=>{const p=emptyProfile('A');p.days={'2026-12-07':5};p.inventory=['freeze'];const a=reward(p,{completionKey:'classic:l1',correct:4,total:5},new Date('2026-12-09Z'));assert.equal(a.profile.streak,3);assert.deepEqual(a.profile.frozenDays,['2026-12-08']);assert(!a.profile.inventory.includes('freeze'));const b=reward(a.profile,{completionKey:'classic:l2',correct:4,total:5},new Date('2026-12-11Z'));assert.equal(b.profile.streak,1);});
test('daily goal pays once and review never grants completion XP',()=>{const p=emptyProfile('A');p.dailyGoal=5;const a=reward(p,{completionKey:null,correct:5,total:5},new Date('2026-12-09Z'));assert.equal(a.xpEarned,0);assert.equal(a.gemsEarned,5);const b=reward(a.profile,{completionKey:null,correct:5,total:5},new Date('2026-12-09Z'));assert.equal(b.gemsEarned,0);assert.equal(b.profile.completed.length,0);});
test('public campaigns keep walkthroughs in sync with their code examples',()=>{
  const input=raw();
  const lesson=input.units[0].lessons[0];
  const view=publicCampaign(validateCampaign(input)).units[0].lessons[0];
  assert.deepEqual(view.walkthrough,lesson.walkthrough);
  lesson.walkthrough[0].line=2;
  assert.throws(()=>validateCampaign(input),/invalid code line/);
  delete lesson.walkthrough;
  assert.doesNotThrow(()=>validateCampaign(input));
});

test('bundled and server Classic agree, including private typed keys and partial blocks',()=>{
  const bundle=JSON.parse(readFileSync(new URL('../../assets/content/classic.json',import.meta.url)));
  assert.deepEqual(raw(),bundle);
  const c=validateCampaign(bundle);
  const questions=campaign=>campaign.units.flatMap(u=>u.lessons.flatMap(l=>l.questions));
  const published=questions(publicCampaign(c));
  assert.equal(published.length,278);
  for(const [i,q] of questions(c).entries()){
    const key=q.type==='typed'?q.options[0]:q.correctOrder??q.answer;
    validAnswer(q,key);
    assert(grade(q,key));
    if(q.type==='typed'){
      assert.deepEqual(published[i].options,[]);
      assert(!grade(q,'wrong'));
      assert(grade(q,' '+key+' '));
    }
    if(q.type==='blocks'){
      const draft=key.with(0,-1);
      validAnswer(q,draft,true);
      assert.throws(()=>validAnswer(q,draft));
      assert.throws(()=>validAnswer(q,key.with(0,key[1])));
      assert(!grade(q,key.toReversed()));
    }
  }
});
