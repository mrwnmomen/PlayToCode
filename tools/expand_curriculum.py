"""Deterministic curriculum extension, adapted from pinned Exercism C++ concepts.
Original mobile questions are authored for PlayToCode. No generated answers at runtime.
"""
import json,hashlib
from pathlib import Path
root=Path(__file__).resolve().parents[1]
p=root/'assets/content/classic.json'
c=json.loads(p.read_text());c['units']=[u for u in c['units'] if u['id'] in [f'u{i}' for i in range(1,7)]]
data=[
('Modern collections','Use vectors and bounded access to work with changing lists.',[
('Grow a vector','vector-arrays','A vector stores values of one type and can grow. Include <vector>, write std::vector<int>, and use push_back to append. size() reports the number of elements. Indices still start at zero.', 'std::vector<int> scores{2, 4};\nscores.push_back(6);',[
('Which header provides std::vector?',None,['<vector>','<string>','<iostream>','<cmath>'],0,'The vector container is declared in <vector>.'),
('After this code, how many elements are stored?','std::vector<int> v{2,4}; v.push_back(6);',['2','3','6','4'],1,'push_back appends one element to the two existing values.'),
('What is v[0]?','std::vector<int> v{7,8,9};',['8','9','0','7'],3,'Index zero accesses the first value, 7.'),
('Which call removes the last element of a nonempty vector?',None,['v.clear_all()','v.delete()','v.pop_back()','v.pop_front()'],2,'pop_back removes the final element. Do not call it on an empty vector.'),
('Which declaration creates an initially empty vector of integers?',None,['std::vector<int> v;','std::vector v<int>;','int<vector> v;','std::vector<string> v;'],0,'The element type goes between angle brackets.')]),
('Traverse safely','vector-arrays','A range based for loop visits every element without manual indexing. Copying an int element is fine when reading. Use at() for checked access: an invalid index throws std::out_of_range; operator[] does not check bounds.', 'for (int score : scores) { total += score; }',[
('What is the sum?','std::vector<int> v{2,3,5}; int sum=0; for(int n:v) sum+=n;',['5','10','8','0'],1,'The loop adds 2, 3 and 5 once each.'),
('Which loop visits each value?',None,['for(int n : v) { /* use n */ }','for(v : int n) {}','for(int n = v) {}','while(int n : v) {}'],0,'A range based for separates the declared element and range with a colon.'),
('A vector has size 3. Which index is outside its valid range?',None,['0','1','2','3'],3,'Valid indices are 0 through size minus one.'),
('What does v.at(5) do when v has two elements?',None,['Returns zero','Grows the vector','Throws std::out_of_range','Always returns the last value'],2,'at checks bounds and throws when the index is invalid.'),
('Which condition checks whether a vector has no elements?',None,['v.empty()','v.size() < 0','v[0] == 0','v == nullptr'],0,'empty reports whether the container has zero elements.')]),
('Choose the container','vector-arrays','std::array has a fixed size specified in its type. std::vector supports changing its number of elements. Both support size(), at(), front() and back(). Choose based on whether the number of values must change.', 'std::array<int, 3> days{1, 2, 3};',[
('Which container suits a list that grows as scores arrive?',None,['std::array<int,3>','std::vector<int>','int','bool'],1,'A vector can append elements as the list grows.'),
('How many elements does this array contain?','std::array<int,4> a{};',['0','1','3','4'],3,'The size in the type is four; brace initialization zero initializes its integers.'),
('Which declaration holds exactly three integers?',None,['std::array<int,3> a{1,2,3};','std::array<3,int> a;','std::array<int> a;','std::vector<3> a;'],0,'std::array takes the element type and fixed size.'),
('What does back() return here?','std::vector<int> v{4,8,12};',['4','8','12','3'],2,'back accesses the last element of a nonempty container.'),
('Which call reports the element count for both std::array and std::vector?',None,['length_of()','count_all()','capacity()','size()'],3,'size reports elements; vector capacity is allocated storage, which may be larger.')])]),
('References and pointers','Use aliases and addresses without losing track of the original value.',[
('An alias for a value','references','A reference is another name for an existing object. Initialize it when declaring it. Assigning to a reference changes the object it already refers to; it does not rebind the reference.', 'int points=4;\nint& alias=points;\nalias+=2;',[
('What is points after the update?','int points=4; int& alias=points; alias+=2;',['2','4','6','0'],2,'alias refers to points, so adding two changes points to six.'),
('Which declaration creates a reference to n?',None,['int& r=n;','int r=&n;','int* r=n;','int r=n;'],0,'The ampersand in the type declares an int reference.'),
('Can this local reference declaration stand alone?','int& r;',['Yes, r becomes zero','No, a reference needs an initializer','Yes, r refers to itself','Only inside main'],1,'A reference must be bound to an existing object.'),
('What is a after assigning through r?','int a=3,b=9; int& r=a; r=b;',['3','0','12','9'],3,'r remains an alias for a. Assignment copies b into a.'),
('Which declaration copies rather than aliases n?',None,['int& x=n;','const int& x=n;','int x=n;','int* x=&n;'],2,'An ordinary int variable receives an independent copy.')]),
('Update through a function','references','A value parameter receives a copy. A reference parameter refers to the caller’s object and can update it. A const reference permits reading without copying while preventing modification through that reference.', 'void addOne(int& n) { ++n; }',[
('What is x after the call?','void grow(int& n){n+=3;}\nint x=2; grow(x);',['2','3','5','0'],2,'grow receives a reference to x and adds three to it.'),
('What is x when the parameter is by value?','void grow(int n){n+=3;}\nint x=2; grow(x);',['2','5','3','Undefined'],0,'Only the local copy n changes.'),
('Which parameter can read a string without copying it or modifying it through the parameter?',None,['std::string name','std::string& name','const std::string& name','void name'],2,'A const reference avoids copying and restricts mutation through that reference.'),
('Which signature lets swapValues modify both caller integers?',None,['void swapValues(int a,int b)','void swapValues(int& a,int& b)','int swapValues()','void swapValues(const int& a,const int& b)'],1,'Both arguments must be mutable references to change their originals.'),
('What does void mean in a function declaration?',None,['The arguments are copied','The function never runs','The function is private','The function returns no value'],3,'void describes the absence of a return value, not how parameters are passed.')]),
('Addresses and ownership','pointers','A pointer stores an address. &x obtains an address and *p accesses the pointed object. Never dereference nullptr or a dangling pointer. Prefer standard containers and ownership tools rather than manual allocation in beginner code.', 'int n=5;\nint* p=&n;\n*p=8;',[
('What is n after this code?','int n=5; int* p=&n; *p=8;',['5','8','0','13'],1,'Dereferencing p accesses n, so the assignment changes n.'),
('Which expression obtains the address of n?',None,['*n','n.address','&n','nullptr'],2,'The address of operator is &.'),
('What should you do before dereferencing a pointer that may be null?',None,['Check p != nullptr','Always delete it','Set it to zero','Add one to it'],0,'A non null check is necessary; the pointer must also refer to a live valid object.'),
('What is the type of p?','int n=1; int* p=&n;',['int','int&','bool','int*'],3,'p is a pointer to an integer.'),
('Which tool expresses exclusive ownership and automatic cleanup of a dynamically allocated object?',None,['std::unique_ptr','An uninitialized pointer','int& without initializer','std::cout'],0,'unique_ptr owns one resource and releases it automatically; include <memory>.')])]),
('Objects and constructors','Bundle state and behavior into small classes.',[
('Meet a class','classes','A class defines a user created type with data members and member functions. Create an object to use nonstatic members. Use a dot to access its public interface. A class definition ends with a semicolon.', 'class Counter { public: int value=0; };\nCounter c;',[
('What does a class define?',None,['A user defined type','Only a loop','Only a header file','A variable address'],0,'Classes group related state and behavior into a type.'),
('Which expression accesses the public value member of object c?',None,['c::value','Counter->value','c.value','value.c'],2,'The dot operator selects members on an object.'),
('What punctuation ends a class definition?',None,['A comma','A colon','Nothing','A semicolon'],3,'A class definition ends with };.'),
('What is c.value?','class Counter { public: int value=2; }; Counter c;',['0','2','1','Undefined'],1,'The default member initializer supplies two.'),
('Which declaration creates an object of type Counter?',None,['Counter c;','class c=Counter;','new class Counter;','Counter() class c;'],0,'The type name followed by a variable name declares an object.')]),
('Protect the state','classes','Class members are private by default. Public member functions expose a controlled interface. A private member cannot be directly accessed by ordinary code outside the class; member functions can read and update it.', 'class Counter { int value=0; public: void add(){++value;} int get() const{return value;} };',[
('What is the default access of members declared with class?',None,['public','protected','private','global'],2,'class members are private unless an access label changes that.'),
('Which access label exposes a method to callers?',None,['public:','private:','hidden:','external:'],0,'public members form the externally accessible interface.'),
('What happens when main directly reads a private data member?',None,['It returns zero','It fails to compile','It copies the object','It becomes public'],1,'Access control is checked at compile time.'),
('Why use a public setter instead of public mutable data?',None,['It guarantees no errors','It removes constructors','It disables copying','It can check values before changing state'],3,'A setter can enforce rules such as nonnegative quantities.'),
('Which member declaration promises not to modify ordinary object state through this method?',None,['int get() const;','const void set(int);','public int get();','int private get();'],0,'A const member function restricts mutation through its this pointer.')]),
('Initialize an object','classes','A constructor has the class name and no return type. An initializer list initializes members before the body runs. Overloaded constructors support different arguments. Delegation lets one constructor reuse another constructor of the same class.', 'class Box { int width; public: Box(int w):width(w){} };',[
('Which declaration is a constructor for Box?',None,['void Box(int w);','int Box(int w);','Box(int w);','constructor Box(int w);'],2,'A constructor uses the class name and has no return type.'),
('Which initializer sets member width from parameter w?',None,['Box(int w):width(w){}','Box(int w):w(width){}','void Box(int w):width(w){}','Box(int w):width()=w{}'],0,'The member initializer names width and supplies w.'),
('What value is used to initialize width?','class Box{public:int width;Box(int w):width(w){}}; Box b(7);',['0','1','Undefined','7'],3,'The constructor receives seven and initializes width with it.'),
('Which one argument constructor delegates to Box(int,int)?',None,['Box(int w){Box(w,w);}','Box(int w):Box(w,w){}','void Box(int w):Box(w,w){}','Box(int w):Box(w){}'],1,'Delegation appears in the initializer list. A call in the body makes a separate temporary.'),
('When do member initializers run?',None,['Before the constructor body','After the body','Only on the second object','Only for public members'],0,'Base and member initialization precedes the constructor body.')])]),
('Organize and extend your code','Combine named choices, modules and runtime behavior.',[
('Names and headers','namespaces','Namespaces group names and avoid collisions. Include a header to declare a library interface before using it. Use std:: for standard library names. A scoped enum represents a fixed set of named choices.', '#include <string>\nnamespace game { int points=3; }',[
('How do you access points inside namespace game?',None,['game.points','game::points','points->game','game:points'],1,'The scope resolution operator :: qualifies a namespace member.'),
('Which header declares std::string?',None,['<vector>','<cmath>','<string>','<memory>'],2,'std::string is declared in the string header.'),
('Which declaration introduces a scoped enum?',None,['enum class Mode { Easy, Hard };','class enum Mode = Easy;','enum Mode::Easy;','Mode enum class;'],0,'enum class defines a scoped enumeration.'),
('How do you name the Easy enumerator of enum class Mode?',None,['Easy','Mode.Easy','enum::Easy','Mode::Easy'],3,'Scoped enumerators are qualified with their enum name.'),
('Why place related functions in a namespace?',None,['To force recursion','To organize names and avoid collisions','To replace all headers','To make every variable private'],1,'A namespace controls naming scope, not class access permissions.')]),
('Choose with switch','switch','A switch chooses a branch using an integral or enumeration expression. A case label matches a value. break exits the switch. Without it, execution may continue into the next case. default handles unmatched values.', 'switch(mode) { case 1: points=5; break; default: points=0; }',[
('What is score?','int mode=1,score=0; switch(mode){case 1:score=5;break;default:score=2;}',['0','2','5','7'],2,'Case one matches, assigns five, and break exits the switch.'),
('Which keyword handles unmatched values?',None,['default','else if','otherwise','finally'],0,'default labels the fallback branch.'),
('What does break do inside a switch?',None,['Ends the program','Exits the switch','Repeats the branch','Creates a case'],1,'break transfers control to after the switch.'),
('What is x after falling through?','int x=0; switch(1){case 1:x+=2; case 2:x+=3;break;}',['2','3','0','5'],3,'After case one, there is no break, so case two also executes.'),
('Which value can select a switch case in standard C++?',None,['An integer','std::string','std::vector<int>','A floating point double'],0,'Switch selection accepts integral and enumeration types, not string or floating point types.')]),
('A shared interface','classes','Public inheritance can express a derived type with a base interface. A virtual function dispatches to the derived override through a base pointer or reference. Use override to catch signature mistakes. A polymorphic base needs a virtual destructor when deleting derived objects through a base pointer.', 'struct Animal { virtual int sound(){return 1;} virtual ~Animal()=default; };\nstruct Cat:Animal { int sound() override{return 2;} };',[
('What does this call return?','struct A{virtual int f(){return 1;}}; struct B:A{int f()override{return 2;}}; B b; A& a=b; a.f();',['1','2','0','Undefined'],1,'The virtual call dispatches to B::f because a refers to a B object.'),
('What does override ask the compiler to verify?',None,['That the function overrides a base virtual function','That the class is private','That the function returns void','That the class has no members'],0,'override detects a mismatching base virtual signature.'),
('Which declaration requests public inheritance?',None,['class Cat inherits Animal {};','class Cat extends Animal {};','class Cat : public Animal {};','class Cat public Animal {};'],2,'A colon introduces base classes; public specifies the inheritance access.'),
('Which base destructor supports deleting derived objects through a base pointer?',None,['~Base()=delete;','int ~Base();','static ~Base();','virtual ~Base()=default;'],3,'A virtual destructor dispatches destruction correctly through the base interface.'),
('What is the safest first approach for owning collections of values?',None,['Manually pair every new with delete','Use standard containers and automatic object lifetimes','Ignore resource ownership','Store only dangling pointers'],1,'Containers and automatic lifetimes reduce manual memory management errors.')])])]
for ui,(title,desc,lessons) in enumerate(data,7):
 unit={'id':f'unit-{ui}','title':title,'description':desc,'lessons':[]}
 for li,(lt,concept,intro,example,questions) in enumerate(lessons,1):
  lesson={'id':f'u{ui}-l{li}','title':lt,'description':f'Learn and practice {lt.lower()}.','intro':intro,'example':example,'concepts':[concept],'questions':[],'source':{'repository':'https://github.com/exercism/cpp','revision':'bb4cfcce36a8164db830a675937f9cc9898048b9','path':f'concepts/{concept}/about.md','adaptation':'Original mobile questions based on the concept explanation'}}
  for qi,(prompt,code,options,answer,explanation) in enumerate(questions,1):
   lesson['questions'].append({'id':f'u{ui}-l{li}-q{qi}','type':'output' if code else 'choice','prompt':prompt,'code':code,'options':options,'answer':answer,'hint':intro,'explanation':explanation})
  unit['lessons'].append(lesson)
 c['units'].append(unit)
from input_curriculum import input_unit
c['units'].insert(3,input_unit)
c['contentMetadata']={'cppStandard':'C++17','scope':'Introductory C++ for non-CS undergraduates','sourcePolicy':'Initial units are original PlayToCode content. Units 7–10 adapt concepts from Exercism C++ under MIT, with original mobile questions. No claim of Exercism endorsement.','sourceRevision':'bb4cfcce36a8164db830a675937f9cc9898048b9','reviewStatus':'Authored and checked during implementation; instructor review before educational study.'}
p.write_text(json.dumps(c,indent=2)+'\n');(root/'backend/content/classic.json').write_text(p.read_text())
print(len(c['units']),'units',sum(len(u['lessons'])for u in c['units']),'lessons',sum(len(l['questions']) for u in c['units']for l in u['lessons']),'questions')
