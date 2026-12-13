import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {unitForLesson,addLevel,removeOption,appendOption,validateImport} from '../instructor/authoring.mjs';
import {validateCampaign} from '../backend/src/domain.js';

const course = () => JSON.parse(readFileSync(new URL('../backend/content/classic.json',import.meta.url)));
test('editing and adding a level uses its own unit in a multi-unit campaign',()=>{
  const campaign=course();
  const selected=campaign.units[1].lessons[0];
  unitForLesson(campaign,selected).title='Changed second unit';
  assert.notEqual(campaign.units[0].title,'Changed second unit');
  const level={...structuredClone(selected),id:'added-level'};
  const index=addLevel(campaign,selected,level);
  assert.equal(campaign.units[1].lessons.at(-1),level);
  assert.equal(campaign.units.flatMap(unit=>unit.lessons)[index],level);
  assert.notEqual(campaign.units.at(-1).lessons.at(-1),level);
});
test('removing a distractor preserves the correct answer and matching feedback',()=>{
  const q={type:'choice',options:['wrong','also wrong','correct','other'],answer:2,optionFeedback:['a','b','c','d']};
  removeOption(q,0);
  assert.equal(q.options[q.answer],'correct');
  assert.equal(q.optionFeedback[q.answer],'c');
  const saved=structuredClone(q);
  assert.throws(()=>removeOption(q,q.answer),/Choose another correct answer/);
  assert.deepEqual(q,saved);
});
test('editing order options preserves their semantic order',()=>{
  const q={type:'order',options:['finish','start','middle','unused'],correctOrder:[1,2,3,0],optionFeedback:['f','s','m','u']};
  removeOption(q,3);
  assert.deepEqual(q.correctOrder.map(i=>q.options[i]),['start','middle','finish']);
  appendOption(q);
  assert.equal(q.options[q.correctOrder.at(-1)],'New option 4');
  assert.equal(q.optionFeedback.length,q.options.length);
  assert.equal(new Set(q.correctOrder).size,q.options.length);
});
test('import checks accept the curriculum and reject malformed targets without mutation',()=>{
  const valid=course();
  validateImport(valid);validateCampaign(valid);
  for(const mutate of [
    c=>{c.units[0].lessons[0].intro=null;},
    c=>{c.units[0].lessons[0].questions[0].answer=99;},
    c=>{c.units[0].lessons[0].questions[0].options=['same',' same '];},
    c=>{c.units[0].lessons[0].questions[0].optionFeedback=['only one'];},
    c=>{c.units[1].id=c.units[0].id;},
    c=>{c.units[0].lessons[0].questions[0].type='unsupported';},
    c=>{const q=c.units[0].lessons[0].questions[0];q.type='order';q.correctOrder=[0,0];},
  ]){
    const c=structuredClone(valid);mutate(c);const before=JSON.stringify(c);
    assert.throws(()=>validateImport(c));
    assert.equal(JSON.stringify(c),before);
    assert.throws(()=>validateCampaign(c));
  }
});
