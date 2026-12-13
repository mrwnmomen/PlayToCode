import test from 'node:test';
import assert from 'node:assert/strict';
import {generateAssignment} from '../src/assignment.js';
import {publicCampaign,grade} from '../src/domain.js';

test('numbered sheet produces separate editable exercises, hides solutions and reports omissions',async()=>{
 const {content,skipped}=await generateAssignment(Buffer.from('Exercise 1: Read an array and print its sum.\nSolution: SECRET\nExercise 2: Build a class.\nExercise 3: Sketch a diagram.'),'Practice.md');
 assert.deepEqual(skipped,[3]);
 assert.equal(content.units[0].lessons.length,2);
 assert(!JSON.stringify(content).includes('SECRET'));
 assert(!JSON.stringify(publicCampaign(content)).includes('"answer":'));
 for(const l of content.units[0].lessons)for(const q of l.questions)assert(grade(q,q.answer));
 await assert.rejects(generateAssignment(Buffer.from(' '),'scan.txt'));
});
test('extract selectable PDF text before generation',async()=>{
 const body='BT /F1 12 Tf 40 740 Td (Exercise 1: Print the sum of two integers.) Tj ET';
 const objects=['<< /Type /Catalog /Pages 2 0 R >>','<< /Type /Pages /Kids [3 0 R] /Count 1 >>','<< /Type /Page /Parent 2 0 R /MediaBox [0 0 600 800] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>','<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>','<< /Length '+body.length+' >>\nstream\n'+body+'\nendstream'];
 let pdf='%PDF-1.4\n',xref='xref\n0 6\n0000000000 65535 f \n';
 objects.forEach((obj,i)=>{xref+=String(pdf.length).padStart(10,'0')+' 00000 n \n';pdf+=(i+1)+' 0 obj\n'+obj+'\nendobj\n';});
 pdf+=xref+'trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n'+pdf.length+'\n%%EOF';
 const {content}=await generateAssignment(Buffer.from(pdf),'Sums.pdf');
 assert(content.units[0].lessons[0].concepts.includes('Accumulation'));
});
test('source JSON preserves linked exercise identifiers and offers four explained choices',async()=>{
 const exercises=['class Box {','std::cout << 9 % 4;','Loop over an array to find even values','Read input and print a sum','Return a pointer to an integer','Compare strings and test inheritance','Record ASCII codes in a struct'].map((source_text,i)=>({id:'a1-e'+i,exercise_label:'1-'+i,source_text}));
 const {content}=await generateAssignment(Buffer.from(JSON.stringify({schemaVersion:1,exercises})),'assignment.json');
 const levels=content.units[0].lessons;
 assert.deepEqual(levels.map(l=>l.id),exercises.map(e=>e.id));
 for(const q of levels.flatMap(l=>l.questions)){
   assert.equal(q.options.length,4);
   assert.equal(q.optionFeedback.length,4);
   assert.equal(q.optionFeedback[q.answer],q.explanation);
 }
 assert(!levels[0].example.includes('class Box'));
 assert(!JSON.stringify(publicCampaign(content)).includes('optionFeedback'));
 await assert.rejects(generateAssignment(Buffer.from('{"schemaVersion":1,"exercises":[{}]}'),'assignment.json'));
});
