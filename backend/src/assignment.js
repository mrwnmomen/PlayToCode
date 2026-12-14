import {createHash} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {demand,validateCampaign} from './domain.js';

async function extract(bytes,name){
  if(!/\.pdf$/i.test(name)) return bytes.toString('utf8');
  const {getDocument}=await import('pdfjs-dist/legacy/build/pdf.mjs');
  const task=getDocument({data:Uint8Array.from(bytes),isEvalSupported:false,useSystemFonts:false,disableFontFace:true});
  try {
    const document=await task.promise;
    demand(document.numPages<=60,'Split this assignment into files of at most 60 pages.');
    let text='';
    for(let i=1;i<=document.numPages;i++){
      const page=await document.getPage(i);
      const content=await page.getTextContent();
      for(const item of content.items) text+=(item.str||'')+(item.hasEOL?'\n':' ');
      text+='\n';
      demand(text.length<=300000,'Split this assignment into smaller files.');
    }
    return text;
  } catch(e){
    if(e.status) throw e;
    demand(false,'Could not read this PDF. Upload an unlocked text PDF or a TXT file.');
  } finally {await task.destroy();}
}

// Each rule is a C++ concept, a question and an explained answer.
const rules=[
 [/struct(?:ure)?\b|structure/i,'Structures','How can a C++ struct group several coordinates or measurements?','Declare a field for each value inside the struct.','Declare a namespace alias for each value.','Use only a forward declaration of the struct.','Each struct instance stores its own data members. A forward declaration alone defines no fields.'],
 [/ascii|character code/i,'Characters','How can you display the character for an integer code n?','static_cast<char>(n)','static_cast<int>(n)','sizeof(n)','Convert the code to char before inserting it into the output stream.'],
 [/array|vector|\[\s*\d*\s*\]/i,'Indexing','Which expression reads the first element of a nonempty sequence a?','a[0]','a[1]','a[a.size()]','C++ array and vector indices start at zero.'],
 [/loop|repeat|iterate|range|for\s*\(|while\s*\(/i,'Loops','Which condition visits indices 0 through n − 1 when i starts at 0 and increases by one?','i < n','i <= n','i > n','Stopping before n avoids one extra iteration.'],
 [/even|odd|remainder|divisible|%/i,'Remainders','Which test is true exactly when integer n is even?','n % 2 == 0','n / 2 == 0','n % 2 == 1','An even number leaves no remainder when divided by two.'],
 [/pointer|nullptr|int\s*\*/i,'Pointers','How do you read the value at a valid int pointer p?','*p','&p','p + 1','The unary * operator dereferences a pointer.'],
 [/inherit|derived|base class/i,'Inheritance','Which declaration derives Child publicly from Parent?','class Child : public Parent {};','class Parent : public Child {};','class Child extends Parent {};','The derived class goes before the colon and the base follows it.'],
 [/class|constructor|object/i,'Classes','Which declaration is a default constructor inside class Box?','Box();','void Box();','~Box();','A constructor has the class name and no return type.'],
 [/function|return|method/i,'Functions','Which statement sends a computed int called result back to the caller?','return result;','cout << result;','int result;','return passes a value to the caller. Printing only displays it.'],
 [/input|cin|read|enter/i,'Input','Which statement reads an integer into an existing variable n?','std::cin >> n;','std::cin << n;','std::cout << n;','The extraction operator >> reads from the input stream.'],
 [/print|display|output|cout/i,'Output','Which statement writes the value of n to standard output?','std::cout << n;','std::cout >> n;','std::cout << "n";','Use << with cout and leave the variable name unquoted.'],
 [/sum|add|total|\+=/i,'Accumulation','Which update adds x to a running total?','total += x;','total = x;','total == x;','The += operator adds the new value to the previous total.'],
 [/condition|compare|equal|if\s*\(|greater|largest|maximum/i,'Conditions','Which test checks whether two integers have the same value?','a == b','a = b','a != b','Double equals compares values. A single equals assigns one.'],
 [/string|sentence|word/i,'Strings','Which expression counts the characters stored in a std::string s?','s.size()','sizeof(s)','s[0]','size() returns the number of char elements in the string.'],
 [/integer|number|int\b/i,'Integers','What does 7 / 2 evaluate to when both operands are int?','3','3.5','4','Integer division truncates the fractional part toward zero.']
];

// A fourth option and feedback in distractor order, before shuffling.
const distractors={
 Structures:['Declare a single local variable inside a function.','A namespace alias provides a shorter name.','A forward declaration leaves the fields unspecified.','A local variable belongs to its function.'],
 Characters:['n + 1','An integer still displays as a number.','sizeof returns a byte count.','Adding one changes the code and keeps the integer type.'],
 Indexing:['a[-1]','Index one is the second position.','The size is one past the last index.','Negative indexing is invalid for this sequence.'],
 Loops:['i == n','This allows one extra iteration at n.','Zero cannot exceed a positive length.','This skips every index below n.'],
 Remainders:['n % 2 != 0','Division gives a quotient. Test the remainder instead.','An even number cannot leave remainder one.','A nonzero remainder identifies odd numbers.'],
 Pointers:['p','The address of p points to the pointer variable.','This changes the address being considered.','The pointer holds an address. Dereference it to read the integer.'],
 Inheritance:['class Child : private Parent {};','The class names are reversed.','C++ uses a colon before base classes.','Private inheritance restricts access to the base interface.'],
 Classes:['Box(int width);','Constructors have no return type.','The tilde marks a destructor.','This constructor requires a width argument.'],
 Functions:['result++;','Output displays the value on screen.','This declares a variable.','Incrementing a value does not return it.'],
 Input:['std::cin = n;','The insertion arrows point the wrong way.','This writes the number to the screen.','Assignment cannot extract input.'],
 Output:['std::cin >> n;','Output uses the insertion operator.','Quotes print the letter n literally.','This reads a new value into n.'],
 Accumulation:['total -= x;','This discards the previous sum.','Comparison leaves total unchanged.','This subtracts x.'],
 Conditions:['a < b','One equals sign assigns a value.','This tests for unequal values.','Less than excludes equality.'],
 Strings:['s.empty()','sizeof measures the string object in bytes.','The subscript selects a single character.','This returns a truth value.'],
 Integers:['1','Both operands are integers, so division drops the fraction.','Integer division truncates toward zero.','One is the remainder.']
};

export async function generateAssignment(bytes,name){
  const sample=JSON.parse(readFileSync(new URL('../content/weekly-sample.json',import.meta.url)));
  if(sample.source.sha256===createHash('sha256').update(bytes).digest('hex'))
    return {content:validateCampaign(sample),skipped:[]};
  const source=(await extract(bytes,name)).normalize('NFKC').trim();
  demand(source && source.length<=300000,'Use a text-based assignment up to 300,000 characters. Scans need OCR first.');
  const marker=/^\s*(?:(?:exercise|problem|question|task|q)\s*#?\s*\d+(?:[-.]\d+)*|\d+[.)]\s+)/gim;
  const starts=Array.from(source.matchAll(marker),m=>m.index);
  if(!starts.length) starts.push(0);
  demand(starts.length<=30,'Split the sheet into at most 30 exercises per campaign.');
  let exercises=starts.map((start,i)=>({id:'exercise-'+(i+1),exercise_label:String(i+1),source_text:source.slice(start,starts[i+1])}));
  if(/\.json$/i.test(name)){
    let data;
    try {data=JSON.parse(source);} catch {demand(false,'Invalid assignment JSON');}
    demand(data?.schemaVersion===1 && Array.isArray(data.exercises) && data.exercises.length>0 && data.exercises.length<=30,'Supply 1–30 source exercises in schema version 1');
    exercises=data.exercises;
    for(const item of exercises){
      demand(typeof item?.id==='string' && /^[a-zA-Z0-9_-]{1,80}$/.test(item.id) &&
        typeof item.source_text==='string' && item.source_text.trim() &&
        typeof item.exercise_label==='string' && item.exercise_label.length<=60,'Check exercise id, exercise_label and source_text');
    }
  }
  const lessons=[],skipped=[];
  for(const [index,exercise] of exercises.entries()){
    const body=exercise.source_text.split(/\b(?:solution|answer key|answers?)\s*:/i)[0].trim();
    const context=body.replace(/\s+/g,' ').slice(0,600);
    const id=exercise.id;
    const questions=[],concepts=[];
    function add(prompt,options,hint,explanation,code,extra,type='choice'){
      const [fourth,...optionFeedback]=extra;
      options.push(fourth);
      const answer=(index+questions.length+1)%options.length;
      options.splice(answer,0,options.shift());
      optionFeedback.splice(answer,0,explanation);
      questions.push({id:id+'-q'+questions.length,type,prompt,options,answer,hint,explanation,optionFeedback,...(code?{code}:{})});
    }
    // Evaluate only literal arithmetic, never execute uploaded code.
    const trace=body.match(/\bcout\s*<<\s*(\d{1,4})\s*([+*%-])\s*(\d{1,4})\s*;/);
    if(trace && !(trace[2]==='%' && Number(trace[3])===0)){
      const a=Number(trace[1]),b=Number(trace[3]);
      const value={'+':a+b,'-':a-b,'*':a*b,'%':a%b}[trace[2]];
      concepts.push('Output prediction');
      add('What does this line from your assignment print?',[value,value+1,value-1].map(String),'Evaluate the arithmetic before the stream insertion.',trace[1]+' '+trace[2]+' '+trace[3]+' evaluates to '+value+'.',trace[0],[String(value+2),'Your result is one too high. '+trace[1]+' '+trace[2]+' '+trace[3]+' gives '+value+'.','Your result is one too low. Recheck the two operands.','Check the operator between the numbers. The result is '+value+'.'],'output');
    }
    const named=body.match(/\bclass\s+([A-Za-z_]\w*)\s*[:{]/);
    if(named){
      const cls=named[1];
      concepts.push('Constructors');
      add('Which declaration gives '+cls+' a constructor with no parameters?',[cls+'();','void '+cls+'();','~'+cls+'();'],'Use the exact class name.','A constructor has no return type and shares the name '+cls+'.',null,[cls+'(int n);',...distractors.Classes.slice(1,3),'This requires an integer argument.']);
    }
    for(const [match,concept,prompt,right,b,c,why] of rules){
      if(!match.test(body)||(named && concept==='Classes'))continue;
      concepts.push(concept);
      add(prompt,[right,b,c],'Focus on '+concept.toLowerCase()+'.',why,null,distractors[concept]);
      if(questions.length===3)break;
    }
    const snippet=body.match(/^.*?\b(cout|cin|return|while|if|class|public|private|virtual|const|void|int|double|bool|char|for)\b.*$/m);
    if(snippet && !trace && /[;(){}<>:]/.test(snippet[0]) && snippet[0].length<250){
      const word=snippet[1];
      add('Which token restores the original line from the assignment?',[word,...['break','else']],'Look at the surrounding syntax.','The sheet uses '+snippet[0].trim(),snippet[0].replace(/\b(cout|cin|return|while|if|class|public|private|virtual|const|void|int|double|bool|char|for)\b/,'____'),['continue','break exits a loop or switch.','else belongs after an if branch.','continue advances a loop to its next iteration.'],'blank');
    }
    if(!questions.length){skipped.push(index+1);continue;}
    const blank=questions.find(q=>q.type==='blank');
    const introduction=blank ? body.replace(snippet[0],blank.code).replace(/\s+/g,' ').slice(0,600) : context;
    lessons.push({id,title:'Exercise '+exercise.exercise_label+' · '+(concepts[0]||'Code reading'),description:introduction.slice(0,150),intro:introduction,example:blank?.code||snippet?.[0].trim().slice(0,240)||'// '+context.slice(0,160),concepts,questions});
  }
  if(!lessons.length) {
    const example=JSON.parse(readFileSync(new URL('../content/classic.json',import.meta.url))).units[0].lessons[0];
    lessons.push({...example,title:'Sample level · '+example.title});
  }
  const title=name.replace(/\.[^.]+$/,'').slice(0,140)||'Weekly practice';
  return {skipped,content:validateCampaign({schemaVersion:1,id:'weekly',title,units:[{id:'sheet',title,description:'Practice based on '+name,lessons}]})};
}
