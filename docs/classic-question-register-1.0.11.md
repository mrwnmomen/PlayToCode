# Classic C++ curriculum change register

**PlayToCode Lab v1.0.11+12 · 13 December 2026**

[Return to the release history](iteration-history-1.0.9-1.0.11.md)

This instructor reference includes answer keys. Keep it separate from student handouts.

## How to read this register

Each entry shows the final exercise, which fields changed, and the previous value of any revised field. For a choice, output prediction or blank, the check mark identifies the correct option. For ordering tasks the lines appear in their correct sequence. The local grader now identifies the first misplaced line, including on questions with unchanged wording.

The comparison uses the preserved 51-lesson v1.0.0+1 phone build as the earlier content snapshot. The v1.0.8+9 app bundle was replaced during installation. Counts below are differences against the preserved snapshot. The session history records the question and walkthrough work in v1.0.9 and v1.0.10. Lesson and exercise IDs match across both snapshots.

## Coverage

| Unit | Worked steps | Choice | Output | Blank | Order |
|---|---:|---:|---:|---:|---:|
| 1. First Steps: Output and Types | 12 | 6 | 4 | 3 | 2 |
| 2. Variables and Calculations | 12 | 4 | 6 | 3 | 2 |
| 3. Making Decisions | 10 | 4 | 7 | 3 | 1 |
| 4. Read user input | 9 | 10 | 5 | 0 | 0 |
| 5. Repeating with Loops | 20 | 5 | 6 | 3 | 1 |
| 6. Reusable Functions | 13 | 5 | 6 | 3 | 1 |
| 7. Arrays and Strings | 12 | 2 | 9 | 3 | 1 |
| 8. Modern collections | 12 | 10 | 5 | 0 | 0 |
| 9. References and pointers | 12 | 8 | 7 | 0 | 0 |
| 10. Objects and constructors | 13 | 13 | 2 | 0 | 0 |
| 11. Organize and extend your code | 12 | 12 | 3 | 0 | 0 |
| 12. Records and lookup | 12 | 3 | 6 | 3 | 3 |
| 13. Algorithms on collections | 11 | 3 | 6 | 3 | 3 |
| 14. Files and text streams | 11 | 3 | 6 | 3 | 3 |
| 15. Errors and testing | 10 | 4 | 6 | 3 | 2 |
| 16. Generic code and lifetime | 12 | 3 | 6 | 3 | 3 |
| 17. Final project · Quiz tracker | 15 | 3 | 6 | 3 | 3 |
| **Total** | **208** | **98** | **96** | **36** | **25** |

The records differ on 247 of 255 questions. Changes overlap across 230 feedback arrays, 146 hints, 73 option sets, 42 general explanations, 21 prompts and 13 code snippets. Eight ordering records use the same source text. Across the 51 lessons, 33 learning outcomes and 12 worked examples differ. All 51 now have walkthroughs.

## Unit 1 · First Steps: Output and Types

### Lesson 1 · Meet a C++ Program

Understand the entry point and follow statements in sequence.

**Current example**

```cpp
#include <iostream>

int main() {
    // Show a welcome message.
    std::cout << "Welcome!";
    return 0;
}
```

**Walkthrough**

1. **Line 3** — Start in main. The opening brace marks the beginning of the instructions.  
   <code>Output is empty</code>
2. **Line 4** — Two slashes start a comment. The computer skips the rest of this line.  
   <code>Output is empty</code>
3. **Line 5** — Send the characters between the quotes to the screen. The quotes stay in the code.  
   <code>Output → Welcome!</code>
4. **Line 6** — Return zero to tell the operating system the program finished successfully. This adds nothing to the screen.  
   <code>Output → Welcome!</code>

#### u1-l1-q1 · Choose one answer

Where does execution begin in this small C++ program?

Changed fields — per-option feedback.

**Hint** — Look for the function that contains the instructions.

- **✓** <code>Inside main</code> — For these programs, execution begins in the body of main.
- <code>Inside a // comment</code> — Comments are skipped when the program runs.
- <code>At the last semicolon</code> — A semicolon ends a statement. It cannot start the program.
- <code>Inside the header file</code> — A header supplies declarations for your program.

#### u1-l1-q2 · Fill the blank

Choose the punctuation that completes this output statement.


```cpp
std::cout << "Hello"___
```

Changed fields — per-option feedback.

**Hint** — Most individual C++ statements end with the same punctuation.

- <code>:</code> — A colon can introduce a label. It cannot finish this statement.
- <code>,</code> — A comma would leave the expression waiting for another part.
- **✓** <code>;</code> — The semicolon ends the statement: std::cout &lt;&lt; &quot;Hello&quot;;
- <code>.</code> — A dot selects a member of an object.

#### u1-l1-q3 · Predict the output

What appears on the screen?


```cpp
// std::cout << "Hidden";
std::cout << "Visible";
```

Changed fields — per-option feedback.

**Hint** — A // comment lasts until the end of its line.

- <code>HiddenVisible</code> — The two slashes hide the entire first line.
- **✓** <code>Visible</code> — The first line is a comment, so only the second line executes and prints Visible.
- <code>Hidden</code> — Hidden is on the commented line. Read the line after it.
- <code>Nothing</code> — The comment stops at the newline, leaving the second statement active.

#### u1-l1-q4 · Choose one answer

What do the curly braces around the body of main mark?

Changed fields — per-option feedback.

**Hint** — Several instructions can belong to one group.

- <code>A text message</code> — Text is written between double quotes.
- <code>A decimal number</code> — Decimal numbers use a decimal point.
- <code>The end of every statement</code> — A semicolon usually ends a simple statement.
- **✓** <code>A block of code</code> — Curly braces group the statements that belong to the function body.

#### u1-l1-q5 · Order the code

Arrange this complete program to print Hi and then finish successfully.

Original question retained. The local grader now highlights the first misplaced line.

**Hint** — Put the header first, then open main, do the output, and finish.

**Correct sequence**

```cpp
#include <iostream>
int main() {
    std::cout << "Hi";
    return 0;
}
```

The header provides cout. The output runs inside main before return 0; and the closing brace.

### Lesson 2 · Printing Clearly

Combine text, numbers, spaces, and line breaks.

**Current example**

```cpp
std::cout << "Score: " << 12 << "\n";
std::cout << "Well done!";
// Screen:
// Score: 12
// Well done!
```

**Walkthrough**

1. **Line 1** — Read the insertions from left to right. The label ends with a space, followed by the number 12.  
   <code>Output → Score: 12</code>
2. **Line 1** — The backslash and n move the cursor to the next line.  
   <code>Cursor → line 2</code>
3. **Line 2** — The second message starts on that new line.  
   <code>Output → Score: 12<br>Well done!</code>

#### u1-l2-q1 · Predict the output

What is printed?


```cpp
std::cout << "Room" << 7;
```

Changed fields — per-option feedback.

**Hint** — No space is added automatically.

- <code>Room 7</code> — Output adds no space between the two values.
- <code>7Room</code> — Read the values from left to right.
- **✓** <code>Room7</code> — The literal Room has no trailing space, so the number touches it: Room7.
- <code>Room</code> — The second &lt;&lt; sends the number to the same stream.

#### u1-l2-q2 · Fill the blank

Choose the operator that sends this message to the screen.


```cpp
std::cout ___ "Ready";
```

Changed fields — per-option feedback.

**Hint** — The output operator points toward cout.

- <code>&gt;&gt;</code> — The input stream uses &gt;&gt; to read a value.
- **✓** <code>&lt;&lt;</code> — std::cout uses &lt;&lt; to insert a value into the output stream.
- <code>==</code> — Equality compares two values.
- <code>+</code> — Addition cannot send a message to a stream.

#### u1-l2-q3 · Predict the output

What is printed?


```cpp
std::cout << "A\nB";
```

Changed fields — per-option feedback.

**Hint** — The escape sequence \n creates a line break.

- <code>A B</code> — The escape sequence moves the cursor to another line.
- <code>AB</code> — The escape sequence changes the layout between A and B.
- <code>A\nB</code> — A single backslash starts an escape sequence inside the string.
- **✓** <code>A<br>B</code> — A is printed on the first line and B on the next line.

#### u1-l2-q4 · Choose one answer

Which statement prints exactly Total: 5?

Changed fields — per-option feedback.

**Hint** — The required output includes a space after the colon.

- **✓** <code>std::cout &lt;&lt; &quot;Total: &quot; &lt;&lt; 5;</code> — The text literal supplies Total: and its trailing space, then cout prints the number 5.
- <code>std::cout &lt;&lt; &quot;Total:&quot; &lt;&lt; 5;</code> — Look just after the colon. This version omits the space.
- <code>std::cout &lt;&lt; Total &lt;&lt; 5;</code> — Without quotes, C++ treats Total as a name.
- <code>std::cout &lt;&lt; &quot;Total: 5 + 0&quot;;</code> — The plus sign inside the quotes prints literally.

#### u1-l2-q5 · Order the code

Order these statements so the screen shows Start, then Go, then Done on separate lines.

Original question retained. The local grader now highlights the first misplaced line.

**Hint** — Output follows the order of the statements.

**Correct sequence**

```cpp
std::cout << "Start\n";
std::cout << "Go\n";
std::cout << "Done";
```

Start and Go each include a newline. Done is printed last on its own line.

### Lesson 3 · Choosing Data Types

Distinguish whole numbers, decimal values, characters, and true/false values.

**Current example**

```cpp
int seats = 20;
double distance = 3.5;
char section = 'B';
bool open = true;
std::cout << seats << " " << distance << " " << section << " " << open;
// Screen: 20 3.5 B 1
```

**Walkthrough**

1. **Line 1** — Store the number of seats as a whole number.  
   <code>seats = 20</code>
2. **Line 2** — A double keeps the fractional part of the distance.  
   <code>distance = 3.5</code>
3. **Line 3** — Single quotes surround one character.  
   <code>section = &#x27;B&#x27;</code>
4. **Line 4** — A bool stores one of two truth values.  
   <code>open = true</code>
5. **Line 5** — Each quoted space separates two values. The default output for true is 1.  
   <code>Output → 20 3.5 B 1</code>

#### u1-l3-q1 · Choose one answer

Which type is the best fit for a count of 12 notebooks?

Changed fields — per-option feedback.

**Hint** — A count is a whole number.

- <code>bool</code> — A bool only distinguishes true and false.
- <code>char</code> — A char is intended for a single character.
- **✓** <code>int</code> — int represents whole numbers and is appropriate for counting notebooks.
- <code>double</code> — A double can store 12, but a notebook count only needs whole numbers.

#### u1-l3-q2 · Fill the blank

Choose a type that preserves the fractional part.


```cpp
___ temperature = 21.5;
```

Changed fields — per-option feedback.

**Hint** — The value includes half a degree.

- <code>int</code> — Converting 21.5 to int drops the fractional part.
- <code>bool</code> — Converting a nonzero number to bool gives true.
- <code>char</code> — A char cannot preserve the fractional part.
- **✓** <code>double</code> — double can represent fractional values. An int would not preserve the .5.

#### u1-l3-q3 · Choose one answer

Which literal represents one char?

Changed fields — per-option feedback.

**Hint** — Single quotes identify a character literal.

- <code>&quot;A&quot;</code> — Double quotes make a string literal, even around one letter.
- **✓** <code>&#x27;A&#x27;</code> — &#x27;A&#x27; is a character literal. &quot;A&quot; is a text literal, true is bool, and 65.0 is a decimal literal.
- <code>true</code> — This is a Boolean literal.
- <code>65.0</code> — A decimal point makes this a floating-point literal.

#### u1-l3-q4 · Predict the output

What is printed using the default bool formatting?


```cpp
std::cout << true << " " << false;
```

Changed fields — per-option feedback.

**Hint** — A true bool prints as one by default.

- **✓** <code>1 0</code> — Default stream formatting prints true as 1 and false as 0.
- <code>true false</code> — Words require the boolalpha setting.
- <code>0 1</code> — True is represented by one and false by zero.
- <code>True False</code> — The default output uses digits for Boolean values.

#### u1-l3-q5 · Choose one answer

Which value is a double literal?

Changed fields — per-option feedback.

**Hint** — Look for a numeric literal with a decimal point.

- <code>7</code> — Without a decimal point or exponent, 7 is an integer literal.
- <code>&#x27;7&#x27;</code> — Single quotes make this a character.
- **✓** <code>7.5</code> — 7.5 is a double literal; 7 is an integer, &#x27;7&#x27; is a character, and false is a bool.
- <code>false</code> — False is a Boolean value.

## Unit 2 · Variables and Calculations

### Lesson 4 · Store and Update Values

Declare variables and trace assignment step by step.

**Current example**

```cpp
int points = 4;
points = points + 3;
const int goal = 10;
std::cout << points << "/" << goal;
// Screen: 7/10
```

**Walkthrough**

1. **Line 1** — Give points its starting value.  
   <code>points = 4</code>
2. **Line 2** — Read the old value on the right, add 3, then store the result on the left.  
   <code>points = 7</code>
3. **Line 3** — The goal stays fixed because its declaration uses const.  
   <code>goal = 10</code>
4. **Line 4** — The slash is inside quotes, so it appears as text.  
   <code>Output → 7/10</code>

#### u2-l1-q1 · Predict the output

What is the final printed value?


```cpp
int count = 3;
count = 8;
std::cout << count;
```

Changed fields — per-option feedback.

**Hint** — Assignment replaces the stored value.

- <code>3</code> — That was the initial value. Follow the second assignment.
- **✓** <code>8</code> — The second statement replaces 3 with 8, so cout reads 8.
- <code>11</code> — An assignment replaces the old value. Addition would need +.
- <code>38</code> — Only one value is sent to the output stream.

#### u2-l1-q2 · Fill the blank

Complete the declaration of a whole-number variable named books.


```cpp
___ books = 6;
```

Changed fields — per-option feedback.

**Hint** — Choose a type for a whole-number count.

- <code>char</code> — A char is normally used for a single character.
- <code>bool</code> — A bool would store true for any nonzero count.
- **✓** <code>int</code> — int books = 6; declares books and initializes it to the integer 6.
- <code>return</code> — Return ends a function. A declaration starts with a type.

#### u2-l1-q3 · Choose one answer

Which is a valid variable name?

Changed fields — per-option feedback.

**Hint** — An underscore is allowed; a leading digit is not.

- <code>2scores</code> — A name cannot begin with a digit.
- <code>total scores</code> — Spaces separate tokens in C++.
- <code>class</code> — This word is reserved for declaring a class.
- **✓** <code>total_scores</code> — total_scores is valid. The others start with a digit, contain a space, or use the reserved keyword class.

#### u2-l1-q4 · Choose one answer

After const int days = 7;, which statement can you add without trying to change days?

Changed fields — per-option feedback.

**Hint** — A constant can be read but cannot be reassigned.

- **✓** <code>std::cout &lt;&lt; days;</code> — Printing days only reads its value. All three other options attempt to modify a const variable.
- <code>days = 8;</code> — Assigning 8 attempts to overwrite a constant.
- <code>days += 1;</code> — Adding one with += modifies the original variable.
- <code>days++;</code> — Incrementing tries to write a new value.

#### u2-l1-q5 · Order the code

Arrange these statements to initialize tickets to 2, add 3, and print the updated value.

Original question retained. The local grader now highlights the first misplaced line.

**Hint** — Declare before updating; print after updating.

**Correct sequence**

```cpp
int tickets = 2;
tickets = tickets + 3;
std::cout << tickets;
```

The declaration creates tickets with value 2. Assignment changes it to 5, which is then printed.

### Lesson 5 · Arithmetic Rules

Use arithmetic operators and predict precedence and integer division.

**Current example**

```cpp
std::cout << 7 / 2 << " ";  // 3: integer division
std::cout << 7.0 / 2 << " "; // 3.5: decimal division
std::cout << 7 % 2;          // 1: remainder
```

**Walkthrough**

1. **Line 1** — Both inputs are whole numbers. Two fits into seven three whole times.  
   <code>Output → 3</code>
2. **Line 2** — Writing 7.0 makes the calculation use decimal division.  
   <code>Output → 3 3.5</code>
3. **Line 3** — After taking three pairs from seven, one is left over. The percent operator gives that remainder.  
   <code>Output → 3 3.5 1</code>

#### u2-l2-q1 · Predict the output

What is printed?


```cpp
std::cout << 2 + 3 * 4;
```

Changed fields — per-option feedback.

**Hint** — Multiplication happens first.

- <code>20</code> — Multiplication runs before the addition here.
- **✓** <code>14</code> — First 3 * 4 gives 12; then 2 + 12 gives 14.
- <code>24</code> — The first operation between 2 and 3 is addition.
- <code>9</code> — Multiply 3 by 4 before adding 2.

#### u2-l2-q2 · Predict the output

What is printed?


```cpp
std::cout << 9 / 4;
```

Changed fields — per-option feedback.

**Hint** — Both operands are integers.

- <code>2.25</code> — Both operands are integers, so the fractional part is discarded.
- <code>3</code> — Integer division truncates toward zero.
- <code>1</code> — One is the remainder. The slash asks for the quotient.
- **✓** <code>2</code> — Integer division discards the fractional part, so 9 / 4 is 2.

#### u2-l2-q3 · Fill the blank

Choose the operator that produces the remainder 2.


```cpp
std::cout << 14 ___ 4;
```

Changed fields — per-option feedback.

**Hint** — Think of the amount left after making groups of four.

- **✓** <code>%</code> — 14 contains three complete groups of 4, with remainder 2. The remainder operator is %.
- <code>/</code> — Division gives the quotient 3.
- <code>*</code> — Multiplication gives 56.
- <code>+</code> — Addition gives 18.

#### u2-l2-q4 · Choose one answer

Which expression evaluates to 20?

Changed fields — per-option feedback.

**Hint** — Group the addition before multiplying.

- <code>2 + 3 * 4</code> — Multiplication runs first, giving 2 + 12.
- <code>2 * (3 + 4)</code> — Inside the parentheses, 3 + 4 gives 7. Doubling it gives 14.
- **✓** <code>(2 + 3) * 4</code> — Parentheses make 2 + 3 happen first, so 5 * 4 evaluates to 20.
- <code>2 + (3 * 4)</code> — The parentheses keep multiplication first, giving 14.

#### u2-l2-q5 · Predict the output

What is printed?


```cpp
double average = 9.0 / 4;
std::cout << average;
```

Changed fields — per-option feedback.

**Hint** — One operand has a decimal point.

- <code>2</code> — The decimal point in 9.0 makes the division floating-point.
- **✓** <code>2.25</code> — Because 9.0 is a double, division preserves the fractional result 2.25.
- <code>2.0</code> — The calculation keeps the fractional part of 9 divided by 4.
- <code>3.25</code> — Four fits twice into nine with one left over.

### Lesson 6 · Make Values Change

Use compound assignments and keep independent variables straight.

**Current example**

```cpp
int coins = 5;
int saved = coins;
coins += 2;
coins++;
std::cout << coins << " " << saved;
// Screen: 8 5
```

**Walkthrough**

1. **Line 1** — Start the counter at five.  
   <code>coins = 5</code>
2. **Line 2** — Copy the current value into a separate variable.  
   <code>coins = 5, saved = 5</code>
3. **Line 3** — Add two to coins. The copy stays unchanged.  
   <code>coins = 7, saved = 5</code>
4. **Line 4** — The two plus signs increase coins by one.  
   <code>coins = 8, saved = 5</code>
5. **Line 5** — Print the current count followed by the saved copy.  
   <code>Output → 8 5</code>

#### u2-l3-q1 · Predict the output

What is printed?


```cpp
int energy = 10;
energy -= 3;
energy++;
std::cout << energy;
```

Changed fields — per-option feedback.

**Hint** — Subtract three, then add one.

- <code>6</code> — The final ++ increases the value.
- <code>7</code> — There is one more statement after subtracting 3.
- **✓** <code>8</code> — Energy changes from 10 to 7 and then to 8.
- <code>11</code> — Subtract 3 before incrementing.

#### u2-l3-q2 · Fill the blank

Choose the operator that adds 4 to score.


```cpp
score ___ 4;
```

Changed fields — per-option feedback.

**Hint** — The operator should combine addition with assignment.

- <code>-=</code> — This subtracts four from the score.
- <code>*=</code> — This multiplies the score by four.
- <code>==</code> — This compares the values and leaves score unchanged.
- **✓** <code>+=</code> — score += 4; stores score + 4 back into score.

#### u2-l3-q3 · Predict the output

What is printed?


```cpp
int a = 2;
int b = a;
a = 9;
std::cout << b;
```

Changed fields — per-option feedback.

**Hint** — b received a copy at the moment it was initialized.

- **✓** <code>2</code> — b was initialized with 2. Changing a later does not change b.
- <code>9</code> — The assignment to a comes after b received its copy.
- <code>11</code> — There is no addition here. Trace the copy into b.
- <code>0</code> — The initializer gives b a value immediately.

#### u2-l3-q4 · Choose one answer

Which standalone statement reduces lives by exactly one?

Changed fields — per-option feedback.

**Hint** — Look for the decrement operator.

- <code>lives++;</code> — This increases the counter.
- **✓** <code>lives--;</code> — lives--; subtracts one from the current value. Assigning 1 would replace the value instead.
- <code>lives *= 2;</code> — Multiplication by two doubles the counter.
- <code>lives = 1;</code> — This replaces the counter with a fixed value.

#### u2-l3-q5 · Order the code

Arrange the statements to start at 3, double the value, then subtract 1, then print 5.

Original question retained. The local grader now highlights the first misplaced line.

**Hint** — The required sequence is initialize, multiply, subtract, print.

**Correct sequence**

```cpp
int value = 3;
value *= 2;
value -= 1;
std::cout << value;
```

The values are 3, then 6, then 5. Printing last displays 5.

## Unit 3 · Making Decisions

### Lesson 7 · Compare and Combine

Build true/false expressions with comparisons and logical operators.

**Current example**

```cpp
int age = 20;
bool inRange = (age >= 18) && (age <= 25);
std::cout << inRange;
// Screen: 1
```

**Walkthrough**

1. **Line 1** — Store the age to check.  
   <code>age = 20</code>
2. **Line 2** — Check both comparisons. Twenty meets the minimum and stays below the maximum.  
   <code>true &amp;&amp; true</code>
3. **Line 2** — The double ampersand requires both tests to pass.  
   <code>inRange = true</code>
4. **Line 3** — By default, the stream shows true as a digit.  
   <code>Output → 1</code>

#### u3-l1-q1 · Fill the blank

Complete the comparison that tests whether score equals 10.


```cpp
bool reached = (score ___ 10);
```

Changed fields — per-option feedback.

**Hint** — Testing equality is different from assignment.

- <code>=</code> — A single equals sign assigns a value.
- **✓** <code>==</code> — == compares values and returns true when both are equal.
- <code>+=</code> — This adds ten to the current score.
- <code>!=</code> — This tests for different values.

#### u3-l1-q2 · Predict the output

What is printed with default bool formatting?


```cpp
int age = 16;
std::cout << ((age >= 18) && (age <= 25));
```

Changed fields — per-option feedback.

**Hint** — AND needs both conditions to be true.

- <code>1</code> — The age fails the lower bound, so both conditions cannot hold.
- <code>16</code> — The stream receives the comparison result, not the age.
- <code>18</code> — The lower limit is used only in the comparison.
- **✓** <code>0</code> — age &gt;= 18 is false, so the entire AND expression is false and prints 0.

#### u3-l1-q3 · Choose one answer

Which expression is true when at least one of hasCard or hasTicket is true?

Changed fields — per-option feedback.

**Hint** — At least one describes logical OR.

- **✓** <code>hasCard || hasTicket</code> — || is true when either operand is true, including when both are true.
- <code>hasCard &amp;&amp; hasTicket</code> — This requires both items.
- <code>!hasCard &amp;&amp; !hasTicket</code> — This requires both items to be absent.
- <code>hasCard == hasTicket</code> — Equality would also accept someone who has neither item.

#### u3-l1-q4 · Predict the output

What is printed?


```cpp
bool raining = false;
std::cout << !raining;
```

Changed fields — per-option feedback.

**Hint** — NOT reverses false to true.

- <code>false</code> — The negation flips the original value before printing.
- <code>0</code> — Negating false produces true.
- **✓** <code>1</code> — !false is true, which cout prints as 1 by default.
- <code>raining</code> — The variable name is evaluated before output.

#### u3-l1-q5 · Choose one answer

Which expression correctly checks that x is between 1 and 5, including both ends?

Changed fields — per-option feedback.

**Hint** — Check both boundaries using two comparisons.

- <code>1 &lt;= x &lt;= 5</code> — C++ evaluates the first comparison to a Boolean before comparing it to 5.
- **✓** <code>(x &gt;= 1) &amp;&amp; (x &lt;= 5)</code> — The &amp;&amp; expression requires x to be at least 1 and at most 5. The strict comparisons would exclude the endpoints.
- <code>(x &lt; 1) || (x &gt; 5)</code> — This tests for values outside the range.
- <code>(x &gt; 1) &amp;&amp; (x &lt; 5)</code> — Strict comparisons leave out both endpoints.

### Lesson 8 · Choose with if and else

Run a block conditionally and handle the alternative.

**Current example**

```cpp
int score = 7;
if (score >= 5) {
    std::cout << "Pass";
} else {
    std::cout << "Try again";
}
// Screen: Pass
```

**Walkthrough**

1. **Line 1** — Start with seven points.  
   <code>score = 7</code>
2. **Line 2** — Seven is at least five. Enter the first block.  
   <code>7 &gt;= 5 → true</code>
3. **Line 3** — Print the success message. The alternative block is skipped.  
   <code>Output → Pass</code>

#### u3-l2-q1 · Predict the output

What is printed?


```cpp
int coins = 3;
if (coins >= 5) {
    std::cout << "Buy";
} else {
    std::cout << "Save";
}
```

Changed fields — per-option feedback.

**Hint** — Compare 3 with the required 5.

- <code>Buy</code> — Three coins fall short of the five required.
- <code>BuySave</code> — Only one branch of this if/else can run.
- **✓** <code>Save</code> — The condition is false, so only the else block prints Save.
- <code>Nothing</code> — The else branch still runs when the test fails.

#### u3-l2-q2 · Fill the blank

Complete the keyword for the false branch.


```cpp
if (ready) {
    std::cout << "Go";
} ___ {
    std::cout << "Wait";
}
```

Changed fields — per-option feedback.

**Hint** — The alternative branch follows an if block.

- <code>while</code> — A while loop needs its own condition.
- <code>return</code> — Return exits a function instead of choosing another branch.
- <code>if</code> — A new if requires a condition.
- **✓** <code>else</code> — else provides the block that executes when ready is false.

#### u3-l2-q3 · Predict the output

What is printed?


```cpp
int n = 2;
if (n > 5) {
    std::cout << "A";
}
std::cout << "B";
```

Changed fields — per-option feedback.

**Hint** — The last statement is outside the if block.

- **✓** <code>B</code> — The false condition skips A. The unconditional statement still prints B.
- <code>A</code> — The condition is false, and the last print is outside the block.
- <code>AB</code> — Two is too small for the first print to run.
- <code>Nothing</code> — The closing brace comes before the final print.

#### u3-l2-q4 · Choose one answer

Which condition should guard an action allowed at a score of 50 or higher?

Changed fields — per-option feedback.

**Hint** — A score of exactly 50 must qualify.

- <code>score &gt; 50</code> — A strict greater-than test excludes 50.
- **✓** <code>score &gt;= 50</code> — &gt;= includes the boundary value 50 and every larger value.
- <code>score == 51</code> — Equality accepts only a single score.
- <code>score &lt; 50</code> — This accepts scores below the threshold.

#### u3-l2-q5 · Order the code

Arrange these lines into an if block that prints Open when seats is positive.

Original question retained. The local grader now highlights the first misplaced line.

**Hint** — Declare seats before checking it; place output inside the block.

**Correct sequence**

```cpp
int seats = 2;
if (seats > 0) {
    std::cout << "Open";
}
```

seats is initialized to 2, the condition is true, and the body prints Open.

### Lesson 9 · Several Possible Paths

Use ordered else-if checks and distinguish them from separate if statements.

**Current example**

```cpp
int score = 82;
if (score >= 80) {
    std::cout << "Gold";
} else if (score >= 50) {
    std::cout << "Silver";
} else {
    std::cout << "Practice";
}
// Screen: Gold
```

**Walkthrough**

1. **Line 1** — The score is 82.  
   <code>score = 82</code>
2. **Line 2** — Test the highest threshold first. This condition succeeds.  
   <code>82 &gt;= 80 → true</code>
3. **Line 3** — Print the first matching reward and skip every remaining branch, even though 82 is also above 50.  
   <code>Output → Gold</code>

#### u3-l3-q1 · Predict the output

What is printed?


```cpp
int score = 65;
if (score >= 80) {
    std::cout << "Gold";
} else if (score >= 50) {
    std::cout << "Silver";
} else {
    std::cout << "Practice";
}
```

Changed fields — per-option feedback.

**Hint** — The first test fails; continue to the next one.

- <code>Gold</code> — Gold needs at least 80 points.
- <code>Practice</code> — Check the middle threshold before taking the last branch.
- <code>GoldSilver</code> — An else-if chain stops after the first match.
- **✓** <code>Silver</code> — 65 is below 80 but at least 50, so the second branch prints Silver.

#### u3-l3-q2 · Choose one answer

If both the first if condition and a later else-if condition are true, which branch runs?

Changed fields — per-option feedback.

**Hint** — A chain stops choosing after its first match.

- **✓** <code>Only the first matching branch</code> — An if/else-if chain runs one branch: the first whose condition is true.
- <code>Both branches</code> — A match skips the remaining branches.
- <code>Only the final else</code> — The final else runs only if every earlier test fails.
- <code>Neither branch</code> — At least one test succeeds here.

#### u3-l3-q3 · Predict the output

What is printed by these two independent if statements?


```cpp
int n = 8;
if (n > 3) { std::cout << "A"; }
if (n > 6) { std::cout << "B"; }
```

Changed fields — per-option feedback.

**Hint** — There is no else connecting the statements.

- <code>A</code> — The next if gets its own test even when the first succeeds.
- **✓** <code>AB</code> — Both independent conditions are true, so A and then B are printed.
- <code>B</code> — The first condition also passes.
- <code>Nothing</code> — Check each condition independently.

#### u3-l3-q4 · Fill the blank

Complete the second threshold so scores 50 through 79 get Silver.


```cpp
if (score >= 80) {
    std::cout << "Gold";
} else if (___) {
    std::cout << "Silver";
} else {
    std::cout << "Practice";
}
```

Changed fields — per-option feedback.

**Hint** — The earlier branch has already handled 80 and above.

- <code>score &gt; 50</code> — This excludes exactly 50.
- <code>score &lt; 50</code> — This selects the lower tier.
- **✓** <code>score &gt;= 50</code> — score &gt;= 50 includes 50. Because the first test failed, this branch can only receive scores below 80.
- <code>score == 79</code> — This accepts just one score.

#### u3-l3-q5 · Predict the output

What is printed at the boundary?


```cpp
int temperature = 0;
if (temperature < 0) {
    std::cout << "Below";
} else if (temperature == 0) {
    std::cout << "Zero";
} else {
    std::cout << "Above";
}
```

Changed fields — per-option feedback.

**Hint** — Zero is not less than zero.

- <code>Below</code> — Zero is equal to the boundary.
- <code>Above</code> — Zero is not above the boundary.
- <code>BelowZero</code> — The branches are mutually exclusive.
- **✓** <code>Zero</code> — The first condition is false and equality is true, so the middle branch prints Zero.

## Unit 4 · Read user input

### Lesson 10 · Read numbers and words

Read numbers and individual words from the keyboard.

Earlier description — Read numbers and words

**Current example**

```cpp
int age=0;
std::cin >> age;
```

**Walkthrough**

1. **Line 1** — Reserve a whole-number variable and start it at zero.  
   <code>age = 0</code>
2. **Line 2** — Suppose you type 19 and press Enter. The input stream reads those digits as one integer.  
   <code>Input → 19</code>
3. **Line 2** — The extraction replaces the old value. No output statement has run.  
   <code>age = 19</code>

#### input-l1-q1 · Choose one answer

Which expression reads an integer into age?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Look for the input stream and arrows pointing toward the variable.

- **✓** <code>std::cin &gt;&gt; age;</code> — std::cin uses &gt;&gt; to extract input into age. &lt;&lt; sends output when used with std::cout.
- <code>std::cin &lt;&lt; age;</code> — These arrows point the wrong way for input.
- <code>std::cout &gt;&gt; age;</code> — cout sends data to the screen.
- <code>std::cin = age;</code> — Assignment cannot read a number from a stream.

#### input-l1-q2 · Predict the output

Input is 4 7. What is a + b after the reads?


```cpp
int a=0,b=0; std::cin >> a >> b;
```

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Write down a and b separately before adding.

- <code>4</code> — This is only the first input.
- <code>7</code> — Include the number already stored in a.
- **✓** <code>11</code> — The first extraction stores 4 in a and the next stores 7 in b, so their sum is 11.
- <code>47</code> — The variables hold numbers, so + adds their values.

#### input-l1-q3 · Choose one answer

Which header declares std::cin?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Which header also declares the standard output stream?

- <code>&lt;vector&gt;</code> — This header supplies a growable collection.
- **✓** <code>&lt;iostream&gt;</code> — The standard input and output stream objects are declared in &lt;iostream&gt;.
- <code>&lt;cmath&gt;</code> — This header supplies mathematical functions.
- <code>&lt;memory&gt;</code> — This header supplies tools such as smart pointers.

#### input-l1-q4 · Predict the output

Input is Ada Lovelace. What does name contain?


```cpp
std::string name; std::cin >> name;
```

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Stop at the first space after the name.

- <code>Ada Lovelace</code> — The space ends the first extraction.
- <code>Lovelace</code> — Extraction starts with the first word.
- <code>An empty string</code> — A word is available to read.
- **✓** <code>Ada</code> — Extraction into a string reads one whitespace-delimited word, so name is Ada.

#### input-l1-q5 · Predict the output

Input is 9 followed by Enter. What is score after the read?


```cpp
int score=0; std::cin >> score;
```

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Pressing Enter completes the input. Trace only the digits.

- <code>0</code> — The stream reads a valid number here.
- **✓** <code>9</code> — Formatted integer extraction parses the input number and stores 9 in score.
- <code>10</code> — Pressing Enter does not increase the value.
- <code>The character Enter</code> — Enter marks the end of the input line.

### Lesson 11 · Read a full line

Keep spaces when reading a full line of text.

Earlier description — Read a full line

**Current example**

```cpp
std::string fullName;
std::getline(std::cin, fullName);
```

**Walkthrough**

1. **Line 1** — Create an empty string for the whole name.  
   <code>fullName = &quot;&quot;</code>
2. **Line 2** — Imagine typing two words separated by a space, then pressing Enter.  
   <code>Input → Ada Lovelace</code>
3. **Line 2** — Read through the space and stop at the newline. The newline itself stays out of the name.  
   <code>fullName = &quot;Ada Lovelace&quot;</code>

#### input-l2-q1 · Choose one answer

Which call reads a whole line including spaces into text?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Look for the operation that stops at a newline.

- <code>std::cin &gt;&gt; text;</code> — Extraction into a string stops at the first space.
- **✓** <code>std::getline(std::cin, text);</code> — std::getline reads the full line. Extraction with &gt;&gt; normally stops at the first whitespace.
- <code>std::cout &lt;&lt; text;</code> — This writes existing text to the screen.
- <code>text.getline();</code> — A string has no getline member.

#### input-l2-q2 · Predict the output

The next input line is New Cairo. What does city contain?


```cpp
std::string city; std::getline(std::cin, city);
```

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Decide whether the space or the end of the line stops this read.

- <code>New</code> — A space does not end a getline call.
- <code>Cairo</code> — The first word stays in the result too.
- **✓** <code>New Cairo</code> — getline stores New Cairo, including the space, but consumes rather than stores the newline.
- <code>New Cairo followed by a stored newline</code> — The newline is consumed as a delimiter.

#### input-l2-q3 · Choose one answer

Why can getline immediately after reading a number produce an empty string?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Check what remains after reading the last digit.

- **✓** <code>The preceding &gt;&gt; can leave the newline in the stream</code> — getline encounters the newline left after formatted numeric input and returns an empty line.
- <code>Strings cannot follow integers</code> — Strings and integers can share an input stream.
- <code>getline deletes every space</code> — Spaces inside a line are preserved.
- <code>cin can read only once</code> — You can read many values from a stream.

#### input-l2-q4 · Choose one answer

Which call skips leading whitespace before reading a nonempty name line?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — The first argument must be an input stream with leftover whitespace handled.

- <code>std::getline(std::cout, name);</code> — cout is an output stream.
- <code>std::cin &lt;&lt; name;</code> — Use an input operation with cin.
- <code>std::getline(name, std::cin);</code> — The input stream belongs in the first argument.
- **✓** <code>std::getline(std::cin &gt;&gt; std::ws, name);</code> — std::ws consumes leading whitespace before getline reads the remainder of the line.

#### input-l2-q5 · Choose one answer

When is std::ws unsuitable?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Consider whether a leading space is part of the data.

- <code>When every name has one word</code> — A single word needs no leading spaces here.
- **✓** <code>When leading spaces or blank lines must be preserved</code> — std::ws removes leading whitespace and can skip blank lines, so omit it when those are meaningful input.
- <code>When using a string</code> — A string can receive the text left after whitespace is skipped.
- <code>When the line contains letters</code> — Letters are left untouched by the whitespace manipulator.

### Lesson 12 · Check input before use

Detect an unsuccessful read and decide how to recover.

Earlier description — Check input before use

**Current example**

```cpp
int n=0;
if (std::cin >> n) { std::cout << n; }
else { std::cout << "Invalid input"; }
```

**Walkthrough**

1. **Line 1** — Start with a whole-number variable.  
   <code>n = 0</code>
2. **Line 2** — Try typing cat. An integer cannot start with c, so extraction fails and the success branch is skipped.  
   <code>Input → cat</code>
3. **Line 3** — The alternative branch tells the user what happened.  
   <code>Output → Invalid input</code>

#### input-l3-q1 · Choose one answer

What does if (std::cin &gt;&gt; n) test?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Ask what an input stream knows about the last read.

- <code>Whether n is positive</code> — Negative numbers can also be read successfully.
- **✓** <code>Whether the input operation succeeded</code> — The stream condition reflects its state after extraction, not a numerical property of n.
- <code>Whether n is even</code> — Odd numbers are valid input too.
- <code>Whether the program has ended</code> — The condition tests the read operation.

#### input-l3-q2 · Predict the output

Input is abc. Which branch prints?


```cpp
int n=0; if(std::cin >> n) std::cout << "ok"; else std::cout << "invalid";
```

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Try reading the first character as part of a number.

- <code>ok</code> — The letters cannot be read as an integer.
- <code>abc</code> — Only the messages in the branches can be printed.
- **✓** <code>invalid</code> — abc cannot be parsed as an integer, so the stream condition is false and the else branch runs.
- <code>Both branches</code> — Only one branch runs.

#### input-l3-q3 · Choose one answer

Which expression checks for stream failure?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Negate the success condition of the stream.

- **✓** <code>!std::cin</code> — Stream conversion to bool reflects success; logical negation checks failure.
- <code>std::cin == 0</code> — Comparing a stream with an integer is invalid.
- <code>std::cin.empty()</code> — Input streams have no empty method.
- <code>std::cin &lt; 0</code> — Streams cannot be ordered against numbers.

#### input-l3-q4 · Choose one answer

What does std::cin.clear() do?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Separate the stream’s error flags from the text waiting to be read.

- <code>Removes all unread characters</code> — Discarding unread input requires a separate operation such as ignore.
- <code>Closes standard input</code> — The stream remains open.
- <code>Replaces the last integer with zero</code> — This changes the stream state, leaving the variable alone.
- **✓** <code>Resets stream error flags</code> — clear resets stream state flags. It does not itself discard the invalid characters still waiting in the input.

#### input-l3-q5 · Choose one answer

What is a safe response to invalid input in a beginner program?

Changed fields — hint, per-option feedback.

Earlier hint — Follow the extraction from left to right and distinguish a word from a full line.

**Hint** — Decide what must happen before you can trust the variable.

- <code>Use the result without checking</code> — A failed extraction cannot supply a reliable answer.
- <code>Multiply the stream by zero</code> — Arithmetic cannot repair a failed stream.
- **✓** <code>Report the error and stop or deliberately recover before retrying</code> — The program should not proceed as though a failed read succeeded. Recovery must handle the offending input.
- <code>Assume every input is valid</code> — A user can enter letters where a number is expected.

## Unit 5 · Repeating with Loops

### Lesson 13 · Repeat with while

Trace a condition-controlled loop and understand how it stops.

**Current example**

```cpp
int n = 1;
while (n <= 3) {
    std::cout << n;
    n++;
}
// Screen: 123; afterward n is 4
```

**Walkthrough**

1. **Line 1** — Set the counter before testing the condition.  
   <code>n = 1</code>
2. **Line 2** — One is at most three, so enter the loop.  
   <code>1 &lt;= 3 → true</code>
3. **Line 3** — Print the current counter with no space.  
   <code>Output → 1</code>
4. **Line 4** — Increase n and return to the test.  
   <code>n = 2</code>
5. **Line 3** — Two still passes. Print the next digit beside the first one.  
   <code>Output → 12</code>
6. **Line 4** — Advance the counter again.  
   <code>n = 3</code>
7. **Line 3** — Equality is allowed, so three also prints.  
   <code>Output → 123</code>
8. **Line 4** — The final update moves n past the limit.  
   <code>n = 4</code>
9. **Line 2** — Four fails the test. Leave the loop before another print.  
   <code>Output → 123</code>

#### u4-l1-q1 · Predict the output

What is printed?


```cpp
int n = 1;
while (n < 4) {
    std::cout << n;
    n++;
}
```

Changed fields — per-option feedback.

**Hint** — Print the current value before incrementing.

- <code>1234</code> — The test fails before 4 can print.
- **✓** <code>123</code> — The body runs with n equal to 1, 2, and 3. At 4 the condition becomes false.
- <code>234</code> — The first iteration starts at 1.
- <code>111</code> — The update changes n after each print.

#### u4-l1-q2 · Choose one answer

How many times does the loop body run?


```cpp
int n = 5;
while (n < 3) {
    n++;
}
```

Changed fields — per-option feedback.

**Hint** — A while condition is tested before the body.

- <code>Three</code> — Compare 5 to 3 before counting any iterations.
- <code>Once</code> — A while loop checks its condition before the first iteration.
- **✓** <code>Zero</code> — The initial value 5 does not satisfy n &lt; 3, so the body is skipped.
- <code>Forever</code> — The condition is already false.

#### u4-l1-q3 · Fill the blank

Choose the update that makes this loop reach its stopping condition.


```cpp
int n = 1;
while (n <= 3) {
    std::cout << n;
    ___;
}
```

Changed fields — per-option feedback.

**Hint** — n must increase until it is greater than 3.

- <code>n = 1</code> — Resetting to one repeats the same value.
- <code>n--</code> — Decreasing n moves it away from the stopping point.
- <code>n += 0</code> — Adding zero leaves n unchanged.
- **✓** <code>n++</code> — n++ advances n through 2, 3, and 4; the next condition check then stops the loop.

#### u4-l1-q4 · Predict the output

What value is printed after the loop finishes?


```cpp
int n = 0;
while (n < 3) {
    n++;
}
std::cout << n;
```

Changed fields — per-option feedback.

**Hint** — The final update makes the next condition false.

- **✓** <code>3</code> — The updates produce 1, 2, and 3. The loop stops when n is 3, and that value is printed.
- <code>2</code> — The update still runs when n is 2.
- <code>0</code> — The body changes the starting value.
- <code>4</code> — The test fails at 3 before another update.

#### u4-l1-q5 · Choose one answer

Why does this loop never finish on its own?


```cpp
int n = 1;
while (n < 3) {
    std::cout << n;
}
```

Changed fields — per-option feedback.

**Hint** — Find the statement that should change n.

- <code>cout resets n</code> — Printing leaves the variable unchanged.
- <code>The loop condition is checked only once</code> — The condition is checked before every iteration.
- **✓** <code>n never changes, so n &lt; 3 stays true</code> — There is no update to n. It remains 1, so the condition remains true.
- <code>A while loop always runs forever</code> — A while loop ends when its test becomes false.

### Lesson 14 · Count with for

Read the three parts of a for loop and avoid extra iterations.

**Current example**

```cpp
for (int i = 0; i < 3; i++) {
    std::cout << i;
}
// Screen: 012
```

**Walkthrough**

1. **Line 1** — Initialize i once and check that zero is below three.  
   <code>i = 0</code>
2. **Line 2** — Print the first digit.  
   <code>Output → 0</code>
3. **Line 1** — After the body, increase i and test again.  
   <code>i = 1</code>
4. **Line 2** — One is still below three, so append it.  
   <code>Output → 01</code>
5. **Line 2** — The next update gives two. Print it too.  
   <code>Output → 012</code>
6. **Line 1** — After the next update i equals three. The strict comparison stops the loop.  
   <code>3 &lt; 3 → false</code>

#### u4-l2-q1 · Predict the output

What is printed?


```cpp
for (int i = 2; i <= 4; i++) {
    std::cout << i;
}
```

Changed fields — per-option feedback.

**Hint** — The &lt;= comparison includes 4.

- <code>23</code> — Four still passes the test.
- <code>01234</code> — The initializer starts at 2.
- **✓** <code>234</code> — The loop body runs with i equal to 2, 3, and 4.
- <code>345</code> — The first value prints before the update.

#### u4-l2-q2 · Fill the blank

Fill the bound to run exactly four times, with i equal to 0, 1, 2, and 3.


```cpp
for (int i = 0; i < ___; i++) {
    std::cout << i;
}
```

Changed fields — per-option feedback.

**Hint** — The bound is the first value that should not run.

- <code>3</code> — Include the initial iteration at zero.
- <code>5</code> — Four fails the strict comparison.
- <code>0</code> — Zero passes the condition and starts the loop.
- **✓** <code>4</code> — i &lt; 4 includes 0 through 3, giving exactly four iterations.

#### u4-l2-q3 · Choose one answer

When does i++ run in this for loop?


```cpp
for (int i = 0; i < 3; i++) {
    std::cout << i;
}
```

Changed fields — per-option feedback.

**Hint** — The update belongs to each iteration.

- **✓** <code>After each completed body, before the next condition check</code> — The sequence is initialize once, check, run the body, update, and check again.
- <code>Only before the first condition check</code> — Only initialization happens once at the start.
- <code>Only once after the entire loop</code> — The update runs even when more iterations follow.
- <code>Before the initialization</code> — The counter must exist before the update.

#### u4-l2-q4 · Predict the output

What is printed?


```cpp
for (int i = 3; i > 0; i--) {
    std::cout << i;
}
```

Changed fields — per-option feedback.

**Hint** — The counter decreases, and zero fails the condition.

- <code>3210</code> — The condition fails at zero.
- **✓** <code>321</code> — The loop prints 3, 2, and 1. After decrementing to 0 it stops.
- <code>0123</code> — The counter starts high and decreases.
- <code>333</code> — The counter decreases after each print.

#### u4-l2-q5 · Choose one answer

How many stars are printed?


```cpp
for (int i = 0; i <= 3; i++) {
    std::cout << "*";
}
```

Changed fields — per-option feedback.

**Hint** — Include both endpoints 0 and 3.

- <code>Three</code> — The inclusive comparison also accepts 3.
- <code>Five</code> — Four fails the condition.
- **✓** <code>Four</code> — The values 0, 1, 2, and 3 all satisfy i &lt;= 3, so four stars are printed.
- <code>Zero</code> — Zero passes the initial test.

### Lesson 15 · Build Totals and Stop Early

Accumulate values, use break, and reason about nested repetition.

**Current example**

```cpp
int total = 0;
for (int i = 1; i <= 3; i++) {
    total += i;
}
std::cout << total;
// Screen: 6 (1 + 2 + 3)
```

**Walkthrough**

1. **Line 1** — The running sum starts at zero.  
   <code>total = 0</code>
2. **Line 3** — The first loop value is one. Add it to the sum.  
   <code>total = 0 + 1 = 1</code>
3. **Line 3** — The next loop value is two. Keep the previous sum.  
   <code>total = 1 + 2 = 3</code>
4. **Line 3** — The inclusive comparison lets three contribute as well.  
   <code>total = 3 + 3 = 6</code>
5. **Line 5** — Now the loop has ended. Print the sum once.  
   <code>Output → 6</code>

#### u4-l3-q1 · Predict the output

What is printed?


```cpp
int total = 0;
for (int i = 1; i <= 4; i++) {
    total += i;
}
std::cout << total;
```

Changed fields — per-option feedback.

**Hint** — Track the running sums after each addition.

- <code>4</code> — This counts iterations instead of summing the values.
- <code>6</code> — There is one final addition of 4.
- <code>0</code> — Zero is only the initial sum.
- **✓** <code>10</code> — The totals are 1, 3, 6, and 10, so the final output is 10.

#### u4-l3-q2 · Fill the blank

Choose the starting value for a sum accumulator.


```cpp
int total = ___;
for (int i = 1; i <= 3; i++) {
    total += i;
}
```

Changed fields — per-option feedback.

**Hint** — The starting value should add nothing to the sum.

- **✓** <code>0</code> — Zero is the additive identity. Starting at zero makes the final value exactly the sum of the loop values.
- <code>1</code> — This adds an unwanted extra one.
- <code>3</code> — This adds an unwanted extra three.
- <code>6</code> — Starting with six would count that much extra.

#### u4-l3-q3 · Predict the output

What is printed?


```cpp
for (int i = 1; i <= 5; i++) {
    if (i == 3) { break; }
    std::cout << i;
}
```

Changed fields — per-option feedback.

**Hint** — break happens before the output when i reaches 3.

- <code>123</code> — The break runs before the print at 3.
- **✓** <code>12</code> — The loop prints 1 and 2. At 3, break exits the loop before that value is printed.
- <code>12345</code> — The loop exits partway through the range.
- <code>45</code> — The loop never reaches 4.

#### u4-l3-q4 · Choose one answer

How many stars are printed in total?


```cpp
for (int row = 0; row < 2; row++) {
    for (int col = 0; col < 3; col++) {
        std::cout << "*";
    }
}
```

Changed fields — per-option feedback.

**Hint** — The inner loop runs three times for each of two outer iterations.

- <code>Two</code> — Each outer iteration starts a whole inner loop.
- <code>Three</code> — The inner loop runs more than once.
- **✓** <code>Six</code> — There are 2 outer iterations and 3 inner iterations each, so the statement prints 2 × 3 = 6 stars.
- <code>Five</code> — Nested loop counts multiply.

#### u4-l3-q5 · Order the code

Arrange the lines to calculate 1 + 2 + 3 and print the total after the loop.

Original question retained. The local grader now highlights the first misplaced line.

**Hint** — Initialize outside the loop, add inside it, and print afterward.

**Correct sequence**

```cpp
int total = 0;
for (int i = 1; i <= 3; i++) {
    total += i;
}
std::cout << total;
```

The accumulator survives all iterations and reaches 6. Printing after the closing brace displays the final sum once.

## Unit 6 · Reusable Functions

### Lesson 16 · Call a Function

Recognize function definitions, calls, and returned results.

**Current example**

```cpp
int answer() {
    return 42;
}

int main() {
    std::cout << answer();
    return 0;
}
// Screen: 42
```

**Walkthrough**

1. **Line 5** — Begin inside main. Defining answer above it did not run that function.  
   <code>Output is empty</code>
2. **Line 6** — The parentheses call answer. The output waits for a value.  
   <code>Call → answer()</code>
3. **Line 2** — Return the number to the waiting expression.  
   <code>Returned value → 42</code>
4. **Line 6** — Send the returned integer to the screen.  
   <code>Output → 42</code>

#### u5-l1-q1 · Choose one answer

Which expression calls a function named getScore that takes no arguments?

Changed fields — per-option feedback.

**Hint** — A call includes parentheses.

- <code>getScore</code> — The name alone refers to the function.
- **✓** <code>getScore()</code> — getScore() invokes the function. The bare name alone is not a call.
- <code>int getScore</code> — This looks like the beginning of a declaration.
- <code>return getScore</code> — The return keyword cannot supply the missing call parentheses.

#### u5-l1-q2 · Fill the blank

Complete the statement that returns the value 5 to the caller.


```cpp
int five() {
    ___ 5;
}
```

Changed fields — per-option feedback.

**Hint** — The keyword sends a result back.

- <code>cout</code> — Output displays a value without returning it.
- <code>break</code> — Break exits a loop or switch.
- **✓** <code>return</code> — return 5; ends the call and provides 5 as its result.
- <code>else</code> — Else introduces a branch.

#### u5-l1-q3 · Predict the output

What is printed by main?


```cpp
int value() {
    return 6;
}
int main() {
    std::cout << value() + 2;
    return 0;
}
```

Changed fields — per-option feedback.

**Hint** — Replace the call with its returned value.

- <code>6</code> — Add the 2 after the function returns.
- <code>62</code> — The plus operator adds the two integers.
- <code>2</code> — Include the value returned by the function.
- **✓** <code>8</code> — value() returns 6; the expression adds 2, so cout prints 8.

#### u5-l1-q4 · Choose one answer

What does the first int mean in int count() { return 3; }?

Changed fields — per-option feedback.

**Hint** — The word before the function name specifies the result type.

- **✓** <code>The function returns an integer</code> — The return type int means a successful return provides an integer value to the caller.
- <code>The function must run three times</code> — A return type does not set the number of calls.
- <code>The function takes one integer argument</code> — Parameters appear inside parentheses.
- <code>The function prints an integer automatically</code> — Displaying a value needs an output operation.

#### u5-l1-q5 · Order the code

Arrange these lines into a function named seven that returns 7.

Original question retained. The local grader now highlights the first misplaced line.

**Hint** — Start with the function signature and open brace.

**Correct sequence**

```cpp
int seven() {
    return 7;
}
```

The definition opens seven, returns its integer result, and closes the body.

### Lesson 17 · Parameters and Arguments

Send input values to a function and trace local copies.

**Current example**

```cpp
int add(int a, int b) {
    return a + b;
}
int main() {
    int total = add(3, 4);
    std::cout << total;
    return 0;
}
// Screen: 7
```

**Walkthrough**

1. **Line 5** — Call add with two arguments. Their order determines which parameter receives each number.  
   <code>a = 3, b = 4</code>
2. **Line 2** — Add the parameter values and send the result back.  
   <code>Returned value → 7</code>
3. **Line 5** — Store that result in the caller’s variable.  
   <code>total = 7</code>
4. **Line 6** — Printing happens in main after the function returns.  
   <code>Output → 7</code>

#### u5-l2-q1 · Predict the output

What is printed?


```cpp
int doubleIt(int n) { return n * 2; }
int main() {
    std::cout << doubleIt(4);
    return 0;
}
```

Changed fields — per-option feedback.

**Hint** — The parameter n receives 4.

- <code>4</code> — The function doubles the input.
- <code>6</code> — The expression multiplies by two.
- **✓** <code>8</code> — The function computes 4 * 2 and returns 8.
- <code>42</code> — Multiplication combines numerical values.

#### u5-l2-q2 · Fill the blank

Choose the parameter declaration for a function that squares an integer n.


```cpp
int square(___) {
    return n * n;
}
```

Changed fields — per-option feedback.

**Hint** — A parameter declaration needs both a type and a name.

- <code>n int</code> — Put the type before the parameter name.
- <code>return n</code> — A return statement belongs inside the body.
- <code>int</code> — The body uses n, so this parameter needs a name.
- **✓** <code>int n</code> — int n declares the integer parameter used in the function body.

#### u5-l2-q3 · Predict the output

What is printed?


```cpp
int difference(int a, int b) { return a - b; }
int main() {
    std::cout << difference(9, 4);
    return 0;
}
```

Changed fields — per-option feedback.

**Hint** — Arguments match parameters by position.

- **✓** <code>5</code> — a receives 9 and b receives 4, so the returned result is 9 - 4 = 5.
- <code>-5</code> — Check the order of subtraction.
- <code>13</code> — The operator between a and b is minus.
- <code>94</code> — The function performs arithmetic on both arguments.

#### u5-l2-q4 · Predict the output

What is printed after the function call?


```cpp
void change(int n) { n = 10; }
int main() {
    int original = 3;
    change(original);
    std::cout << original;
    return 0;
}
```

Changed fields — per-option feedback.

**Hint** — The plain int parameter is a copy.

- <code>10</code> — Ten is the value of the local copy.
- **✓** <code>3</code> — change modifies its own parameter n. The caller variable original remains 3. void means no value is returned.
- <code>13</code> — There is no addition in the caller.
- <code>0</code> — The original was initialized to three.

#### u5-l2-q5 · Choose one answer

In the call add(2, 5), what are 2 and 5 called?

Changed fields — per-option feedback.

**Hint** — These are the actual values supplied by the caller.

- <code>Return types</code> — A return type describes what comes back.
- <code>Function names</code> — The name identifies which function to call.
- **✓** <code>Arguments</code> — Arguments are the values passed at the call. Parameters are the named variables in the definition.
- <code>Comments</code> — Comments are ignored during execution.

### Lesson 18 · Return, void, and Scope

Distinguish returning from printing and keep local names in their scope.

**Current example**

```cpp
void greet() {
    std::cout << "Hi";
}
int twice(int n) {
    return n * 2;
}
int main() {
    greet();
    int result = twice(3);
    std::cout << result;
    return 0;
}
// Screen: Hi6
```

**Walkthrough**

1. **Line 8** — Start by calling greet from main.  
   <code>Call → greet()</code>
2. **Line 2** — The void function writes a message and finishes without supplying a value.  
   <code>Output → Hi</code>
3. **Line 9** — Call twice with the number three.  
   <code>n = 3</code>
4. **Line 5** — Return twice the input. The caller stores six in result.  
   <code>result = 6</code>
5. **Line 10** — Print the number immediately after the greeting. No space was added.  
   <code>Output → Hi6</code>

#### u5-l3-q1 · Choose one answer

Which return type means that a function returns no value?

Changed fields — per-option feedback.

**Hint** — It describes the absence of a returned value.

- <code>int</code> — int promises an integer result.
- <code>bool</code> — bool promises a true or false result.
- <code>double</code> — double promises a floating-point result.
- **✓** <code>void</code> — void functions do not provide a value to their caller, although their body can still perform actions.

#### u5-l3-q2 · Predict the output

What is printed?


```cpp
int number() { return 7; }
int main() {
    number();
    std::cout << "Done";
    return 0;
}
```

Changed fields — per-option feedback.

**Hint** — The returned result is not sent to cout.

- **✓** <code>Done</code> — number() returns 7, but main ignores that result. Only the explicit output prints Done.
- <code>7Done</code> — The caller ignores the returned number.
- <code>7</code> — The program only prints the message.
- <code>Nothing</code> — The statement that prints Done still runs.

#### u5-l3-q3 · Predict the output

What is printed?


```cpp
int choose(int n) {
    if (n > 0) { return 1; }
    return 0;
}
int main() {
    std::cout << choose(5);
    return 0;
}
```

Changed fields — per-option feedback.

**Hint** — Returning from the true branch ends the function call.

- <code>0</code> — The first return ends the call.
- **✓** <code>1</code> — 5 is positive, so return 1; executes. The later return 0; is not reached in this call.
- <code>10</code> — The two return statements cannot both run.
- <code>5</code> — The input is tested and then a separate value is returned.

#### u5-l3-q4 · Choose one answer

A variable named total is declared inside helper(). Where can that local name be used directly?

Changed fields — per-option feedback.

**Hint** — Local variables are limited to their scope.

- <code>In every function automatically</code> — Other functions have their own local variables.
- <code>Only inside main</code> — A local belongs to the block where it was declared.
- **✓** <code>In its declaring block after the declaration, and nested blocks unless hidden</code> — A block-local variable is available from its declaration within that block and its nested blocks unless another declaration hides it. It does not become a variable in main.
- <code>Anywhere in the file before its declaration</code> — The name becomes available only after its declaration.

#### u5-l3-q5 · Fill the blank

Choose the return type for a function that reports whether n is positive.


```cpp
___ isPositive(int n) {
    return n > 0;
}
```

Changed fields — per-option feedback.

**Hint** — The comparison produces true or false.

- <code>void</code> — void gives no result.
- <code>char</code> — char represents a character.
- <code>std::string</code> — A text string is unnecessary for two truth values.
- **✓** <code>bool</code> — bool is the appropriate return type for a true/false result.

## Unit 7 · Arrays and Strings

### Lesson 19 · Store a List in an Array

Create a fixed-size array and access or update its elements.

**Current example**

```cpp
int scores[3] = {4, 7, 9};
scores[1] = 8;
std::cout << scores[0] << " " << scores[1] << " " << scores[2];
// Screen: 4 8 9
```

**Walkthrough**

1. **Line 1** — Three values occupy positions zero, one and two.  
   <code>scores = [4, 7, 9]</code>
2. **Line 2** — Position one is the second box. Replace only its contents.  
   <code>scores = [4, 8, 9]</code>
3. **Line 3** — Read all three positions in order, with a space between values.  
   <code>Output → 4 8 9</code>

#### u6-l1-q1 · Predict the output

What is printed?


```cpp
int scores[3] = {4, 7, 9};
std::cout << scores[1];
```

Changed fields — per-option feedback.

**Hint** — Index zero is the first element.

- <code>4</code> — This is the value at index zero.
- **✓** <code>7</code> — scores[1] refers to the second element, which is 7.
- <code>9</code> — This is the third value.
- <code>1</code> — An index selects a value from the array.

#### u6-l1-q2 · Fill the blank

Choose the index of the last element.


```cpp
int values[4] = {2, 4, 6, 8};
std::cout << values[___];
```

Changed fields — per-option feedback.

**Hint** — The last index is the size minus one.

- <code>4</code> — Four is the size and falls past the end.
- <code>1</code> — Index one reaches only the second element.
- **✓** <code>3</code> — An array of four elements has indexes 0, 1, 2, and 3.
- <code>0</code> — Zero is the first index.

#### u6-l1-q3 · Choose one answer

Which index is outside an array declared as int data[3]?

Changed fields — per-option feedback.

**Hint** — Valid indexes begin at zero and stop before the size.

- <code>0</code> — Zero is a valid first index.
- <code>1</code> — One selects the second element.
- <code>2</code> — Two selects the third and final element.
- **✓** <code>3</code> — data[3] is outside the three-element array. The valid indexes are 0, 1, and 2; out-of-bounds access must be avoided.

#### u6-l1-q4 · Predict the output

What is printed?


```cpp
int values[3] = {2, 4, 6};
values[0] = 9;
std::cout << values[0] << " " << values[2];
```

Changed fields — per-option feedback.

**Hint** — Only the element at index zero is changed.

- **✓** <code>9 6</code> — The assignment changes the first element from 2 to 9. The third element remains 6.
- <code>2 6</code> — The original first element gets overwritten.
- <code>9 4</code> — Four is the middle element.
- <code>2 9</code> — The update affects only the first element.

#### u6-l1-q5 · Order the code

Arrange the lines to declare the array, replace its second element with 5, and print that updated element.

Original question retained. The local grader now highlights the first misplaced line.

**Hint** — Create the array before accessing it, and update before printing.

**Correct sequence**

```cpp
int values[2] = {1, 2};
values[1] = 5;
std::cout << values[1];
```

The declaration creates two elements. Index 1 is changed to 5 and then printed.

### Lesson 20 · Visit Every Element

Combine arrays and loops to print, sum, and count selected values.

**Current example**

```cpp
int values[3] = {2, 5, 3};
int total = 0;
for (int i = 0; i < 3; i++) {
    total += values[i];
}
std::cout << total;
// Screen: 10
```

**Walkthrough**

1. **Line 1** — Keep track of each position and the value inside it.  
   <code>values = [2, 5, 3]</code>
2. **Line 2** — Start the sum before entering the loop.  
   <code>total = 0</code>
3. **Line 4** — At index zero, add the stored two.  
   <code>total = 2</code>
4. **Line 4** — At index one, add five to the previous sum.  
   <code>total = 7</code>
5. **Line 4** — At index two, add three. The next index fails the loop condition.  
   <code>total = 10</code>
6. **Line 6** — Print the sum after all three visits.  
   <code>Output → 10</code>

#### u6-l2-q1 · Predict the output

What is printed?


```cpp
int values[3] = {2, 5, 3};
int total = 0;
for (int i = 0; i < 3; i++) {
    total += values[i];
}
std::cout << total;
```

Changed fields — per-option feedback.

**Hint** — Add the array values, not the indexes.

- <code>3</code> — This is just the last value.
- <code>8</code> — Include the initial 2 as well.
- **✓** <code>10</code> — The accumulator adds 2, then 5, then 3, reaching 10.
- <code>253</code> — The loop adds the numbers before displaying a single total.

#### u6-l2-q2 · Fill the blank

Choose the condition that visits all three elements without going out of bounds.


```cpp
int values[3] = {2, 5, 3};
for (int i = 0; ___; i++) {
    std::cout << values[i];
}
```

Changed fields — per-option feedback.

**Hint** — The valid indexes are 0, 1, and 2.

- <code>i &lt;= 3</code> — This allows an extra access at index 3.
- <code>i &lt; 2</code> — The last valid position is 2.
- <code>i &gt; 3</code> — The initial index fails this test immediately.
- **✓** <code>i &lt; 3</code> — i &lt; 3 visits those three indexes and stops before the invalid index 3.

#### u6-l2-q3 · Predict the output

What is printed?


```cpp
int values[4] = {1, 5, 2, 7};
int count = 0;
for (int i = 0; i < 4; i++) {
    if (values[i] > 3) { count++; }
}
std::cout << count;
```

Changed fields — per-option feedback.

**Hint** — Count matching elements rather than adding their values.

- **✓** <code>2</code> — Only 5 and 7 are greater than 3, so the counter reaches 2.
- <code>4</code> — Count only elements that pass the condition.
- <code>12</code> — That is the sum of the matching values.
- <code>3</code> — Three itself fails a strict greater-than comparison.

#### u6-l2-q4 · Choose one answer

Which statement adds the current element to total?

Changed fields — per-option feedback.

**Hint** — Use the index to access the stored value.

- <code>total += i;</code> — This adds the index instead of the element.
- **✓** <code>total += values[i];</code> — values[i] is the current element. Adding i would sum positions rather than the data.
- <code>total = i;</code> — This overwrites the total with a position.
- <code>values[i] = total;</code> — This changes the array instead of updating the total.

#### u6-l2-q5 · Predict the output

What is printed after every element is increased by one?


```cpp
int values[3] = {1, 2, 3};
for (int i = 0; i < 3; i++) {
    values[i] += 1;
}
std::cout << values[0] << values[1] << values[2];
```

Changed fields — per-option feedback.

**Hint** — Each assignment updates one array element.

- <code>123</code> — The elements change before they print.
- <code>111</code> — Each value increases by one from its own starting point.
- **✓** <code>234</code> — The elements become 2, 3, and 4. cout adds no spaces between them, so the output is 234.
- <code>246</code> — Each value increases by one rather than doubling.

### Lesson 21 · Work with Text

Use std::string, concatenate text, and access characters.

**Current example**

```cpp
#include <iostream>
#include <string>

int main() {
    std::string name = "Ada";
    std::string greeting = "Hi " + name;
    std::cout << greeting << " " << name.length();
    return 0;
}
// Screen: Hi Ada 3
```

**Walkthrough**

1. **Line 5** — Start with the name as a string.  
   <code>name = &quot;Ada&quot;</code>
2. **Line 6** — The plus sign joins the greeting and the name. The space is part of the first string.  
   <code>greeting = &quot;Hi Ada&quot;</code>
3. **Line 7** — Print the greeting, a space and the length of the original name.  
   <code>Output → Hi Ada 3</code>

#### u6-l3-q1 · Predict the output

What is printed?


```cpp
std::string word = "Code";
std::cout << word[0];
```

Changed fields — per-option feedback.

**Hint** — The first character has index zero.

- <code>Code</code> — The subscript selects just one character.
- <code>o</code> — The second letter is at index 1.
- <code>0</code> — The index selects a character from the string.
- **✓** <code>C</code> — word[0] accesses the first character, uppercase C.

#### u6-l3-q2 · Fill the blank

Choose the member function that reports the number of characters.


```cpp
std::string word = "Hello";
std::cout << word.___;
```

Changed fields — per-option feedback.

**Hint** — Calling a member function needs parentheses.

- **✓** <code>length()</code> — word.length() returns 5 for the ASCII text Hello. std::string also has size(), but that is not one of these options.
- <code>count</code> — A string has no count field.
- <code>length</code> — Call the member function with parentheses.
- <code>size[0]</code> — size is a function and cannot be indexed like this.

#### u6-l3-q3 · Predict the output

What is printed?


```cpp
std::string text = "Hi";
text += "!";
std::cout << text;
```

Changed fields — per-option feedback.

**Hint** — Appending adds text at the end without extra spaces.

- <code>Hi</code> — The append operation changes the string.
- **✓** <code>Hi!</code> — The += operation appends the exclamation mark, producing Hi!.
- <code>!Hi</code> — The new character goes at the end.
- <code>Hi !</code> — Appending adds only the specified character.

#### u6-l3-q4 · Predict the output

What is printed using default bool formatting?


```cpp
std::string a = "cat";
std::string b = "Cat";
std::cout << (a == b);
```

Changed fields — per-option feedback.

**Hint** — String comparison is case-sensitive.

- <code>1</code> — Uppercase and lowercase letters compare differently.
- <code>catCat</code> — An equality test produces a Boolean.
- **✓** <code>0</code> — The first characters differ in case, so the strings are not equal. false prints as 0.
- <code>true</code> — The comparison fails at the first character.

#### u6-l3-q5 · Predict the output

What is printed?


```cpp
std::string text = "A B";
std::cout << text.length() << " " << text[2];
```

Changed fields — per-option feedback.

**Hint** — The space is a character at index one.

- <code>2 B</code> — Count the space between the letters.
- <code>3 A</code> — Index 2 is the third character.
- <code>2 A</code> — Count the space and begin indexing at zero.
- **✓** <code>3 B</code> — The three characters are A, a space, and B. The length is 3 and index 2 holds B.

## Unit 8 · Modern collections

### Lesson 22 · Grow a vector

Add scores to a vector and read its size and first element.

Earlier description — Learn and practice grow a vector.

**Earlier example**

```cpp
std::vector<int> scores{2, 4};
scores.push_back(6);
```

**Current example**

```cpp
std::vector<int> scores{2, 4};
scores.push_back(6);
std::cout << scores.size();
```

**Walkthrough**

1. **Line 1** — Create a vector holding two scores. Each position holds one integer.  
   <code>scores = [2, 4]</code>
2. **Line 2** — Append six after the last element. The vector can grow as needed.  
   <code>scores = [2, 4, 6]</code>
3. **Line 3** — Count the elements without adding their values.  
   <code>Output → 3</code>

#### u7-l1-q1 · Choose one answer

Which header provides std::vector?

Changed fields — hint, per-option feedback.

Earlier hint — A vector stores values of one type and can grow. Include &lt;vector&gt;, write std::vector&lt;int&gt;, and use push_back to append. size() reports the number of elements. Indices still start at zero.

**Hint** — The container and its header share a name.

- **✓** <code>&lt;vector&gt;</code> — The vector container is declared in &lt;vector&gt;.
- <code>&lt;string&gt;</code> — This declares the standard string type.
- <code>&lt;iostream&gt;</code> — This supplies standard input and output.
- <code>&lt;cmath&gt;</code> — This supplies mathematical functions.

#### u7-l1-q2 · Predict the output

After this code, how many elements are stored?


```cpp
std::vector<int> v{2,4}; v.push_back(6);
```

Changed fields — hint, per-option feedback.

Earlier hint — A vector stores values of one type and can grow. Include &lt;vector&gt;, write std::vector&lt;int&gt;, and use push_back to append. size() reports the number of elements. Indices still start at zero.

**Hint** — Draw one box for each starting element, then add a box for each append.

- <code>2</code> — Include the item just appended.
- **✓** <code>3</code> — push_back appends one element to the two existing values.
- <code>6</code> — Size counts elements regardless of their values.
- <code>4</code> — Only one new element is added.

#### u7-l1-q3 · Predict the output

What is v[0]?


```cpp
std::vector<int> v{7,8,9};
```

Changed fields — hint, per-option feedback.

Earlier hint — A vector stores values of one type and can grow. Include &lt;vector&gt;, write std::vector&lt;int&gt;, and use push_back to append. size() reports the number of elements. Indices still start at zero.

**Hint** — Find the first stored item.

- <code>8</code> — This is the second element.
- <code>9</code> — This is the third element.
- <code>0</code> — Index zero selects a stored value.
- **✓** <code>7</code> — Index zero accesses the first value, 7.

#### u7-l1-q4 · Choose one answer

Which call removes the last element of a nonempty vector?

Changed fields — hint, per-option feedback.

Earlier hint — A vector stores values of one type and can grow. Include &lt;vector&gt;, write std::vector&lt;int&gt;, and use push_back to append. size() reports the number of elements. Indices still start at zero.

**Hint** — Look for an operation that takes one item off the back.

- <code>v.clear_all()</code> — There is no clear_all member.
- <code>v.delete()</code> — Vectors have no delete member.
- **✓** <code>v.pop_back()</code> — pop_back removes the final element. Do not call it on an empty vector.
- <code>v.pop_front()</code> — A vector has no pop_front member.

#### u7-l1-q5 · Choose one answer

Which declaration creates an initially empty vector of integers?

Changed fields — hint, per-option feedback.

Earlier hint — A vector stores values of one type and can grow. Include &lt;vector&gt;, write std::vector&lt;int&gt;, and use push_back to append. size() reports the number of elements. Indices still start at zero.

**Hint** — The type of each element belongs in angle brackets.

- **✓** <code>std::vector&lt;int&gt; v;</code> — The element type goes between angle brackets.
- <code>std::vector v&lt;int&gt;;</code> — Angle brackets belong immediately after vector.
- <code>int&lt;vector&gt; v;</code> — The container type must come first.
- <code>std::vector&lt;string&gt; v;</code> — This specifies text as the element type.

### Lesson 23 · Traverse safely

Visit every element and recognize invalid positions.

Earlier description — Learn and practice traverse safely.

**Earlier example**

```cpp
for (int score : scores) { total += score; }
```

**Current example**

```cpp
std::vector<int> scores{2, 4, 6};
int total = 0;
for (int score : scores) {
  total += score;
}
std::cout << total;
```

**Walkthrough**

1. **Line 1** — Three scores are ready to visit.  
   <code>scores = [2, 4, 6]</code>
2. **Line 2** — Set the total before the loop so it survives between iterations.  
   <code>total = 0</code>
3. **Line 4** — On the first visit score holds a copy of two.  
   <code>total = 2</code>
4. **Line 4** — On the second visit add four.  
   <code>total = 6</code>
5. **Line 4** — On the last visit add six.  
   <code>total = 12</code>
6. **Line 6** — All elements have been visited. Print the result.  
   <code>Output → 12</code>

#### u7-l2-q1 · Predict the output

What is the sum?


```cpp
std::vector<int> v{2,3,5}; int sum=0; for(int n:v) sum+=n;
```

Changed fields — hint, per-option feedback.

Earlier hint — A range based for loop visits every element without manual indexing. Copying an int element is fine when reading. Use at() for checked access: an invalid index throws std::out_of_range; operator[] does not check bounds.

**Hint** — Keep a running total after each visit.

- <code>5</code> — This is just the last value.
- **✓** <code>10</code> — The loop adds 2, 3 and 5 once each.
- <code>8</code> — Include the first element too.
- <code>0</code> — The starting sum increases with each visit.

#### u7-l2-q2 · Choose one answer

Which loop visits each value?

Changed fields — hint, per-option feedback.

Earlier hint — A range based for loop visits every element without manual indexing. Copying an int element is fine when reading. Use at() for checked access: an invalid index throws std::out_of_range; operator[] does not check bounds.

**Hint** — Look for a declaration followed by a colon and the range.

- **✓** <code>for(int n : v) { /* use n */ }</code> — A range based for separates the declared element and range with a colon.
- <code>for(v : int n) {}</code> — The element declaration comes before the colon.
- <code>for(int n = v) {}</code> — An equals sign cannot separate a range from its element.
- <code>while(int n : v) {}</code> — Range syntax requires a for loop.

#### u7-l2-q3 · Choose one answer

A vector has size 3. Which index is outside its valid range?

Changed fields — hint, per-option feedback.

Earlier hint — A range based for loop visits every element without manual indexing. Copying an int element is fine when reading. Use at() for checked access: an invalid index throws std::out_of_range; operator[] does not check bounds.

**Hint** — Count three positions from zero.

- <code>0</code> — Zero selects the first element.
- <code>1</code> — One selects the second element.
- <code>2</code> — Two selects the last valid element.
- **✓** <code>3</code> — Valid indices are 0 through size minus one.

#### u7-l2-q4 · Choose one answer

What does v.at(5) do when v has two elements?

Changed fields — hint, per-option feedback.

Earlier hint — A range based for loop visits every element without manual indexing. Copying an int element is fine when reading. Use at() for checked access: an invalid index throws std::out_of_range; operator[] does not check bounds.

**Hint** — This access function checks its argument before reading.

- <code>Returns zero</code> — Invalid access has no default element value.
- <code>Grows the vector</code> — Access cannot add an element.
- **✓** <code>Throws std::out_of_range</code> — at checks bounds and throws when the index is invalid.
- <code>Always returns the last value</code> — The last element is only returned for its own index.

#### u7-l2-q5 · Choose one answer

Which condition checks whether a vector has no elements?

Changed fields — hint, per-option feedback.

Earlier hint — A range based for loop visits every element without manual indexing. Copying an int element is fine when reading. Use at() for checked access: an invalid index throws std::out_of_range; operator[] does not check bounds.

**Hint** — Avoid reading a first item when there might be none.

- **✓** <code>v.empty()</code> — empty reports whether the container has zero elements.
- <code>v.size() &lt; 0</code> — A size cannot be negative.
- <code>v[0] == 0</code> — Accessing the first element is unsafe when the vector is empty.
- <code>v == nullptr</code> — A vector is an object with its own size.

### Lesson 24 · Choose the container

Choose a fixed array or a growing vector for a collection.

Earlier description — Learn and practice choose the container.

**Earlier example**

```cpp
std::array<int, 3> days{1, 2, 3};
```

**Current example**

```cpp
std::array<int, 3> days{1, 2, 3};
days[1] = 7;
std::cout << days.back();
```

**Walkthrough**

1. **Line 1** — The number after int fixes the number of slots at three.  
   <code>days = [1, 2, 3]</code>
2. **Line 2** — Update the second element. The array still has three slots.  
   <code>days = [1, 7, 3]</code>
3. **Line 3** — Read the final element with back().  
   <code>Output → 3</code>

#### u7-l3-q1 · Choose one answer

Which container suits a list that grows as scores arrive?

Changed fields — hint, per-option feedback.

Earlier hint — std::array has a fixed size specified in its type. std::vector supports changing its number of elements. Both support size(), at(), front() and back(). Choose based on whether the number of values must change.

**Hint** — Can the size be fixed before the program starts?

- <code>std::array&lt;int,3&gt;</code> — The three slots have a fixed size.
- **✓** <code>std::vector&lt;int&gt;</code> — A vector can append elements as the list grows.
- <code>int</code> — A single integer cannot store a growing list.
- <code>bool</code> — A bool stores one truth value.

#### u7-l3-q2 · Predict the output

How many elements does this array contain?


```cpp
std::array<int,4> a{};
```

Changed fields — hint, per-option feedback.

Earlier hint — std::array has a fixed size specified in its type. std::vector supports changing its number of elements. Both support size(), at(), front() and back(). Choose based on whether the number of values must change.

**Hint** — Read the second argument inside the angle brackets.

- <code>0</code> — Zero is the initial element value.
- <code>1</code> — There are several slots in the array.
- <code>3</code> — Three is the final index.
- **✓** <code>4</code> — The size in the type is four; brace initialization zero initializes its integers.

#### u7-l3-q3 · Choose one answer

Which declaration holds exactly three integers?

Changed fields — hint, per-option feedback.

Earlier hint — std::array has a fixed size specified in its type. std::vector supports changing its number of elements. Both support size(), at(), front() and back(). Choose based on whether the number of values must change.

**Hint** — Find the declaration with an element type followed by a count.

- **✓** <code>std::array&lt;int,3&gt; a{1,2,3};</code> — std::array takes the element type and fixed size.
- <code>std::array&lt;3,int&gt; a;</code> — The element type comes first.
- <code>std::array&lt;int&gt; a;</code> — Supply a fixed element count too.
- <code>std::vector&lt;3&gt; a;</code> — A vector expects a type in the first template position.

#### u7-l3-q4 · Predict the output

What does back() return here?


```cpp
std::vector<int> v{4,8,12};
```

Changed fields — hint, per-option feedback.

Earlier hint — std::array has a fixed size specified in its type. std::vector supports changing its number of elements. Both support size(), at(), front() and back(). Choose based on whether the number of values must change.

**Hint** — Trace to the end of the collection.

- <code>4</code> — Four is the first item.
- <code>8</code> — Eight is the middle item.
- **✓** <code>12</code> — back accesses the last element of a nonempty container.
- <code>3</code> — Three counts the items.

#### u7-l3-q5 · Choose one answer

Which call reports the element count for both std::array and std::vector?

Changed fields — hint, per-option feedback.

Earlier hint — std::array has a fixed size specified in its type. std::vector supports changing its number of elements. Both support size(), at(), front() and back(). Choose based on whether the number of values must change.

**Hint** — Look for a count of stored values, excluding spare space.

- <code>length_of()</code> — Standard vectors have no length_of member.
- <code>count_all()</code> — There is no count_all member.
- <code>capacity()</code> — Capacity can include unused space.
- **✓** <code>size()</code> — size reports elements; vector capacity is allocated storage, which may be larger.

## Unit 9 · References and pointers

### Lesson 25 · An alias for a value

Trace how two names can refer to the same integer.

Earlier description — Learn and practice an alias for a value.

**Earlier example**

```cpp
int points=4;
int& alias=points;
alias+=2;
```

**Current example**

```cpp
int points = 4;
int& alias = points;
alias += 2;
std::cout << points;
```

**Walkthrough**

1. **Line 1** — Create one integer with value four.  
   <code>points = 4</code>
2. **Line 2** — The reference gives the same integer another name. There is only one box.  
   <code>alias → points</code>
3. **Line 3** — Change the shared value through its new name.  
   <code>points = 6, alias = 6</code>
4. **Line 4** — The original name reads the updated value.  
   <code>Output → 6</code>

#### u8-l1-q1 · Predict the output

What is points after the update?


```cpp
int points=4; int& alias=points; alias+=2;
```

Changed fields — hint, per-option feedback.

Earlier hint — A reference is another name for an existing object. Initialize it when declaring it. Assigning to a reference changes the object it already refers to; it does not rebind the reference.

**Hint** — Draw both names beside the same box.

- <code>2</code> — Two is only the increment.
- <code>4</code> — The reference changes the original variable.
- **✓** <code>6</code> — alias refers to points, so adding two changes points to six.
- <code>0</code> — The reference starts with the existing value.

#### u8-l1-q2 · Choose one answer

Which declaration creates a reference to n?

Changed fields — hint, per-option feedback.

Earlier hint — A reference is another name for an existing object. Initialize it when declaring it. Assigning to a reference changes the object it already refers to; it does not rebind the reference.

**Hint** — The reference marker belongs with the declared type.

- **✓** <code>int&amp; r=n;</code> — The ampersand in the type declares an int reference.
- <code>int r=&amp;n;</code> — The address of n cannot initialize an int.
- <code>int* r=n;</code> — An integer value cannot initialize this pointer.
- <code>int r=n;</code> — This declares an independent copy.

#### u8-l1-q3 · Predict the output

Can this local reference declaration stand alone?


```cpp
int& r;
```

Changed fields — hint, per-option feedback.

Earlier hint — A reference is another name for an existing object. Initialize it when declaring it. Assigning to a reference changes the object it already refers to; it does not rebind the reference.

**Hint** — Which object would this name refer to?

- <code>Yes, r becomes zero</code> — A reference needs an object to refer to.
- **✓** <code>No, a reference needs an initializer</code> — A reference must be bound to an existing object.
- <code>Yes, r refers to itself</code> — A declaration without an initializer cannot bind itself.
- <code>Only inside main</code> — The binding rule also applies inside main.

#### u8-l1-q4 · Predict the output

What is a after assigning through r?


```cpp
int a=3,b=9; int& r=a; r=b;
```

Changed fields — hint, per-option feedback.

Earlier hint — A reference is another name for an existing object. Initialize it when declaring it. Assigning to a reference changes the object it already refers to; it does not rebind the reference.

**Hint** — A reference keeps its original binding when assigned a value.

- <code>3</code> — Assignment through the reference updates a.
- <code>0</code> — The reference stays bound to the original object.
- <code>12</code> — Assignment copies the value without adding.
- **✓** <code>9</code> — r remains an alias for a. Assignment copies b into a.

#### u8-l1-q5 · Choose one answer

Which declaration copies rather than aliases n?

Changed fields — hint, per-option feedback.

Earlier hint — A reference is another name for an existing object. Initialize it when declaring it. Assigning to a reference changes the object it already refers to; it does not rebind the reference.

**Hint** — A plain variable has its own storage.

- <code>int&amp; x=n;</code> — This shares the original object.
- <code>const int&amp; x=n;</code> — Read-only access through a reference still shares the object.
- **✓** <code>int x=n;</code> — An ordinary int variable receives an independent copy.
- <code>int* x=&amp;n;</code> — This stores an address.

### Lesson 26 · Update through a function

Choose between a copy, a mutable reference and a read-only reference.

Earlier description — Learn and practice update through a function.

**Earlier example**

```cpp
void addOne(int& n) { ++n; }
```

**Current example**

```cpp
void addOne(int& n) {
  ++n;
}
int main() {
  int score = 4;
  addOne(score);
  std::cout << score;
}
```

**Walkthrough**

1. **Line 5** — Begin in main and create the caller’s integer.  
   <code>score = 4</code>
2. **Line 6** — Pass score to the reference parameter. The name n refers to score during this call.  
   <code>n → score</code>
3. **Line 2** — Increment the shared integer and return to main.  
   <code>score = 5</code>
4. **Line 7** — The update survives because the function worked on the original integer.  
   <code>Output → 5</code>

#### u8-l2-q1 · Predict the output

What is x after the call?


```cpp
void grow(int& n){n+=3;}
int x=2; grow(x);
```

Changed fields — hint, per-option feedback.

Earlier hint — A value parameter receives a copy. A reference parameter refers to the caller’s object and can update it. A const reference permits reading without copying while preventing modification through that reference.

**Hint** — Does the parameter refer to the caller’s box?

- <code>2</code> — The reference changes the caller’s variable.
- <code>3</code> — Three is the amount added.
- **✓** <code>5</code> — grow receives a reference to x and adds three to it.
- <code>0</code> — The initial value is two.

#### u8-l2-q2 · Predict the output

What is x when the parameter is by value?


```cpp
void grow(int n){n+=3;}
int x=2; grow(x);
```

Changed fields — hint, per-option feedback.

Earlier hint — A value parameter receives a copy. A reference parameter refers to the caller’s object and can update it. A const reference permits reading without copying while preventing modification through that reference.

**Hint** — Keep separate boxes for the parameter and the original.

- **✓** <code>2</code> — Only the local copy n changes.
- <code>5</code> — Five belongs to the local copy.
- <code>3</code> — Three is the amount added to the copy.
- <code>Undefined</code> — The caller’s initialized variable stays valid.

#### u8-l2-q3 · Choose one answer

Which parameter can read a string without copying it or modifying it through the parameter?

Changed fields — hint, per-option feedback.

Earlier hint — A value parameter receives a copy. A reference parameter refers to the caller’s object and can update it. A const reference permits reading without copying while preventing modification through that reference.

**Hint** — Look for a reference with a read-only qualifier.

- <code>std::string name</code> — Passing by value copies the string.
- <code>std::string&amp; name</code> — A mutable reference allows changes.
- **✓** <code>const std::string&amp; name</code> — A const reference avoids copying and restricts mutation through that reference.
- <code>void name</code> — A parameter named name cannot have type void.

#### u8-l2-q4 · Choose one answer

Which signature lets swapValues modify both caller integers?

Changed fields — hint, per-option feedback.

Earlier hint — A value parameter receives a copy. A reference parameter refers to the caller’s object and can update it. A const reference permits reading without copying while preventing modification through that reference.

**Hint** — Both original values must be writable through the parameters.

- <code>void swapValues(int a,int b)</code> — Copies cannot exchange the originals.
- **✓** <code>void swapValues(int&amp; a,int&amp; b)</code> — Both arguments must be mutable references to change their originals.
- <code>int swapValues()</code> — This accepts neither input.
- <code>void swapValues(const int&amp; a,const int&amp; b)</code> — Read-only references forbid the required assignments.

#### u8-l2-q5 · Choose one answer

What does void mean in a function declaration?

Changed fields — hint, per-option feedback.

Earlier hint — A value parameter receives a copy. A reference parameter refers to the caller’s object and can update it. A const reference permits reading without copying while preventing modification through that reference.

**Hint** — Look before the function name to identify the return type.

- <code>The arguments are copied</code> — Look at the parameter types to determine copying.
- <code>The function never runs</code> — A function can run without returning a value.
- <code>The function is private</code> — An access label controls visibility.
- **✓** <code>The function returns no value</code> — void describes the absence of a return value, not how parameters are passed.

### Lesson 27 · Addresses and ownership

Follow a pointer to a live object and identify who owns it.

Earlier description — Learn and practice addresses and ownership.

**Earlier example**

```cpp
int n=5;
int* p=&n;
*p=8;
```

**Current example**

```cpp
int n = 5;
int* p = &n;
*p = 8;
std::cout << n;
```

**Walkthrough**

1. **Line 1** — Create a live integer with value five.  
   <code>n = 5</code>
2. **Line 2** — The address operator gives p the location of n.  
   <code>p → n</code>
3. **Line 3** — Follow p to its target and overwrite the integer stored there.  
   <code>n = 8</code>
4. **Line 4** — Printing n shows the change made through p.  
   <code>Output → 8</code>

#### u8-l3-q1 · Predict the output

What is n after this code?


```cpp
int n=5; int* p=&n; *p=8;
```

Changed fields — hint, per-option feedback.

Earlier hint — A pointer stores an address. &amp;x obtains an address and *p accesses the pointed object. Never dereference nullptr or a dangling pointer. Prefer standard containers and ownership tools rather than manual allocation in beginner code.

**Hint** — Follow the pointer back to the object it names.

- <code>5</code> — The write through the pointer changes the original.
- **✓** <code>8</code> — Dereferencing p accesses n, so the assignment changes n.
- <code>0</code> — The pointer already refers to a live integer.
- <code>13</code> — Assignment replaces the previous value.

#### u8-l3-q2 · Choose one answer

Which expression obtains the address of n?

Changed fields — hint, per-option feedback.

Earlier hint — A pointer stores an address. &amp;x obtains an address and *p accesses the pointed object. Never dereference nullptr or a dangling pointer. Prefer standard containers and ownership tools rather than manual allocation in beginner code.

**Hint** — Look for the address operator before the variable name.

- <code>*n</code> — Dereferencing requires a pointer.
- <code>n.address</code> — An integer has no address field.
- **✓** <code>&amp;n</code> — The address of operator is &amp;.
- <code>nullptr</code> — This represents the absence of a target.

#### u8-l3-q3 · Choose one answer

What should you do before dereferencing a pointer that may be null?

Changed fields — hint, per-option feedback.

Earlier hint — A pointer stores an address. &amp;x obtains an address and *p accesses the pointed object. Never dereference nullptr or a dangling pointer. Prefer standard containers and ownership tools rather than manual allocation in beginner code.

**Hint** — Rule out an absent target before reading a live object.

- **✓** <code>Check p != nullptr</code> — A non null check is necessary; the pointer must also refer to a live valid object.
- <code>Always delete it</code> — Deleting a borrowed pointer can be invalid.
- <code>Set it to zero</code> — This would leave the pointer null.
- <code>Add one to it</code> — Pointer arithmetic cannot establish validity.

#### u8-l3-q4 · Predict the output

What is the type of p?


```cpp
int n=1; int* p=&n;
```

Changed fields — hint, per-option feedback.

Earlier hint — A pointer stores an address. &amp;x obtains an address and *p accesses the pointed object. Never dereference nullptr or a dangling pointer. Prefer standard containers and ownership tools rather than manual allocation in beginner code.

**Hint** — The star in the declaration is part of the type.

- <code>int</code> — int holds a number directly.
- <code>int&amp;</code> — An ampersand in a declaration marks a reference.
- <code>bool</code> — A Boolean stores truth values.
- **✓** <code>int*</code> — p is a pointer to an integer.

#### u8-l3-q5 · Choose one answer

Which tool expresses exclusive ownership and automatic cleanup of a dynamically allocated object?

Changed fields — hint, per-option feedback.

Earlier hint — A pointer stores an address. &amp;x obtains an address and *p accesses the pointed object. Never dereference nullptr or a dangling pointer. Prefer standard containers and ownership tools rather than manual allocation in beginner code.

**Hint** — Find the library type whose ownership cannot be copied.

- **✓** <code>std::unique_ptr</code> — unique_ptr owns one resource and releases it automatically; include &lt;memory&gt;.
- <code>An uninitialized pointer</code> — An uninitialized pointer has no reliable target.
- <code>int&amp; without initializer</code> — A reference declaration needs a binding.
- <code>std::cout</code> — An output stream cannot manage this resource.

## Unit 10 · Objects and constructors

### Lesson 28 · Meet a class

Define a type and access a public member on an instance.

Earlier description — Learn and practice meet a class.

**Earlier example**

```cpp
class Counter { public: int value=0; };
Counter c;
```

**Current example**

```cpp
class Counter {
public:
  int value = 0;
};
Counter c;
std::cout << c.value;
```

**Walkthrough**

1. **Line 1** — Describe a new type called Counter.  
   <code>Type → Counter</code>
2. **Line 3** — Each new counter gets its own value field starting at zero. The public label lets callers read it.  
   <code>Default value → 0</code>
3. **Line 5** — Create a counter called c.  
   <code>c.value = 0</code>
4. **Line 6** — Use the dot to select the public field of that object.  
   <code>Output → 0</code>

#### u9-l1-q1 · Choose one answer

What does a class define?

Changed fields — hint, per-option feedback.

Earlier hint — A class defines a user created type with data members and member functions. Create an object to use nonstatic members. Use a dot to access its public interface. A class definition ends with a semicolon.

**Hint** — Think about what you can create after a class declaration.

- **✓** <code>A user defined type</code> — Classes group related state and behavior into a type.
- <code>Only a loop</code> — A class can contain many methods and fields.
- <code>Only a header file</code> — A header can contain several class definitions.
- <code>A variable address</code> — An address identifies a location.

#### u9-l1-q2 · Choose one answer

Which expression accesses the public value member of object c?

Changed fields — hint, per-option feedback.

Earlier hint — A class defines a user created type with data members and member functions. Create an object to use nonstatic members. Use a dot to access its public interface. A class definition ends with a semicolon.

**Hint** — The object comes before the member selector.

- <code>c::value</code> — Scope resolution expects a type or namespace here.
- <code>Counter-&gt;value</code> — The arrow requires a pointer expression.
- **✓** <code>c.value</code> — The dot operator selects members on an object.
- <code>value.c</code> — Put the object before the member.

#### u9-l1-q3 · Choose one answer

What punctuation ends a class definition?

Changed fields — hint, per-option feedback.

Earlier hint — A class defines a user created type with data members and member functions. Create an object to use nonstatic members. Use a dot to access its public interface. A class definition ends with a semicolon.

**Hint** — Check what follows the final closing brace.

- <code>A comma</code> — A comma separates items.
- <code>A colon</code> — A colon can introduce base classes.
- <code>Nothing</code> — A closing brace alone leaves this declaration unfinished.
- **✓** <code>A semicolon</code> — A class definition ends with };.

#### u9-l1-q4 · Predict the output

What is c.value?


```cpp
class Counter { public: int value=2; }; Counter c;
```

Changed fields — hint, per-option feedback.

Earlier hint — A class defines a user created type with data members and member functions. Create an object to use nonstatic members. Use a dot to access its public interface. A class definition ends with a semicolon.

**Hint** — Find the initializer on the member declaration.

- <code>0</code> — An explicit initializer supplies a different value.
- **✓** <code>2</code> — The default member initializer supplies two.
- <code>1</code> — The initializer is used as written.
- <code>Undefined</code> — The member has an initializer.

#### u9-l1-q5 · Choose one answer

Which declaration creates an object of type Counter?

Changed fields — hint, per-option feedback.

Earlier hint — A class defines a user created type with data members and member functions. Create an object to use nonstatic members. Use a dot to access its public interface. A class definition ends with a semicolon.

**Hint** — Use the same order as a declaration of an integer.

- **✓** <code>Counter c;</code> — The type name followed by a variable name declares an object.
- <code>class c=Counter;</code> — Start with the existing type name.
- <code>new class Counter;</code> — This does not declare an object named c.
- <code>Counter() class c;</code> — Place the variable name directly after the type.

### Lesson 29 · Protect the state

Keep data private and expose operations that preserve valid values.

Earlier description — Learn and practice protect the state.

**Earlier example**

```cpp
class Counter { int value=0; public: void add(){++value;} int get() const{return value;} };
```

**Current example**

```cpp
class Counter {
  int value = 0;
public:
  void add() { ++value; }
  int get() const { return value; }
};
Counter c;
c.add();
std::cout << c.get();
```

**Walkthrough**

1. **Line 7** — Create the object. Its private value starts at zero.  
   <code>value = 0</code>
2. **Line 8** — Call the public add method on c.  
   <code>Call → c.add()</code>
3. **Line 4** — The method is inside the class, so it can increase the private field.  
   <code>value = 1</code>
4. **Line 5** — The read-only get method returns the current value without changing it.  
   <code>Returned value → 1</code>
5. **Line 9** — The caller can display the result without direct access to the field.  
   <code>Output → 1</code>

#### u9-l2-q1 · Choose one answer

What is the default access of members declared with class?

Changed fields — hint, per-option feedback.

Earlier hint — Class members are private by default. Public member functions expose a controlled interface. A private member cannot be directly accessed by ordinary code outside the class; member functions can read and update it.

**Hint** — Compare the default access of class with struct.

- <code>public</code> — Structs default to public access.
- <code>protected</code> — Protected access needs an explicit label.
- **✓** <code>private</code> — class members are private unless an access label changes that.
- <code>global</code> — Global describes scope outside the class.

#### u9-l2-q2 · Choose one answer

Which access label exposes a method to callers?

Changed fields — hint, per-option feedback.

Earlier hint — Class members are private by default. Public member functions expose a controlled interface. A private member cannot be directly accessed by ordinary code outside the class; member functions can read and update it.

**Hint** — Choose the section a caller outside the object can use.

- **✓** <code>public:</code> — public members form the externally accessible interface.
- <code>private:</code> — Private limits access from outside the class.
- <code>hidden:</code> — Hidden is not a C++ access label.
- <code>external:</code> — External is not a C++ access label.

#### u9-l2-q3 · Choose one answer

What happens when main directly reads a private data member?

Changed fields — hint, per-option feedback.

Earlier hint — Class members are private by default. Public member functions expose a controlled interface. A private member cannot be directly accessed by ordinary code outside the class; member functions can read and update it.

**Hint** — The compiler checks access before running the program.

- <code>It returns zero</code> — Access is rejected before the program runs.
- **✓** <code>It fails to compile</code> — Access control is checked at compile time.
- <code>It copies the object</code> — Reading a member cannot bypass access control by copying.
- <code>It becomes public</code> — An access attempt cannot change visibility.

#### u9-l2-q4 · Choose one answer

Why use a public setter instead of public mutable data?

Changed fields — hint, per-option feedback.

Earlier hint — Class members are private by default. Public member functions expose a controlled interface. A private member cannot be directly accessed by ordinary code outside the class; member functions can read and update it.

**Hint** — Think about rejecting negative quantities.

- <code>It guarantees no errors</code> — A method must still implement the right checks.
- <code>It removes constructors</code> — Constructors still initialize objects.
- <code>It disables copying</code> — Changing access alone leaves copying available.
- **✓** <code>It can check values before changing state</code> — A setter can enforce rules such as nonnegative quantities.

#### u9-l2-q5 · Choose one answer

Which member declaration promises not to modify ordinary object state through this method?

Changed fields — hint, per-option feedback.

Earlier hint — Class members are private by default. Public member functions expose a controlled interface. A private member cannot be directly accessed by ordinary code outside the class; member functions can read and update it.

**Hint** — Look for a qualifier after the parameter list.

- **✓** <code>int get() const;</code> — A const member function restricts mutation through its this pointer.
- <code>const void set(int);</code> — This declares a setter without a trailing const.
- <code>public int get();</code> — Public is an access label followed by a colon.
- <code>int private get();</code> — Private cannot appear between the return type and method name.

### Lesson 30 · Initialize an object

Initialize members and delegate to another constructor.

Earlier description — Learn and practice initialize an object.

**Earlier example**

```cpp
class Box { int width; public: Box(int w):width(w){} };
```

**Current example**

```cpp
class Box {
  int width;
public:
  Box(int w) : width(w) {}
  int size() const { return width; }
};
Box box(7);
std::cout << box.size();
```

**Walkthrough**

1. **Line 7** — Construct a Box with seven as the argument.  
   <code>w = 7</code>
2. **Line 4** — The initializer puts w into width before the constructor body runs.  
   <code>width = 7</code>
3. **Line 5** — The size method returns that stored width.  
   <code>Returned value → 7</code>
4. **Line 8** — Print the returned value from the new object.  
   <code>Output → 7</code>

#### u9-l3-q1 · Choose one answer

Which declaration is a constructor for Box?

Changed fields — hint, per-option feedback.

Earlier hint — A constructor has the class name and no return type. An initializer list initializes members before the body runs. Overloaded constructors support different arguments. Delegation lets one constructor reuse another constructor of the same class.

**Hint** — Find the class name without a return type.

- <code>void Box(int w);</code> — Even void is a return type.
- <code>int Box(int w);</code> — A constructor cannot declare an integer return type.
- **✓** <code>Box(int w);</code> — A constructor uses the class name and has no return type.
- <code>constructor Box(int w);</code> — There is no constructor keyword in C++.

#### u9-l3-q2 · Choose one answer

Which initializer sets member width from parameter w?

Changed fields — hint, per-option feedback.

Earlier hint — A constructor has the class name and no return type. An initializer list initializes members before the body runs. Overloaded constructors support different arguments. Delegation lets one constructor reuse another constructor of the same class.

**Hint** — A member name comes first and its initial value goes inside parentheses.

- **✓** <code>Box(int w):width(w){}</code> — The member initializer names width and supplies w.
- <code>Box(int w):w(width){}</code> — The member belongs outside the parentheses.
- <code>void Box(int w):width(w){}</code> — Remove the return type from the constructor.
- <code>Box(int w):width()=w{}</code> — Put the argument inside the initializer parentheses.

#### u9-l3-q3 · Predict the output

What value is used to initialize width?


```cpp
class Box{public:int width;Box(int w):width(w){}}; Box b(7);
```

Changed fields — hint, per-option feedback.

Earlier hint — A constructor has the class name and no return type. An initializer list initializes members before the body runs. Overloaded constructors support different arguments. Delegation lets one constructor reuse another constructor of the same class.

**Hint** — Trace the argument into the member initializer.

- <code>0</code> — The initializer uses the argument supplied.
- <code>1</code> — The argument is passed through unchanged.
- <code>Undefined</code> — The member receives a value during construction.
- **✓** <code>7</code> — The constructor receives seven and initializes width with it.

#### u9-l3-q4 · Choose one answer

Which one argument constructor delegates to Box(int,int)?

Changed fields — hint, per-option feedback.

Earlier hint — A constructor has the class name and no return type. An initializer list initializes members before the body runs. Overloaded constructors support different arguments. Delegation lets one constructor reuse another constructor of the same class.

**Hint** — Look after the colon for a call with two arguments.

- <code>Box(int w){Box(w,w);}</code> — This creates a temporary inside the body.
- **✓** <code>Box(int w):Box(w,w){}</code> — Delegation appears in the initializer list. A call in the body makes a separate temporary.
- <code>void Box(int w):Box(w,w){}</code> — A constructor has no return type.
- <code>Box(int w):Box(w){}</code> — This would delegate to itself.

#### u9-l3-q5 · Choose one answer

When do member initializers run?

Changed fields — hint, per-option feedback.

Earlier hint — A constructor has the class name and no return type. An initializer list initializes members before the body runs. Overloaded constructors support different arguments. Delegation lets one constructor reuse another constructor of the same class.

**Hint** — Members must be ready when the body begins.

- **✓** <code>Before the constructor body</code> — Base and member initialization precedes the constructor body.
- <code>After the body</code> — Members are ready when the body starts.
- <code>Only on the second object</code> — Each new object needs initialization.
- <code>Only for public members</code> — Private members are initialized too.

## Unit 11 · Organize and extend your code

### Lesson 31 · Names and headers

Use headers, namespaces and scoped enumerations to identify a name.

Earlier description — Learn and practice names and headers.

**Earlier example**

```cpp
#include <string>
namespace game { int points=3; }
```

**Current example**

```cpp
#include <iostream>
namespace game {
  int points = 3;
}
int main() {
  std::cout << game::points;
}
```

**Walkthrough**

1. **Line 1** — Make the standard output tools available.  
   <code>Header → iostream</code>
2. **Line 3** — Declare points inside the game namespace.  
   <code>game::points = 3</code>
3. **Line 6** — The pair of colons tells the compiler which namespace contains points.  
   <code>Output → 3</code>

#### u10-l1-q1 · Choose one answer

How do you access points inside namespace game?

Changed fields — hint, per-option feedback.

Earlier hint — Namespaces group names and avoid collisions. Include a header to declare a library interface before using it. Use std:: for standard library names. A scoped enum represents a fixed set of named choices.

**Hint** — A namespace uses a pair of punctuation marks.

- <code>game.points</code> — The dot selects a member of an object.
- **✓** <code>game::points</code> — The scope resolution operator :: qualifies a namespace member.
- <code>points-&gt;game</code> — The arrow selects a member through a pointer.
- <code>game:points</code> — A single colon cannot qualify a namespace.

#### u10-l1-q2 · Choose one answer

Which header declares std::string?

Changed fields — hint, per-option feedback.

Earlier hint — Namespaces group names and avoid collisions. Include a header to declare a library interface before using it. Use std:: for standard library names. A scoped enum represents a fixed set of named choices.

**Hint** — The header shares its name with the text type.

- <code>&lt;vector&gt;</code> — This header declares vectors.
- <code>&lt;cmath&gt;</code> — This supplies math functions.
- **✓** <code>&lt;string&gt;</code> — std::string is declared in the string header.
- <code>&lt;memory&gt;</code> — This supplies memory management tools.

#### u10-l1-q3 · Choose one answer

Which declaration introduces a scoped enum?

Changed fields — hint, per-option feedback.

Earlier hint — Namespaces group names and avoid collisions. Include a header to declare a library interface before using it. Use std:: for standard library names. A scoped enum represents a fixed set of named choices.

**Hint** — Look for the enumeration keyword followed by the scoping keyword.

- **✓** <code>enum class Mode { Easy, Hard };</code> — enum class defines a scoped enumeration.
- <code>class enum Mode = Easy;</code> — Put enum before class and list values inside braces.
- <code>enum Mode::Easy;</code> — A scoped enum definition needs its own body.
- <code>Mode enum class;</code> — The name belongs after enum class.

#### u10-l1-q4 · Choose one answer

How do you name the Easy enumerator of enum class Mode?

Changed fields — hint, per-option feedback.

Earlier hint — Namespaces group names and avoid collisions. Include a header to declare a library interface before using it. Use std:: for standard library names. A scoped enum represents a fixed set of named choices.

**Hint** — Start with the name of the enumeration.

- <code>Easy</code> — A scoped value needs its enum name here.
- <code>Mode.Easy</code> — The dot is for an object member.
- <code>enum::Easy</code> — Qualify the value with the declared type name.
- **✓** <code>Mode::Easy</code> — Scoped enumerators are qualified with their enum name.

#### u10-l1-q5 · Choose one answer

Why place related functions in a namespace?

Changed fields — hint, per-option feedback.

Earlier hint — Namespaces group names and avoid collisions. Include a header to declare a library interface before using it. Use std:: for standard library names. A scoped enum represents a fixed set of named choices.

**Hint** — Imagine two libraries using the same function name.

- <code>To force recursion</code> — Recursion requires a function calling itself.
- **✓** <code>To organize names and avoid collisions</code> — A namespace controls naming scope, not class access permissions.
- <code>To replace all headers</code> — Headers still provide declarations.
- <code>To make every variable private</code> — Namespaces do not set class access.

### Lesson 32 · Choose with switch

Follow case labels, breaks and fallthrough in a switch.

Earlier description — Learn and practice choose with switch.

**Earlier example**

```cpp
switch(mode) { case 1: points=5; break; default: points=0; }
```

**Current example**

```cpp
int mode = 1;
int points = 0;
switch (mode) {
  case 1:
    points = 5;
    break;
  default:
    points = 0;
}
std::cout << points;
```

**Walkthrough**

1. **Line 1** — Mode selects the branch to run.  
   <code>mode = 1</code>
2. **Line 3** — Match the value of mode against the case labels.  
   <code>Matching case → 1</code>
3. **Line 5** — The matching branch updates points.  
   <code>points = 5</code>
4. **Line 6** — Leave the switch immediately, skipping the default assignment.  
   <code>points = 5</code>
5. **Line 10** — Print the value kept after the break.  
   <code>Output → 5</code>

#### u10-l2-q1 · Predict the output

What is score?


```cpp
int mode=1,score=0; switch(mode){case 1:score=5;break;default:score=2;}
```

Changed fields — hint, per-option feedback.

Earlier hint — A switch chooses a branch using an integral or enumeration expression. A case label matches a value. break exits the switch. Without it, execution may continue into the next case. default handles unmatched values.

**Hint** — Jump to the matching case and stop at the first break.

- <code>0</code> — The matched case changes the initial value.
- <code>2</code> — Check which case matches the input.
- **✓** <code>5</code> — Case one matches, assigns five, and break exits the switch.
- <code>7</code> — Break prevents a second update.

#### u10-l2-q2 · Choose one answer

Which keyword handles unmatched values?

Changed fields — hint, per-option feedback.

Earlier hint — A switch chooses a branch using an integral or enumeration expression. A case label matches a value. break exits the switch. Without it, execution may continue into the next case. default handles unmatched values.

**Hint** — Find the fallback label.

- **✓** <code>default</code> — default labels the fallback branch.
- <code>else if</code> — An else-if belongs to an if chain.
- <code>otherwise</code> — Otherwise is not a switch label.
- <code>finally</code> — Finally is not a C++ switch label.

#### u10-l2-q3 · Choose one answer

What does break do inside a switch?

Changed fields — hint, per-option feedback.

Earlier hint — A switch chooses a branch using an integral or enumeration expression. A case label matches a value. break exits the switch. Without it, execution may continue into the next case. default handles unmatched values.

**Hint** — Follow execution to the first statement after the switch.

- <code>Ends the program</code> — Execution continues after the switch.
- **✓** <code>Exits the switch</code> — break transfers control to after the switch.
- <code>Repeats the branch</code> — Repeating requires a loop.
- <code>Creates a case</code> — A case label identifies a branch.

#### u10-l2-q4 · Predict the output

What is x after falling through?


```cpp
int x=0; switch(1){case 1:x+=2; case 2:x+=3;break;}
```

Changed fields — hint, per-option feedback.

Earlier hint — A switch chooses a branch using an integral or enumeration expression. A case label matches a value. break exits the switch. Without it, execution may continue into the next case. default handles unmatched values.

**Hint** — Trace both cases until a break appears.

- <code>2</code> — Execution continues into the next case.
- <code>3</code> — Include the first update too.
- <code>0</code> — The first case matches and updates the value.
- **✓** <code>5</code> — After case one, there is no break, so case two also executes.

#### u10-l2-q5 · Choose one answer

Which value can select a switch case in standard C++?

Changed fields — hint, per-option feedback.

Earlier hint — A switch chooses a branch using an integral or enumeration expression. A case label matches a value. break exits the switch. Without it, execution may continue into the next case. default handles unmatched values.

**Hint** — Case labels describe discrete integral or enumeration values.

- **✓** <code>An integer</code> — Switch selection accepts integral and enumeration types, not string or floating point types.
- <code>std::string</code> — A string is a sequence of characters.
- <code>std::vector&lt;int&gt;</code> — A vector is a collection.
- <code>A floating point double</code> — A double is a floating-point type.

### Lesson 33 · A shared interface

Predict which implementation runs through a base reference.

Earlier description — Learn and practice a shared interface.

**Earlier example**

```cpp
struct Animal { virtual int sound(){return 1;} virtual ~Animal()=default; };
struct Cat:Animal { int sound() override{return 2;} };
```

**Current example**

```cpp
struct Animal {
  virtual int sound() { return 1; }
  virtual ~Animal() = default;
};
struct Cat : Animal {
  int sound() override { return 2; }
};
Cat cat;
Animal& pet = cat;
std::cout << pet.sound();
```

**Walkthrough**

1. **Line 8** — Create a Cat. Its sound method overrides the virtual function in Animal.  
   <code>Object type → Cat</code>
2. **Line 9** — Bind the Animal reference to that same Cat. This creates no copy.  
   <code>pet → cat</code>
3. **Line 6** — The virtual call chooses the method on the actual object, so Cat supplies the answer.  
   <code>Returned value → 2</code>
4. **Line 10** — The stream receives the value returned by the Cat method.  
   <code>Output → 2</code>

#### u10-l3-q1 · Predict the output

What does this call return?


```cpp
struct A{virtual int f(){return 1;}}; struct B:A{int f()override{return 2;}}; B b; A& a=b; a.f();
```

Changed fields — hint, per-option feedback.

Earlier hint — Public inheritance can express a derived type with a base interface. A virtual function dispatches to the derived override through a base pointer or reference. Use override to catch signature mistakes. A polymorphic base needs a virtual destructor when deleting derived objects through a base pointer.

**Hint** — Identify the object behind the reference before following the virtual call.

- <code>1</code> — A virtual call uses the actual derived object.
- **✓** <code>2</code> — The virtual call dispatches to B::f because a refers to a B object.
- <code>0</code> — The derived implementation returns its own value.
- <code>Undefined</code> — The reference is bound to a valid derived object.

#### u10-l3-q2 · Choose one answer

What does override ask the compiler to verify?

Changed fields — hint, per-option feedback.

Earlier hint — Public inheritance can express a derived type with a base interface. A virtual function dispatches to the derived override through a base pointer or reference. Use override to catch signature mistakes. A polymorphic base needs a virtual destructor when deleting derived objects through a base pointer.

**Hint** — Imagine misspelling a method inherited from a base class.

- **✓** <code>That the function overrides a base virtual function</code> — override detects a mismatching base virtual signature.
- <code>That the class is private</code> — Access labels set visibility.
- <code>That the function returns void</code> — An override may return a value.
- <code>That the class has no members</code> — The keyword checks a member function signature.

#### u10-l3-q3 · Choose one answer

Which declaration requests public inheritance?

Changed fields — hint, per-option feedback.

Earlier hint — Public inheritance can express a derived type with a base interface. A virtual function dispatches to the derived override through a base pointer or reference. Use override to catch signature mistakes. A polymorphic base needs a virtual destructor when deleting derived objects through a base pointer.

**Hint** — Look for a colon followed by the access level and base type.

- <code>class Cat inherits Animal {};</code> — C++ uses a colon to introduce base classes.
- <code>class Cat extends Animal {};</code> — Extends is not a C++ keyword.
- **✓** <code>class Cat : public Animal {};</code> — A colon introduces base classes; public specifies the inheritance access.
- <code>class Cat public Animal {};</code> — Add a colon before the access specifier.

#### u10-l3-q4 · Choose one answer

Which base destructor supports deleting derived objects through a base pointer?

Changed fields — hint, per-option feedback.

Earlier hint — Public inheritance can express a derived type with a base interface. A virtual function dispatches to the derived override through a base pointer or reference. Use override to catch signature mistakes. A polymorphic base needs a virtual destructor when deleting derived objects through a base pointer.

**Hint** — Destruction needs to dispatch to the actual type.

- <code>~Base()=delete;</code> — Deleting the destructor prevents its use.
- <code>int ~Base();</code> — A destructor has no return type.
- <code>static ~Base();</code> — Destruction acts on a particular instance.
- **✓** <code>virtual ~Base()=default;</code> — A virtual destructor dispatches destruction correctly through the base interface.

#### u10-l3-q5 · Choose one answer

What is the safest first approach for owning collections of values?

Changed fields — hint, per-option feedback.

Earlier hint — Public inheritance can express a derived type with a base interface. A virtual function dispatches to the derived override through a base pointer or reference. Use override to catch signature mistakes. A polymorphic base needs a virtual destructor when deleting derived objects through a base pointer.

**Hint** — Prefer a type that releases its resources when its lifetime ends.

- <code>Manually pair every new with delete</code> — Manual cleanup becomes fragile on early exits.
- **✓** <code>Use standard containers and automatic object lifetimes</code> — Containers and automatic lifetimes reduce manual memory management errors.
- <code>Ignore resource ownership</code> — Every resource needs a defined lifetime.
- <code>Store only dangling pointers</code> — Dangling pointers can no longer be safely dereferenced.

## Unit 12 · Records and lookup

### Lesson 34 · Build a player record

Store a name and score together and retrieve one field.

Earlier description — Group fields with struct

**Current example**

```cpp
struct Player {
  std::string name;
  int points;
};
Player p{"Ada", 7};
std::cout << p.points;
```

**Walkthrough**

1. **Line 2** — A Player record stores a name followed by integer points.  
   <code>Fields → name, points</code>
2. **Line 5** — Match the supplied values to the fields in declaration order.  
   <code>p.name = &quot;Ada&quot;, p.points = 7</code>
3. **Line 6** — The dot selects the points field only.  
   <code>Output → 7</code>

#### classic-12-1-q1 · Predict the output

What appears on screen?


```cpp
struct Player {
  std::string name;
  int points;
};
Player p{"Ada", 7};
std::cout << p.points;
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>7</code> · <code>Ada</code> · <code>9</code>

Earlier hint — A struct defines a type.

**Hint** — Store a name and score together and retrieve one field.

- **✓** <code>7</code> — Ada goes into name and 7 goes into points.
- <code>Ada</code> — Ada is stored in name.
- <code>9</code> — The second initializer supplies 7 points.
- <code>Ada 7</code> — The dot selects only the points field.

#### classic-12-1-q2 · Fill the blank

Complete the example to display 7.


```cpp
struct Player {
  std::string name;
  int points;
};
Player p{"Ada", 7};
std::cout << p.___
```

Changed fields — answer choices, hint, explanation, per-option feedback.

Earlier choices — <code>points();</code> · <code>points;</code> · <code>age;</code>

Earlier hint — Group fields with struct

Earlier explanation — A struct defines a type. Its public fields hold separate pieces of information. Braces supply values in field order and a dot selects one field.

**Hint** — Use the score field as data. A function call would need parentheses.

- <code>points();</code> — Parentheses would call a function, and points is a field.
- **✓** <code>points;</code> — points is a data field. Read it directly with p.points and finish the statement with a semicolon.
- <code>age;</code> — Player has no age field.
- <code>name;</code> — The name field contains Ada.

#### classic-12-1-q3 · Choose one answer

Which expression gives the name?


```cpp
struct Player {
  std::string name;
  int points;
};
Player p{"Ada", 7};
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>p.name</code> · <code>Player.name</code> · <code>p[0]</code>

Earlier hint — Group fields with struct

No earlier code.

**Hint** — Store a name and score together and retrieve one field.

- **✓** <code>p.name</code> — Use a dot on the instance p to access its name.
- <code>Player.name</code> — Player names the type. Select a field on the object.
- <code>p[0]</code> — This record has no indexing operator.
- <code>p.points</code> — Points holds the score.

#### classic-12-1-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
struct Player {
  std::string name;
  int points;
};
Player p{"Ada", 9};
std::cout << p.points;
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>7</code> · <code>9</code> · <code>Ada</code>

Earlier explanation — With 9 in place of 7, the result is 9. Use a dot on the instance p to access its name.

**Hint** — Compare 7 with 9.

- <code>7</code> — Check the new second initializer.
- **✓** <code>9</code> — Player stores the name first and the points second. Reading p.points gives the new second value, 9.
- <code>Ada</code> — The output selects points.
- <code>Ada 9</code> — Only one field is sent to the stream.

#### classic-12-1-q5 · Order the code

Create a Player for Ada with 7 points, then print the points.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with struct Player {

Earlier explanation — struct Player {
  std::string name;
  int points;
};
Player p{&quot;Ada&quot;, 7};
std::cout &lt;&lt; p.points;

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
struct Player {
  std::string name;
  int points;
};
Player p{"Ada", 7};
std::cout << p.points;
```

Ada goes into name and 7 goes into points.

### Lesson 35 · Visit a team

Sum the scores in a collection without copying each player.

Earlier description — Read records by reference

**Current example**

```cpp
struct Score { int n; };
std::vector<Score> team{{2},{5}};
int sum = 0;
for (const auto& s : team)
  sum += s.n;
std::cout << sum;
```

**Walkthrough**

1. **Line 2** — Each pair of inner braces constructs one Score record.  
   <code>team → [2, 5]</code>
2. **Line 3** — Start the running total at zero.  
   <code>sum = 0</code>
3. **Line 5** — Read the first record through s. Its n field contains two.  
   <code>sum = 2</code>
4. **Line 5** — Move to the second record and add its five points.  
   <code>sum = 7</code>
5. **Line 6** — The loop ends and the total appears on screen.  
   <code>Output → 7</code>

#### classic-12-2-q1 · Predict the output

What appears on screen?


```cpp
struct Score { int n; };
std::vector<Score> team{{2},{5}};
int sum = 0;
for (const auto& s : team)
  sum += s.n;
std::cout << sum;
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>5</code> · <code>7</code> · <code>10</code>

Earlier hint — A vector can store whole records.

**Hint** — Sum the scores in a collection without copying each player.

- <code>5</code> — Include the first score too.
- **✓** <code>7</code> — The total starts at zero and grows by 2 and then 5.
- <code>10</code> — The two scores differ. Add 2 and 5.
- <code>2</code> — The second iteration adds another score.

#### classic-12-2-q2 · Fill the blank

Complete the example to display 7.


```cpp
struct Score { int n; };
std::vector<Score> team{{2},{5}};
int sum = 0;
for (const auto& s : team)
  sum += ___;
std::cout << sum;
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>Score.n</code> · <code>team.n</code> · <code>s.n</code>

Earlier hint — Read records by reference

**Hint** — Find the name that stands for one record during the current iteration.

- <code>Score.n</code> — Score names the type, not the current record.
- <code>team.n</code> — The vector itself has no score field.
- **✓** <code>s.n</code> — A vector can store whole records. In a range loop, const auto&amp; borrows each record for reading without copying it.
- <code>team[0].n</code> — This repeatedly adds the first record.

#### classic-12-2-q3 · Choose one answer

What would an empty team print?


```cpp
struct Score { int n; };
std::vector<Score> team{};
int sum = 0;
for (const auto& s : team)
  sum += s.n;
std::cout << sum;
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>1</code> · <code>An error</code> · <code>0</code>

Earlier hint — Read records by reference

No earlier code.

**Hint** — Sum the scores in a collection without copying each player.

- <code>1</code> — The sum starts at zero.
- <code>An error</code> — An empty range is valid.
- **✓** <code>0</code> — An empty range runs the loop body zero times, leaving the starting sum.
- <code>Nothing</code> — The final output runs even when the loop is skipped.

#### classic-12-2-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
struct Score { int n; };
std::vector<Score> team{{5},{5}};
int sum = 0;
for (const auto& s : team)
  sum += s.n;
std::cout << sum;
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>5</code> · <code>7</code> · <code>10</code>

Earlier explanation — With {5} in place of {2}, the result is 10. An empty range runs the loop body zero times, leaving the starting sum.

**Hint** — Compare {2} with {5}.

- <code>5</code> — There are two distinct records with equal scores.
- <code>7</code> — The first score is now 5.
- **✓** <code>10</code> — Both records now carry 5 points. The sum starts at zero and reaches 10.
- <code>0</code> — The loop visits both records.

#### classic-12-2-q5 · Order the code

Declare the record type and team, then add the scores and print the total.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with struct Score { int n; };

Earlier explanation — struct Score { int n; };
std::vector&lt;Score&gt; team{{2},{5}};
int sum = 0;
for (const auto&amp; s : team)
  sum += s.n;
std::cout &lt;&lt; sum;

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
struct Score { int n; };
std::vector<Score> team{{2},{5}};
int sum = 0;
for (const auto& s : team)
  sum += s.n;
std::cout << sum;
```

The total starts at zero and grows by 2 and then 5.

### Lesson 36 · Find a score by name

Look up a player and check membership without creating a new entry.

Earlier description — Look up a key in a map

**Current example**

```cpp
std::map<std::string,int> scores;
scores["Ada"] = 4;
scores["Sam"] = 6;
std::cout << scores.at("Ada");
```

**Walkthrough**

1. **Line 1** — Create a map with names as keys and integers as values.  
   <code>Entries → 0</code>
2. **Line 2** — Store the number four under Ada’s name.  
   <code>Ada → 4</code>
3. **Line 3** — Store Sam’s score under a different key.  
   <code>Ada → 4, Sam → 6</code>
4. **Line 4** — Find the value linked to Ada. The lookup leaves both entries intact.  
   <code>Output → 4</code>

#### classic-12-3-q1 · Predict the output

What appears on screen?


```cpp
std::map<std::string,int> scores;
scores["Ada"] = 4;
scores["Sam"] = 6;
std::cout << scores.at("Ada");
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>6</code> · <code>2</code> · <code>4</code>

Earlier hint — A map associates each unique key with a value.

**Hint** — Look up a player and check membership without creating a new entry.

- <code>6</code> — Six belongs to Sam.
- <code>2</code> — That counts keys instead of looking up Ada.
- **✓** <code>4</code> — The lookup selects Ada and leaves Sam untouched.
- <code>10</code> — The lookup selects one score.

#### classic-12-3-q2 · Fill the blank

Complete the example to display 4.


```cpp
std::map<std::string,int> scores;
scores["Ada"] = 4;
scores["Sam"] = 6;
std::cout << scores.___("Ada");
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>at</code> · <code>front</code> · <code>get</code>

Earlier hint — Look up a key in a map

**Hint** — Use the checked lookup that takes an existing key.

- **✓** <code>at</code> — A map associates each unique key with a value. Brackets insert missing keys, while at reads an existing key and throws if it is missing.
- <code>front</code> — A map has no front member.
- <code>get</code> — A standard map has no get member.
- <code>size</code> — Size takes no key and counts entries.

#### classic-12-3-q3 · Choose one answer

Which query checks for Jo and leaves all scores unchanged, even when Jo is missing?


```cpp
std::map<std::string,int> scores;
scores["Ada"] = 4;
scores["Sam"] = 6;
```

Changed fields — prompt, answer choices, hint, code, per-option feedback.

Earlier prompt — How can you test for a key without inserting it?

Earlier choices — <code>scores.clear()</code> · <code>scores[&quot;Jo&quot;]</code> · <code>scores.count(&quot;Jo&quot;)</code>

Earlier hint — Look up a key in a map

No earlier code.

**Hint** — Look up a player and check membership without creating a new entry.

- <code>scores.clear()</code> — This removes all entries.
- <code>scores[&quot;Jo&quot;]</code> — Brackets add a missing key with a default value.
- **✓** <code>scores.count(&quot;Jo&quot;)</code> — count returns zero or one for a map and leaves its contents intact.
- <code>scores.erase(&quot;Jo&quot;)</code> — Erase would remove an existing entry. Use a query that leaves all entries intact.

#### classic-12-3-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::map<std::string,int> scores;
scores["Ada"] = 4;
scores["Sam"] = 6;
std::cout << scores.at("Sam");
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>2</code> · <code>6</code> · <code>4</code>

Earlier explanation — With at(&quot;Sam&quot;) in place of at(&quot;Ada&quot;), the result is 6. count returns zero or one for a map and leaves its contents intact.

**Hint** — Compare at(&quot;Ada&quot;) with at(&quot;Sam&quot;).

- <code>2</code> — Two counts the entries.
- **✓** <code>6</code> — Looking up Sam returns his score, 6. Ada’s score stays at 4.
- <code>4</code> — Four belongs to Ada.
- <code>10</code> — A lookup retrieves one value.

#### classic-12-3-q5 · Order the code

Create the map, store Ada’s score before Sam’s, then read Ada’s score.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::map&lt;std::string,int&gt; scores;

Earlier explanation — std::map&lt;std::string,int&gt; scores;
scores[&quot;Ada&quot;] = 4;
scores[&quot;Sam&quot;] = 6;
std::cout &lt;&lt; scores.at(&quot;Ada&quot;);

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::map<std::string,int> scores;
scores["Ada"] = 4;
scores["Sam"] = 6;
std::cout << scores.at("Ada");
```

The lookup selects Ada and leaves Sam untouched.

## Unit 13 · Algorithms on collections

### Lesson 37 · Sort the leaderboard

Sort a sequence and find its lowest and highest scores.

Earlier description — Order a range

**Current example**

```cpp
std::vector<int> v{8,2,5};
std::sort(v.begin(), v.end());
std::cout << v.front();
```

**Walkthrough**

1. **Line 1** — Read the three starting values in their original order.  
   <code>v = [8, 2, 5]</code>
2. **Line 2** — Rearrange the full range in ascending order. The endpoint is just past the last item.  
   <code>v = [2, 5, 8]</code>
3. **Line 3** — Read the first value after sorting.  
   <code>Output → 2</code>

#### classic-13-1-q1 · Predict the output

What appears on screen?


```cpp
std::vector<int> v{8,2,5};
std::sort(v.begin(), v.end());
std::cout << v.front();
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>8</code> · <code>5</code> · <code>2</code>

Earlier hint — Include &lt;algorithm&gt; for sort.

**Hint** — Sort a sequence and find its lowest and highest scores.

- <code>8</code> — Sorting changes the original front element.
- <code>5</code> — Five moves to the middle.
- **✓** <code>2</code> — Ascending order gives 2, 5, 8. The first value is the smallest.
- <code>3</code> — Three is the number of elements.

#### classic-13-1-q2 · Fill the blank

Complete the example to display 2.


```cpp
std::vector<int> v{8,2,5};
std::___(v.begin(), v.end());
std::cout << v.front();
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>reverse</code> · <code>sort</code> · <code>clear</code>

Earlier hint — Order a range

**Hint** — The operation must rearrange the elements from smallest to largest.

- <code>reverse</code> — Reversing would put 5 first.
- **✓** <code>sort</code> — Include &lt;algorithm&gt; for sort. The range starts at begin() and stops just before end(). Sorting changes the vector itself.
- <code>clear</code> — A clear operation would remove the elements.
- <code>find</code> — Finding a value requires a target and leaves the range in place.

#### classic-13-1-q3 · Choose one answer

Where does end() point?


```cpp
std::vector<int> v{8,2,5};
std::sort(v.begin(), v.end());
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>At index zero</code> · <code>Past the last element</code> · <code>At the largest value</code>

Earlier hint — Order a range

No earlier code.

**Hint** — Sort a sequence and find its lowest and highest scores.

- <code>At index zero</code> — The first position is begin().
- **✓** <code>Past the last element</code> — The final element is just before end(). Use back() on a nonempty vector to read it.
- <code>At the largest value</code> — The range endpoint is independent of element values.
- <code>At the final element</code> — The endpoint is excluded from the range.

#### classic-13-1-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::vector<int> v{8,2,5};
std::sort(v.begin(), v.end());
std::cout << v.back();
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>5</code> · <code>2</code> · <code>8</code>

Earlier explanation — With back in place of front, the result is 8. The final element is just before end(). Use back() on a nonempty vector to read it.

**Hint** — Compare front with back.

- <code>5</code> — Five ends up in the middle.
- <code>2</code> — Two is the first sorted element.
- **✓** <code>8</code> — Sorting gives 2, 5, 8. The back of the sorted vector holds 8.
- <code>3</code> — Three counts the elements.

#### classic-13-1-q5 · Order the code

Sort the vector and print its smallest value.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::vector&lt;int&gt; v{8,2,5};

Earlier explanation — std::vector&lt;int&gt; v{8,2,5};
std::sort(v.begin(), v.end());
std::cout &lt;&lt; v.front();

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::vector<int> v{8,2,5};
std::sort(v.begin(), v.end());
std::cout << v.front();
```

Ascending order gives 2, 5, 8. The first value is the smallest.

### Lesson 38 · Count passing scores

Use a lambda to count scores that meet a cutoff.

Earlier description — Write a lambda

**Current example**

```cpp
std::vector<int> v{4,5,7};
auto pass = [](int n){
  return n >= 5;
};
std::cout << std::count_if(
  v.begin(), v.end(), pass);
```

**Walkthrough**

1. **Line 1** — Begin with three scores to check.  
   <code>v = [4, 5, 7]</code>
2. **Line 3** — The lambda accepts a score if it reaches at least five.  
   <code>Rule → n &gt;= 5</code>
3. **Line 5** — Count matching elements. Four fails the rule.  
   <code>Matches → 0</code>
4. **Line 5** — Five equals the boundary and passes. Seven passes as well.  
   <code>Matches → 2</code>
5. **Line 5** — Print the number of passing scores.  
   <code>Output → 2</code>

#### classic-13-2-q1 · Predict the output

What appears on screen?


```cpp
std::vector<int> v{4,5,7};
auto pass = [](int n){
  return n >= 5;
};
std::cout << std::count_if(
  v.begin(), v.end(), pass);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>1</code> · <code>3</code> · <code>2</code>

Earlier hint — A lambda is a small unnamed function.

**Hint** — Use a lambda to count scores that meet a cutoff.

- <code>1</code> — Five also satisfies the inclusive test.
- <code>3</code> — Four fails the comparison.
- **✓** <code>2</code> — Both 5 and 7 meet the inclusive cutoff.
- <code>0</code> — Both 5 and 7 pass.

#### classic-13-2-q2 · Fill the blank

Complete the example to display 2.


```cpp
std::vector<int> v{4,5,7};
auto pass = [](int n){
  return n >= 5;
};
std::cout << std::___(
  v.begin(), v.end(), pass);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>find</code> · <code>count_if</code> · <code>sort</code>

Earlier hint — Write a lambda

**Hint** — The third argument is a test to run on each element.

- <code>find</code> — find looks for a specific value.
- **✓** <code>count_if</code> — A lambda is a small unnamed function. Here [] means it borrows no outside variables. count_if calls it for each item and counts true results.
- <code>sort</code> — Sorting rearranges elements.
- <code>count</code> — count compares with a value. Here pass must be called on each number.

#### classic-13-2-q3 · Choose one answer

What type does pass return?


```cpp
std::vector<int> v{4,5,7};
auto pass = [](int n){
  return n >= 5;
};
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>void</code> · <code>bool</code> · <code>std::string</code>

Earlier hint — Write a lambda

No earlier code.

**Hint** — Use a lambda to count scores that meet a cutoff.

- <code>void</code> — The return statement produces a result.
- **✓** <code>bool</code> — A comparison returns true or false. A strict cutoff excludes equality.
- <code>std::string</code> — The comparison does not create text.
- <code>int</code> — The parameter is an integer, but the comparison produces a truth value.

#### classic-13-2-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::vector<int> v{4,5,7};
auto pass = [](int n){
  return n > 5;
};
std::cout << std::count_if(
  v.begin(), v.end(), pass);
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>2</code> · <code>3</code> · <code>1</code>

Earlier explanation — With &gt; in place of &gt;=, the result is 1. A comparison returns true or false. A strict cutoff excludes equality.

**Hint** — Compare &gt;= with &gt;.

- <code>2</code> — The strict test excludes 5.
- <code>3</code> — Four and five fail the strict test.
- **✓** <code>1</code> — Only 7 is strictly greater than 5, so exactly one element passes.
- <code>0</code> — Seven still passes the test.

#### classic-13-2-q5 · Order the code

Create the vector, define the passing test, then count matching values.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::vector&lt;int&gt; v{4,5,7};

Earlier explanation — std::vector&lt;int&gt; v{4,5,7};
auto pass = &#91;&#93;(int n){
  return n &gt;= 5;
};
std::cout &lt;&lt; std::count_if(
  v.begin(), v.end(), pass);

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::vector<int> v{4,5,7};
auto pass = [](int n){
  return n >= 5;
};
std::cout << std::count_if(
  v.begin(), v.end(), pass);
```

Both 5 and 7 meet the inclusive cutoff.

### Lesson 39 · Add a starting bonus

Combine a starting bonus with every score in a range.

Earlier description — Fold a range into one total

**Current example**

```cpp
std::vector<int> v{2,3};
std::cout << std::accumulate(
  v.begin(), v.end(), 10);
```

**Walkthrough**

1. **Line 3** — Use the last argument as the starting value before visiting the range.  
   <code>Running sum → 10</code>
2. **Line 2** — Add the first element, two.  
   <code>Running sum → 12</code>
3. **Line 2** — Add the second element, three. Return the final sum to the output stream.  
   <code>Output → 15</code>

#### classic-13-3-q1 · Predict the output

What appears on screen?


```cpp
std::vector<int> v{2,3};
std::cout << std::accumulate(
  v.begin(), v.end(), 10);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>15</code> · <code>5</code> · <code>10</code>

Earlier hint — Include &lt;numeric&gt; for accumulate.

**Hint** — Combine a starting bonus with every score in a range.

- **✓** <code>15</code> — The bonus of 10 plus 2 plus 3 makes 15.
- <code>5</code> — Include the initial ten.
- <code>10</code> — The two elements still contribute to the sum.
- <code>16</code> — The elements are added to ten, not multiplied together.

#### classic-13-3-q2 · Fill the blank

Complete the example to display 15.


```cpp
std::vector<int> v{2,3};
std::cout << std::___(
  v.begin(), v.end(), 10);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>count</code> · <code>sort</code> · <code>accumulate</code>

Earlier hint — Fold a range into one total

**Hint** — Start with the final argument and add each number in the range.

- <code>count</code> — Counting occurrences of 10 would give zero.
- <code>sort</code> — Sorting only changes order.
- **✓** <code>accumulate</code> — Include &lt;numeric&gt; for accumulate. It begins with the last argument and adds each element in turn.
- <code>find</code> — Finding a value returns a position.

#### classic-13-3-q3 · Choose one answer

What does std::accumulate return for an empty range?

Changed fields — prompt, answer choices, hint, per-option feedback.

Earlier prompt — What does an empty range return?

Earlier choices — <code>The starting value</code> · <code>Always zero</code> · <code>The last item</code>

Earlier hint — Fold a range into one total

**Hint** — Combine a starting bonus with every score in a range.

- **✓** <code>The starting value</code> — The initial value contributes once even if no items follow.
- <code>Always zero</code> — The starting value can be nonzero.
- <code>The last item</code> — An empty range has no last element.
- <code>The range length</code> — A sum starts with the supplied initial value.

#### classic-13-3-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::vector<int> v{2,3};
std::cout << std::accumulate(
  v.begin(), v.end(), 0);
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>10</code> · <code>15</code> · <code>5</code>

Earlier explanation — With 0 in place of 10, the result is 5. The initial value contributes once even if no items follow.

**Hint** — Compare 10 with 0.

- <code>10</code> — The initial value is now zero.
- <code>15</code> — There is no longer a bonus of ten.
- **✓** <code>5</code> — Starting at zero gives 0 + 2 + 3, which is 5.
- <code>0</code> — Both elements still contribute.

#### classic-13-3-q5 · Order the code

Start with a vector, then compute the sum with a bonus of 10.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::vector&lt;int&gt; v{2,3};

Earlier explanation — std::vector&lt;int&gt; v{2,3};
std::cout &lt;&lt; std::accumulate(
  v.begin(), v.end(), 10);

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::vector<int> v{2,3};
std::cout << std::accumulate(
  v.begin(), v.end(), 10);
```

The bonus of 10 plus 2 plus 3 makes 15.

## Unit 14 · Files and text streams

### Lesson 40 · Save a score

Build a score message and choose how to save another round.

Earlier description — Write with ofstream

**Current example**

```cpp
std::ostringstream out;
out << "XP " << 8;
std::cout << out.str();
```

**Walkthrough**

1. **Line 1** — Create a stream that builds text in memory.  
   <code>Buffer → &quot;&quot;</code>
2. **Line 2** — Write the label, its trailing space and the number into the stream.  
   <code>Buffer → &quot;XP 8&quot;</code>
3. **Line 3** — Retrieve the text with str() and send it to the screen.  
   <code>Output → XP 8</code>

#### classic-14-1-q1 · Predict the output

What appears on screen?


```cpp
std::ostringstream out;
out << "XP " << 8;
std::cout << out.str();
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>8</code> · <code>XP 8</code> · <code>XP 3</code>

Earlier hint — Include &lt;fstream&gt;.

**Hint** — Build a score message and choose how to save another round.

- <code>8</code> — The stream also receives the label.
- **✓** <code>XP 8</code> — The space is part of the label. str() retrieves the buffered text.
- <code>XP 3</code> — The number written is eight.
- <code>XP8</code> — The quoted label ends in a space.

#### classic-14-1-q2 · Fill the blank

Complete the example to display XP 8.


```cpp
std::ostringstream out;
out << "XP " << 8;
std::cout << out.___();
```

Changed fields — answer choices, hint, explanation, per-option feedback.

Earlier choices — <code>size</code> · <code>str</code> · <code>open</code>

Earlier hint — Write with ofstream

Earlier explanation — Include &lt;fstream&gt;. Open std::ofstream file(&quot;score.txt&quot;) and check if (file) before writing. A normal open replaces old contents. Use std::ios::app as a second argument to append. A local stream closes when its scope ends. Practise the same insertion operator in memory with &lt;sstream&gt;.

**Hint** — Retrieve the complete text collected inside the stream.

- <code>size</code> — A length would not retrieve the message.
- **✓** <code>str</code> — out.str() returns the text collected by the output string stream.
- <code>open</code> — Opening a file is a different operation.
- <code>clear</code> — Clearing stream state does not retrieve text.

#### classic-14-1-q3 · Choose one answer

How should you open an output file to add a new round while keeping previous scores?

Changed fields — prompt, answer choices, hint, per-option feedback.

Earlier prompt — How do you keep previous rounds?

Earlier choices — <code>Open in default output mode</code> · <code>Open in append mode</code> · <code>Clear the file first</code>

Earlier hint — Write with ofstream

**Hint** — Build a score message and choose how to save another round.

- <code>Open in default output mode</code> — Default output mode replaces old contents.
- **✓** <code>Open in append mode</code> — Append places new text after existing data. Add a newline between records.
- <code>Clear the file first</code> — Clearing loses the previous rounds.
- <code>Reopen in truncation mode</code> — Truncation removes the old data.

#### classic-14-1-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::ostringstream out;
out << "XP " << 3;
std::cout << out.str();
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>8</code> · <code>XP 3</code> · <code>XP 8</code>

Earlier explanation — With 3 in place of 8, the result is XP 3. Append places new text after existing data. Add a newline between records.

**Hint** — Compare 8 with 3.

- <code>8</code> — The number changed, and the label remains.
- **✓** <code>XP 3</code> — The stream stores the label, a space and the new number 3. str() retrieves XP 3.
- <code>XP 8</code> — Check the number sent after the label.
- <code>XP3</code> — A space is stored after XP.

#### classic-14-1-q5 · Order the code

Build the message in a string stream before sending it to the screen.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::ostringstream out;

Earlier explanation — std::ostringstream out;
out &lt;&lt; &quot;XP &quot; &lt;&lt; 8;
std::cout &lt;&lt; out.str();

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::ostringstream out;
out << "XP " << 8;
std::cout << out.str();
```

The space is part of the label. str() retrieves the buffered text.

### Lesson 41 · Read saved lines

Count successful line reads, including a final line without a newline.

Earlier description — Loop with getline

**Current example**

```cpp
std::istringstream in("A\nB");
std::string line;
int n = 0;
while (std::getline(in,line))
  ++n;
std::cout << n;
```

**Walkthrough**

1. **Line 1** — The newline separates the input into two lines.  
   <code>Input → A<br>B</code>
2. **Line 3** — Start with zero successful reads.  
   <code>n = 0</code>
3. **Line 5** — The first read stores A and consumes the newline. Count this line.  
   <code>line = &quot;A&quot;, n = 1</code>
4. **Line 5** — The second read reaches the end after B. Those characters still form a line.  
   <code>line = &quot;B&quot;, n = 2</code>
5. **Line 6** — The next read fails, so the loop stops before counting again.  
   <code>Output → 2</code>

#### classic-14-2-q1 · Predict the output

What appears on screen?


```cpp
std::istringstream in("A\nB");
std::string line;
int n = 0;
while (std::getline(in,line))
  ++n;
std::cout << n;
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>1</code> · <code>2</code> · <code>3</code>

Earlier hint — Open std::ifstream file(&quot;score.txt&quot;) from &lt;fstream&gt;.

**Hint** — Count successful line reads, including a final line without a newline.

- <code>1</code> — The final line is read even without a trailing newline.
- **✓** <code>2</code> — The newline separates A and B. The last line counts even without a final newline.
- <code>3</code> — The separator is not a third line.
- <code>0</code> — The first read succeeds immediately.

#### classic-14-2-q2 · Fill the blank

Complete the example to display 2.


```cpp
std::istringstream in("A\nB");
std::string line;
int n = 0;
while (std::___(in,line))
  ++n;
std::cout << n;
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>read</code> · <code>puts</code> · <code>getline</code>

Earlier hint — Loop with getline

**Hint** — Read up to the next newline into the string.

- <code>read</code> — Reading a fixed byte count would not split lines.
- <code>puts</code> — puts writes output.
- **✓** <code>getline</code> — Open std::ifstream file(&quot;score.txt&quot;) from &lt;fstream&gt;. Check the stream before reading. Use while (std::getline(file,line)) to process only successful reads. Here an in-memory stream stands in for the file.
- <code>get</code> — A single character read does not extract a full line into this string.

#### classic-14-2-q3 · Choose one answer

Which stream reads a disk file?

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>std::ifstream</code> · <code>std::cout</code> · <code>std::ofstream</code>

Earlier hint — Loop with getline

**Hint** — Count successful line reads, including a final line without a newline.

- **✓** <code>std::ifstream</code> — An input stream supplies characters. getline consumes one line per successful call.
- <code>std::cout</code> — cout supplies output to the console.
- <code>std::ofstream</code> — An ofstream writes a file.
- <code>std::ostringstream</code> — This builds text in memory.

#### classic-14-2-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::istringstream in("AB");
std::string line;
int n = 0;
while (std::getline(in,line))
  ++n;
std::cout << n;
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>1</code> · <code>2</code> · <code>3</code>

Earlier explanation — With AB in place of A\nB, the result is 1. An input stream supplies characters. getline consumes one line per successful call.

**Hint** — Compare A\nB with AB.

- **✓** <code>1</code> — Without a newline, AB forms a single line. The next read fails and the loop stops.
- <code>2</code> — There is no separator between A and B.
- <code>3</code> — Two characters form just one line.
- <code>0</code> — The final characters count even without a trailing newline.

#### classic-14-2-q5 · Order the code

Create the stream first. Read and count its lines before printing the count.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::istringstream in(&quot;A\nB&quot;);

Earlier explanation — std::istringstream in(&quot;A\nB&quot;);
std::string line;
int n = 0;
while (std::getline(in,line))
  ++n;
std::cout &lt;&lt; n;

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::istringstream in("A\nB");
std::string line;
int n = 0;
while (std::getline(in,line))
  ++n;
std::cout << n;
```

The newline separates A and B. The last line counts even without a final newline.

### Lesson 42 · Parse a record

Validate a name and a number before using them.

Earlier description — Extract typed fields

**Current example**

```cpp
std::istringstream row("Ada 9");
std::string name;
int n;
if (row >> name >> n)
  std::cout << n;
else std::cout << "bad";
```

**Walkthrough**

1. **Line 1** — Treat the supplied text as an input stream.  
   <code>Input → Ada 9</code>
2. **Line 4** — Extract the name first. The next token is a valid integer, so the check succeeds.  
   <code>name = &quot;Ada&quot;, n = 9</code>
3. **Line 5** — Print the integer. The failure branch is skipped.  
   <code>Output → 9</code>

#### classic-14-3-q1 · Predict the output

What appears on screen?


```cpp
std::istringstream row("Ada 9");
std::string name;
int n;
if (row >> name >> n)
  std::cout << n;
else std::cout << "bad";
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>bad</code> · <code>Ada</code> · <code>9</code>

Earlier hint — An istringstream lets you read from a string like cin.

**Hint** — Validate a name and a number before using them.

- <code>bad</code> — Both extractions succeed.
- <code>Ada</code> — The output selects the integer.
- **✓** <code>9</code> — The first word fits a string and the next token is a valid integer.
- <code>Ada 9</code> — Only n is printed.

#### classic-14-3-q2 · Fill the blank

Complete the example to display 9.


```cpp
std::istringstream row("Ada 9");
std::string name;
int n;
if (row ___ name >> n)
  std::cout << n;
else std::cout << "bad";
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>==</code> · <code>&lt;&lt;</code> · <code>&gt;&gt;</code>

Earlier hint — Extract typed fields

**Hint** — Use arrows pointing from the stream to the receiving variable.

- <code>==</code> — An equality test cannot fill the variable.
- <code>&lt;&lt;</code> — This operator sends output.
- **✓** <code>&gt;&gt;</code> — An istringstream lets you read from a string like cin. Test the extraction before using the fields.
- <code>+</code> — Addition does not extract tokens.

#### classic-14-3-q3 · Choose one answer

What happens with just Ada?


```cpp
std::istringstream row("Ada");
std::string name;
int n;
if (row >> name >> n) std::cout << n;
else std::cout << "bad";
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>The check fails</code> · <code>n becomes 9</code> · <code>The name is printed</code>

Earlier hint — Extract typed fields

No earlier code.

**Hint** — Validate a name and a number before using them.

- **✓** <code>The check fails</code> — Missing or nonnumeric input fails integer extraction and selects the fallback.
- <code>n becomes 9</code> — No second token supplies 9.
- <code>The name is printed</code> — The failure branch prints the error message.
- <code>The stream invents a zero</code> — A missing token causes extraction to fail.

#### classic-14-3-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::istringstream row("Ada nine");
std::string name;
int n;
if (row >> name >> n)
  std::cout << n;
else std::cout << "bad";
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>9</code> · <code>Ada</code> · <code>bad</code>

Earlier explanation — With Ada nine in place of Ada 9, the result is bad. Missing or nonnumeric input fails integer extraction and selects the fallback.

**Hint** — Compare Ada 9 with Ada nine.

- <code>9</code> — Integer extraction needs digits here.
- <code>Ada</code> — Only n or the failure message can print.
- **✓** <code>bad</code> — The token nine cannot be extracted as an integer, so the error branch prints bad.
- <code>nine</code> — The program does not echo the failed token.

#### classic-14-3-q5 · Order the code

Create the input stream before the variables, then handle success and failure.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::istringstream row(&quot;Ada 9&quot;);

Earlier explanation — std::istringstream row(&quot;Ada 9&quot;);
std::string name;
int n;
if (row &gt;&gt; name &gt;&gt; n)
  std::cout &lt;&lt; n;
else std::cout &lt;&lt; &quot;bad&quot;;

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::istringstream row("Ada 9");
std::string name;
int n;
if (row >> name >> n)
  std::cout << n;
else std::cout << "bad";
```

The first word fits a string and the next token is a valid integer.

## Unit 15 · Errors and testing

### Lesson 43 · Represent a missing score

Tell a missing score apart from a real score of zero.

Earlier description — Use optional from C++17

**Current example**

```cpp
std::optional<int> score;
std::cout << score.value_or(8);
```

**Walkthrough**

1. **Line 1** — Default construction leaves the optional without a stored integer.  
   <code>score → empty</code>
2. **Line 2** — Ask for a value with eight as the fallback. The optional itself stays empty.  
   <code>Returned value → 8</code>
3. **Line 2** — Send that fallback to the screen.  
   <code>Output → 8</code>

#### classic-15-1-q1 · Predict the output

What appears on screen?


```cpp
std::optional<int> score;
std::cout << score.value_or(8);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>1</code> · <code>0</code> · <code>8</code>

Earlier hint — Include &lt;optional&gt;.

**Hint** — Tell a missing score apart from a real score of zero.

- <code>1</code> — The program prints a value instead of a presence flag.
- <code>0</code> — An empty optional has no stored zero.
- **✓** <code>8</code> — A default optional is empty, so the fallback appears.
- <code>Nothing</code> — A fallback provides a printable result.

#### classic-15-1-q2 · Fill the blank

Complete the example to display 8.


```cpp
std::optional<int> score;
std::cout << score.___(8);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>size</code> · <code>value</code> · <code>value_or</code>

Earlier hint — Use optional from C++17

**Hint** — Look for the operation that takes a fallback argument.

- <code>size</code> — An optional does not count elements.
- <code>value</code> — value takes no fallback and throws when empty.
- **✓** <code>value_or</code> — Include &lt;optional&gt;. An optional&lt;int&gt; holds an integer or no value at all. value_or supplies a fallback when empty.
- <code>get</code> — There is no get member here.

#### classic-15-1-q3 · Choose one answer

Which expression checks presence?


```cpp
std::optional<int> score;
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>score.has_value()</code> · <code>score.empty()</code> · <code>score.size()</code>

Earlier hint — Use optional from C++17

No earlier code.

**Hint** — Tell a missing score apart from a real score of zero.

- **✓** <code>score.has_value()</code> — A stored zero is a present value. Only absence triggers the fallback.
- <code>score.empty()</code> — An optional uses a presence query instead of empty.
- <code>score.size()</code> — An optional has no size member.
- <code>score.value()</code> — Reading the value can throw when it is absent.

#### classic-15-1-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::optional<int> score = 0;
std::cout << score.value_or(8);
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>1</code> · <code>0</code> · <code>8</code>

Earlier explanation — With score = 0; in place of score;, the result is 0. A stored zero is a present value. Only absence triggers the fallback.

**Hint** — Compare score; with score = 0;.

- <code>1</code> — The code displays the stored number instead of a flag.
- **✓** <code>0</code> — The optional now holds a value. Zero is returned even though the fallback is 8.
- <code>8</code> — The fallback is skipped for a stored zero.
- <code>Nothing</code> — Zero is a printable integer.

#### classic-15-1-q5 · Choose one answer

Which single replacement in this original example gives 0?


```cpp
std::optional<int> score;
std::cout << score.value_or(8);
```

Changed fields — answer choices, per-option feedback.

Earlier choices — <code>score; → score = 0;</code> · <code>Remove the output statement</code> · <code>Keep the code unchanged</code>

**Hint** — A default optional is empty, so the fallback appears.

- **✓** <code>score; → score = 0;</code> — Replacing score; with score = 0; produces 0. Include &lt;optional&gt;. An optional&lt;int&gt; holds an integer or no value at all. value_or supplies a fallback when empty.
- <code>Remove the output statement</code> — Removing output cannot display a digit.
- <code>Keep the code unchanged</code> — The original empty optional uses 8.
- <code>score; → score = 1;</code> — Storing one would print one.

### Lesson 44 · Catch a failed lookup

Handle an invalid index with a matching exception handler.

Earlier description — Handle an exception

**Current example**

```cpp
std::vector<int> v{6};
try { std::cout << v.at(1); }
catch (const std::out_of_range&) {
  std::cout << "missing";
}
```

**Walkthrough**

1. **Line 1** — There is only one element, so the only valid position is zero.  
   <code>v = [6]</code>
2. **Line 2** — The checked lookup asks for position one. It throws before a number can print.  
   <code>Exception → out_of_range</code>
3. **Line 3** — Control jumps to the matching handler.  
   <code>Handler → catch</code>
4. **Line 4** — The handler supplies a message in place of the number.  
   <code>Output → missing</code>

#### classic-15-2-q1 · Predict the output

What appears on screen?


```cpp
std::vector<int> v{6};
try { std::cout << v.at(1); }
catch (const std::out_of_range&) {
  std::cout << "missing";
}
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>missing</code> · <code>0</code> · <code>6</code>

Earlier hint — An exception interrupts normal execution.

**Hint** — Handle an invalid index with a matching exception handler.

- **✓** <code>missing</code> — One element gives only index zero. Index one jumps to the handler.
- <code>0</code> — A failed checked lookup throws instead of returning zero.
- <code>6</code> — Six is stored at index zero.
- <code>Nothing</code> — The handler prints a message.

#### classic-15-2-q2 · Fill the blank

Complete the example to display missing.


```cpp
std::vector<int> v{6};
try { std::cout << v.at(1); }
___ (const std::out_of_range&) {
  std::cout << "missing";
}
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>catch</code> · <code>else</code> · <code>case</code>

Earlier hint — Handle an exception

**Hint** — A handler follows the closing brace of the try block.

- **✓** <code>catch</code> — An exception interrupts normal execution. Put a risky operation inside try. A matching catch handles the error. vector::at checks bounds and throws std::out_of_range for a missing index.
- <code>else</code> — An else belongs to a conditional.
- <code>case</code> — A case belongs to a switch.
- <code>finally</code> — C++ has no finally clause.

#### classic-15-2-q3 · Choose one answer

For a std::vector v, which access throws std::out_of_range for an invalid index?

Changed fields — prompt, answer choices, hint, per-option feedback.

Earlier prompt — Which access checks bounds?

Earlier choices — <code>Both always check</code> · <code>v.at(i)</code> · <code>v[i]</code>

Earlier hint — Handle an exception

**Hint** — Handle an invalid index with a matching exception handler.

- <code>Both always check</code> — Only at guarantees this exception on a bad index.
- **✓** <code>v.at(i)</code> — at checks the index before reading. A valid index returns the element normally.
- <code>v[i]</code> — Subscript access requires a valid index.
- <code>Neither checks</code> — The at member checks its argument.

#### classic-15-2-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::vector<int> v{6};
try { std::cout << v.at(0); }
catch (const std::out_of_range&) {
  std::cout << "missing";
}
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>missing</code> · <code>0</code> · <code>6</code>

Earlier explanation — With at(0) in place of at(1), the result is 6. at checks the index before reading. A valid index returns the element normally.

**Hint** — Compare at(1) with at(0).

- <code>missing</code> — Index zero is valid here.
- <code>0</code> — Zero is the index, not the stored value.
- **✓** <code>6</code> — Index zero is valid and contains 6, so the exception handler is skipped.
- <code>Nothing</code> — The successful access reaches the output.

#### classic-15-2-q5 · Order the code

Try the checked lookup and handle a missing element.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::vector&lt;int&gt; v{6};

Earlier explanation — std::vector&lt;int&gt; v{6};
try { std::cout &lt;&lt; v.at(1); }
catch (const std::out_of_range&amp;) {
  std::cout &lt;&lt; &quot;missing&quot;;
}

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::vector<int> v{6};
try { std::cout << v.at(1); }
catch (const std::out_of_range&) {
  std::cout << "missing";
}
```

One element gives only index zero. Index one jumps to the handler.

### Lesson 45 · Test the cutoff

Test a rule below, at and above its boundary.

Earlier description — Check boundary values

**Current example**

```cpp
auto pass = [](int x){
  return x > 5;
};
std::cout << std::boolalpha
          << pass(5);
```

**Walkthrough**

1. **Line 2** — The rule requires a value strictly greater than five.  
   <code>Rule → x &gt; 5</code>
2. **Line 5** — Supply five. Equality fails the strict comparison.  
   <code>pass(5) → false</code>
3. **Line 4** — The stream uses words for Boolean values because boolalpha is active.  
   <code>Output → false</code>

#### classic-15-3-q1 · Predict the output

What appears on screen?


```cpp
auto pass = [](int x){
  return x > 5;
};
std::cout << std::boolalpha
          << pass(5);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>5</code> · <code>false</code> · <code>true</code>

Earlier hint — A test compares actual behavior with an expected result.

**Hint** — Test a rule below, at and above its boundary.

- <code>5</code> — The comparison returns a Boolean.
- **✓** <code>false</code> — Five is equal to the threshold. boolalpha prints the truth value in words.
- <code>true</code> — Equality does not satisfy a strict greater-than test.
- <code>0</code> — boolalpha displays the word for the truth value.

#### classic-15-3-q2 · Fill the blank

Complete the example to display false.


```cpp
auto pass = [](int x){
  return x > 5;
};
std::cout << std::___
          << pass(5);
```

Changed fields — answer choices, hint, explanation, per-option feedback.

Earlier choices — <code>hex</code> · <code>fixed</code> · <code>boolalpha</code>

Earlier hint — Check boundary values

Earlier explanation — A test compares actual behavior with an expected result. Try values below, at and above a boundary. With &lt;cassert&gt;, assert(condition) stops a debug run if the condition fails.

**Hint** — Choose the setting that changes how truth values are displayed.

- <code>hex</code> — Hex changes the base for integers.
- <code>fixed</code> — Fixed changes floating-point formatting.
- **✓** <code>boolalpha</code> — std::boolalpha makes the output stream display true and false as words.
- <code>scientific</code> — Scientific changes floating-point formatting.

#### classic-15-3-q3 · Choose one answer

Which input exposes a bug between &gt; 5 and &gt;= 5?

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>4</code> · <code>6</code> · <code>5</code>

Earlier hint — Check boundary values

**Hint** — Test a rule below, at and above its boundary.

- <code>4</code> — Both rules reject four.
- <code>6</code> — Both rules accept six.
- **✓** <code>5</code> — Only equality distinguishes those two rules.
- <code>0</code> — Both rules reject zero.

#### classic-15-3-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
auto pass = [](int x){
  return x >= 5;
};
std::cout << std::boolalpha
          << pass(5);
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>5</code> · <code>true</code> · <code>false</code>

Earlier explanation — With &gt;= 5 in place of &gt; 5, the result is true. Only equality distinguishes those two rules.

**Hint** — Compare &gt; 5 with &gt;= 5.

- <code>5</code> — The result is a truth value.
- **✓** <code>true</code> — Five is equal to the boundary. The inclusive comparison succeeds and boolalpha prints true.
- <code>false</code> — The new comparison includes equality.
- <code>1</code> — boolalpha displays the word for true.

#### classic-15-3-q5 · Order the code

Define the test before printing its result in words.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with auto pass = &#91;&#93;(int x){

Earlier explanation — auto pass = &#91;&#93;(int x){
  return x &gt; 5;
};
std::cout &lt;&lt; std::boolalpha
          &lt;&lt; pass(5);

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
auto pass = [](int x){
  return x > 5;
};
std::cout << std::boolalpha
          << pass(5);
```

Five is equal to the threshold. boolalpha prints the truth value in words.

## Unit 16 · Generic code and lifetime

### Lesson 46 · Follow recursive calls

Trace a recursive sum until it reaches its base case.

Earlier description — Reduce a problem to a smaller one

**Current example**

```cpp
int total(int n) {
  if (n <= 0) return 0;
  return n + total(n-1);
}
std::cout << total(3);
```

**Walkthrough**

1. **Line 5** — Call total with three. Each unfinished call waits for the next result.  
   <code>Call → total(3)</code>
2. **Line 3** — Reduce the input by one each time, keeping the additions waiting.  
   <code>3 + 2 + 1 + total(0)</code>
3. **Line 2** — Zero satisfies the base case. Return zero without making another call.  
   <code>total(0) = 0</code>
4. **Line 3** — Finish the additions in reverse order. One plus zero is one, then two plus one is three.  
   <code>total(2) = 3</code>
5. **Line 5** — The outer call adds three to that subtotal.  
   <code>Output → 6</code>

#### classic-16-1-q1 · Predict the output

What appears on screen?


```cpp
int total(int n) {
  if (n <= 0) return 0;
  return n + total(n-1);
}
std::cout << total(3);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>10</code> · <code>3</code> · <code>6</code>

Earlier hint — A recursive function calls itself.

**Hint** — Trace a recursive sum until it reaches its base case.

- <code>10</code> — Ten includes an extra term of four.
- <code>3</code> — The recursive calls contribute two and one.
- **✓** <code>6</code> — The calls expand to 3 + 2 + 1 + 0.
- <code>0</code> — Zero is the base case. The earlier calls still add their terms.

#### classic-16-1-q2 · Fill the blank

Complete the example to display 6.


```cpp
int total(int n) {
  if (n <= 0) return 0;
  return n + total(___);
}
std::cout << total(3);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>n+1</code> · <code>n</code> · <code>n-1</code>

Earlier hint — Reduce a problem to a smaller one

**Hint** — Make the next call one step closer to zero.

- <code>n+1</code> — Increasing positive n moves away from zero.
- <code>n</code> — Repeating n never reaches the stopping test.
- **✓** <code>n-1</code> — A recursive function calls itself. A base case returns immediately. Each call must approach that case. Place this function above main and the output line inside main.
- <code>n*2</code> — Doubling a positive value moves away from zero.

#### classic-16-1-q3 · Choose one answer

What stops the calls?


```cpp
int total(int n) {
  if (n <= 0) return 0;
  return n + total(n-1);
}
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>n + total(n-1)</code> · <code>n &lt;= 0</code> · <code>The first positive n</code>

Earlier hint — Reduce a problem to a smaller one

No earlier code.

**Hint** — Trace a recursive sum until it reaches its base case.

- <code>n + total(n-1)</code> — This line makes another call.
- **✓** <code>n &lt;= 0</code> — The base case ends the chain. Each extra positive step adds its own value.
- <code>The first positive n</code> — Positive inputs continue the recursion.
- <code>The output statement</code> — The output waits for the calls to return.

#### classic-16-1-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
int total(int n) {
  if (n <= 0) return 0;
  return n + total(n-1);
}
std::cout << total(4);
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>6</code> · <code>10</code> · <code>3</code>

Earlier explanation — With total(4) in place of total(3), the result is 10. The base case ends the chain. Each extra positive step adds its own value.

**Hint** — Compare total(3) with total(4).

- <code>6</code> — Six is the subtotal before adding four.
- **✓** <code>10</code> — Starting at four adds one more term. The sum is 4 + 3 + 2 + 1 + 0.
- <code>3</code> — Include every positive argument from four down to one.
- <code>4</code> — Four is added to the remaining sum.

#### classic-16-1-q5 · Order the code

Define the recursive sum with a stopping condition, then call it.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with int total(int n) {

Earlier explanation — int total(int n) {
  if (n &lt;= 0) return 0;
  return n + total(n-1);
}
std::cout &lt;&lt; total(3);

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
int total(int n) {
  if (n <= 0) return 0;
  return n + total(n-1);
}
std::cout << total(3);
```

The calls expand to 3 + 2 + 1 + 0.

### Lesson 47 · Reuse a function for two types

Use one template to double both integers and decimal numbers.

Earlier description — Introduce a template parameter

**Current example**

```cpp
template<class T>
T twice(T x) { return x+x; }
std::cout << twice(4);
```

**Walkthrough**

1. **Line 1** — T is a placeholder for a type that will be selected at a call.  
   <code>Type parameter → T</code>
2. **Line 3** — The argument four is an integer. The compiler selects int for T.  
   <code>T = int, x = 4</code>
3. **Line 2** — The instantiated function adds x to itself and returns the result.  
   <code>Returned value → 8</code>
4. **Line 3** — Send the returned value to the output stream.  
   <code>Output → 8</code>

#### classic-16-2-q1 · Predict the output

What appears on screen?


```cpp
template<class T>
T twice(T x) { return x+x; }
std::cout << twice(4);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>5</code> · <code>8</code> · <code>4</code>

Earlier hint — A function template uses T as a type placeholder.

**Hint** — Use one template to double both integers and decimal numbers.

- <code>5</code> — The expression adds a second copy of four.
- **✓** <code>8</code> — An integer argument selects an integer version. Adding 4 to itself gives 8.
- <code>4</code> — The result includes two copies of x.
- <code>16</code> — The operation is addition, not multiplication.

#### classic-16-2-q2 · Fill the blank

Complete the example to display 8.


```cpp
___<class T>
T twice(T x) { return x+x; }
std::cout << twice(4);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>struct</code> · <code>template</code> · <code>using</code>

Earlier hint — Introduce a template parameter

**Hint** — Look for the keyword that introduces type parameters.

- <code>struct</code> — A struct declaration introduces a record type.
- **✓** <code>template</code> — A function template uses T as a type placeholder. The compiler infers T from the argument. Define the template above main and put the output inside main.
- <code>using</code> — Using can introduce an alias.
- <code>typename</code> — This can name a type parameter inside the brackets, but cannot introduce the template.

#### classic-16-2-q3 · Choose one answer

What must the type support here?


```cpp
template<class T>
T twice(T x) { return x+x; }
```

Changed fields — answer choices, hint, explanation, code, per-option feedback.

Earlier choices — <code>Inheritance</code> · <code>A field named x</code> · <code>Addition yielding a usable result</code>

Earlier hint — Introduce a template parameter

Earlier explanation — The same addition works for double, so a fractional argument can keep its fraction.

No earlier code.

**Hint** — Use one template to double both integers and decimal numbers.

- <code>Inheritance</code> — The function uses no base class.
- <code>A field named x</code> — The name x belongs to the parameter.
- **✓** <code>Addition yielding a usable result</code> — The expression x + x must be valid and its result must be usable as the return type T.
- <code>A default constructor</code> — The argument is supplied directly. The body needs the addition operator.

#### classic-16-2-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
template<class T>
T twice(T x) { return x+x; }
std::cout << twice(2.5);
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>4</code> · <code>8</code> · <code>5</code>

Earlier explanation — With twice(2.5) in place of twice(4), the result is 5. The same addition works for double, so a fractional argument can keep its fraction.

**Hint** — Compare twice(4) with twice(2.5).

- <code>4</code> — The argument retains its fractional part.
- <code>8</code> — The argument has changed from 4 to 2.5.
- **✓** <code>5</code> — The argument is a double. Adding 2.5 to itself produces 5, displayed without trailing zeros.
- <code>2.5</code> — Add the argument to itself.

#### classic-16-2-q5 · Order the code

Declare a generic doubling function before using it with an integer.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with template&lt;class T&gt;

Earlier explanation — template&lt;class T&gt;
T twice(T x) { return x+x; }
std::cout &lt;&lt; twice(4);

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
template<class T>
T twice(T x) { return x+x; }
std::cout << twice(4);
```

An integer argument selects an integer version. Adding 4 to itself gives 8.

### Lesson 48 · Transfer ownership

Move a resource to another owner and check which pointer is empty.

Earlier description — Move a unique_ptr

**Current example**

```cpp
auto a = std::make_unique<int>(7);
auto b = std::move(a);
std::cout << (a ? 1 : 0);
```

**Walkthrough**

1. **Line 1** — Create an integer owned by the unique pointer a.  
   <code>a → 7</code>
2. **Line 2** — Initialize b by moving ownership from a. The integer stays alive under its new owner.  
   <code>a → empty, b → 7</code>
3. **Line 3** — The condition checks whether a still owns anything. Its false branch selects zero.  
   <code>Output → 0</code>

#### classic-16-3-q1 · Predict the output

What appears on screen?


```cpp
auto a = std::make_unique<int>(7);
auto b = std::move(a);
std::cout << (a ? 1 : 0);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>7</code> · <code>0</code> · <code>1</code>

Earlier hint — A local object is destroyed when its scope ends.

**Hint** — Move a resource to another owner and check which pointer is empty.

- <code>7</code> — The test checks ownership without reading the integer.
- **✓** <code>0</code> — After the transfer a is empty. The conditional picks 0 when its test is false.
- <code>1</code> — Ownership moved away from a.
- <code>An error</code> — Testing an empty unique pointer is valid.

#### classic-16-3-q2 · Fill the blank

Complete the example to display 0.


```cpp
auto a = std::make_unique<int>(7);
auto b = std::___(a);
std::cout << (a ? 1 : 0);
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>move</code> · <code>sort</code> · <code>copy</code>

Earlier hint — Move a unique_ptr

**Hint** — Find the helper that lets the new pointer take ownership.

- **✓** <code>move</code> — A local object is destroyed when its scope ends. For a dynamically allocated object, a unique_ptr from &lt;memory&gt; takes responsibility for cleanup. std::move from &lt;utility&gt; lets a new owner take over.
- <code>sort</code> — Sorting takes an iterator range.
- <code>copy</code> — A unique pointer cannot be copied.
- <code>swap</code> — Swapping requires a second object.

#### classic-16-3-q3 · Choose one answer

Who owns the integer now?


```cpp
auto a = std::make_unique<int>(7);
auto b = std::move(a);
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>Both independently</code> · <code>b</code> · <code>a</code>

Earlier hint — Move a unique_ptr

No earlier code.

**Hint** — Move a resource to another owner and check which pointer is empty.

- <code>Both independently</code> — A unique pointer has one owner.
- **✓** <code>b</code> — b holds the integer and will release it automatically when destroyed.
- <code>a</code> — The move transferred ownership out of a.
- <code>Neither</code> — The managed integer remains alive under its new owner.

#### classic-16-3-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
auto a = std::make_unique<int>(7);
auto b = std::move(a);
std::cout << (b ? 1 : 0);
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>7</code> · <code>1</code> · <code>0</code>

Earlier explanation — With (b ? in place of (a ?, the result is 1. b holds the integer and will release it automatically when destroyed.

**Hint** — Compare (a ? with (b ?.

- <code>7</code> — The conditional tests ownership without dereferencing.
- **✓** <code>1</code> — After the move, b owns the integer. The conditional selects 1 because b has a target.
- <code>0</code> — The destination received the pointer.
- <code>An error</code> — The destination is valid after the transfer.

#### classic-16-3-q5 · Order the code

Create an owner, transfer ownership, then test the original pointer.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with auto a = std::make_unique&lt;int&gt;(7);

Earlier explanation — auto a = std::make_unique&lt;int&gt;(7);
auto b = std::move(a);
std::cout &lt;&lt; (a ? 1 : 0);

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
auto a = std::make_unique<int>(7);
auto b = std::move(a);
std::cout << (a ? 1 : 0);
```

After the transfer a is empty. The conditional picks 0 when its test is false.

## Unit 17 · Final project · Quiz tracker

### Lesson 49 · Collect valid answers

Keep valid attempts and discard unexpected inputs.

Earlier description — Filter a stream of results

**Current example**

```cpp
std::istringstream in("1 0 7");
std::vector<int> answers;
int x;
while (in >> x)
  if (x == 0 || x == 1)
    answers.push_back(x);
std::cout << answers.size();
```

**Walkthrough**

1. **Line 1** — Prepare three tokens for the filter.  
   <code>Input → 1 0 7</code>
2. **Line 6** — The first token equals one. Add it to the list.  
   <code>answers = [1]</code>
3. **Line 6** — The second token equals zero. It counts as a valid wrong answer.  
   <code>answers = [1, 0]</code>
4. **Line 5** — Seven matches neither allowed value. Skip the append operation.  
   <code>answers = [1, 0]</code>
5. **Line 7** — Report the number of valid attempts.  
   <code>Output → 2</code>

#### classic-17-1-q1 · Predict the output

What appears on screen?


```cpp
std::istringstream in("1 0 7");
std::vector<int> answers;
int x;
while (in >> x)
  if (x == 0 || x == 1)
    answers.push_back(x);
std::cout << answers.size();
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>2</code> · <code>1</code> · <code>3</code>

Earlier hint — Start a new C++17 program with &lt;iostream&gt;, &lt;sstream&gt;, &lt;vector&gt; and &lt;algorithm&gt;.

**Hint** — Keep valid attempts and discard unexpected inputs.

- **✓** <code>2</code> — Two valid results remain after rejecting 7.
- <code>1</code> — Zero is also accepted.
- <code>3</code> — Seven fails both equality checks.
- <code>0</code> — One and zero both qualify.

#### classic-17-1-q2 · Fill the blank

Complete the example to display 2.


```cpp
std::istringstream in("1 0 7");
std::vector<int> answers;
int x;
while (in >> x)
  if (x == 0 || x == 1)
    answers.___(x);
std::cout << answers.size();
```

Changed fields — answer choices, hint, explanation, per-option feedback.

Earlier choices — <code>push_back</code> · <code>clear</code> · <code>pop_back</code>

Earlier hint — Filter a stream of results

Earlier explanation — Start a new C++17 program with &lt;iostream&gt;, &lt;sstream&gt;, &lt;vector&gt; and &lt;algorithm&gt;. Inside main, store one for correct and zero for incorrect. Skip other numbers. Use a fixed stream for a repeatable test.

**Hint** — Append the number to the end without changing earlier entries.

- **✓** <code>push_back</code> — push_back appends one accepted number to the vector.
- <code>clear</code> — Clearing removes the collected answers.
- <code>pop_back</code> — Popping removes an existing answer.
- <code>reserve</code> — Reserving storage does not insert an element.

#### classic-17-1-q3 · Choose one answer

Which input should leave the list empty?


```cpp
std::istringstream in("1 0 7");
std::vector<int> answers;
int x;
while (in >> x)
  if (x == 0 || x == 1)
    answers.push_back(x);
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>1 0</code> · <code>7 8</code> · <code>0 7</code>

Earlier hint — Filter a stream of results

No earlier code.

**Hint** — Keep valid attempts and discard unexpected inputs.

- <code>1 0</code> — Both values are valid.
- **✓** <code>7 8</code> — Only zeros and ones enter the list. Each valid token increases its size.
- <code>0 7</code> — Zero is a valid attempt.
- <code>7 1</code> — One is a valid attempt.

#### classic-17-1-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::istringstream in("1 0 1");
std::vector<int> answers;
int x;
while (in >> x)
  if (x == 0 || x == 1)
    answers.push_back(x);
std::cout << answers.size();
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>3</code> · <code>2</code> · <code>1</code>

Earlier explanation — With 1 0 1 in place of 1 0 7, the result is 3. Only zeros and ones enter the list. Each valid token increases its size.

**Hint** — Compare 1 0 7 with 1 0 1.

- **✓** <code>3</code> — One, zero and one all pass the filter. Each is stored, bringing the size to three.
- <code>2</code> — The last token is now valid too.
- <code>1</code> — Both occurrences of one count, and zero counts too.
- <code>0</code> — Every token passes the filter.

#### classic-17-1-q5 · Order the code

Set up input before the answer list. Filter the numbers and print the list size.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::istringstream in(&quot;1 0 7&quot;);

Earlier explanation — std::istringstream in(&quot;1 0 7&quot;);
std::vector&lt;int&gt; answers;
int x;
while (in &gt;&gt; x)
  if (x == 0 || x == 1)
    answers.push_back(x);
std::cout &lt;&lt; answers.size();

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::istringstream in("1 0 7");
std::vector<int> answers;
int x;
while (in >> x)
  if (x == 0 || x == 1)
    answers.push_back(x);
std::cout << answers.size();
```

Two valid results remain after rejecting 7.

### Lesson 50 · Calculate the percentage

Compute a percentage only when the round has valid attempts.

Earlier description — Guard against an empty round

**Current example**

```cpp
std::vector<int> answers{1,0};
auto hits = std::count(
  answers.begin(), answers.end(), 1);
if (answers.empty())
  std::cout << "empty";
else std::cout <<
  100.0 * hits / answers.size();
```

**Walkthrough**

1. **Line 1** — The round contains one hit and one miss.  
   <code>answers = [1, 0]</code>
2. **Line 2** — Count occurrences of the value one.  
   <code>hits = 1</code>
3. **Line 4** — The vector contains two attempts, so division is safe.  
   <code>empty() → false</code>
4. **Line 7** — Multiply by 100.0 before dividing by two to preserve any fractional part.  
   <code>Output → 50</code>

#### classic-17-2-q1 · Predict the output

What appears on screen?


```cpp
std::vector<int> answers{1,0};
auto hits = std::count(
  answers.begin(), answers.end(), 1);
if (answers.empty())
  std::cout << "empty";
else std::cout <<
  100.0 * hits / answers.size();
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>100</code> · <code>50</code> · <code>0</code>

Earlier hint — Keep the vector from the previous stage.

**Hint** — Compute a percentage only when the round has valid attempts.

- <code>100</code> — Only one answer is a hit.
- **✓** <code>50</code> — One correct answer out of two gives 50 percent.
- <code>0</code> — One answer is correct.
- <code>2</code> — Two is the denominator. Convert the fraction to a percentage.

#### classic-17-2-q2 · Fill the blank

Complete the example to display 50.


```cpp
std::vector<int> answers{1,0};
auto hits = std::count(
  answers.begin(), answers.end(), 1);
if (answers.___())
  std::cout << "empty";
else std::cout <<
  100.0 * hits / answers.size();
```

Changed fields — answer choices, hint, explanation, per-option feedback.

Earlier choices — <code>empty</code> · <code>front</code> · <code>clear</code>

Earlier hint — Guard against an empty round

Earlier explanation — Keep the vector from the previous stage. Replace the size output with a count and a percentage. In this standalone test the first line supplies the vector. Multiply by 100.0 before division to preserve fractions.

**Hint** — The condition must be true exactly when there are no answers.

- **✓** <code>empty</code> — empty() is true only when the vector holds no answers. That branch skips the division.
- <code>front</code> — This reads an element and is unsafe on an empty vector.
- <code>clear</code> — Clearing removes all the answers and returns no value.
- <code>size</code> — A positive size would select the empty branch for a nonempty vector.

#### classic-17-2-q3 · Choose one answer

Why check for an empty round?


```cpp
std::vector<int> answers{1,0};
auto hits = std::count(
  answers.begin(), answers.end(), 1);
if (answers.empty())
  std::cout << "empty";
else std::cout <<
  100.0 * hits / answers.size();
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>Make hits larger</code> · <code>Avoid division by zero</code> · <code>Sort the answers</code>

Earlier hint — Guard against an empty round

No earlier code.

**Hint** — Compute a percentage only when the round has valid attempts.

- <code>Make hits larger</code> — The check leaves the hit count unchanged.
- **✓** <code>Avoid division by zero</code> — The denominator counts all valid attempts. Only divide when that count is positive.
- <code>Sort the answers</code> — Testing emptiness cannot rearrange elements.
- <code>Ignore all wrong answers</code> — Wrong answers are still valid attempts.

#### classic-17-2-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::vector<int> answers{1,1};
auto hits = std::count(
  answers.begin(), answers.end(), 1);
if (answers.empty())
  std::cout << "empty";
else std::cout <<
  100.0 * hits / answers.size();
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>50</code> · <code>0</code> · <code>100</code>

Earlier explanation — With {1,1} in place of {1,0}, the result is 100. The denominator counts all valid attempts. Only divide when that count is positive.

**Hint** — Compare {1,0} with {1,1}.

- <code>50</code> — Both answers now equal one.
- <code>0</code> — Both answers are hits.
- **✓** <code>100</code> — Both answers are hits. The percentage is 100 times two divided by two.
- <code>empty</code> — The vector contains two entries.

#### classic-17-2-q5 · Order the code

Count hits and check for an empty round before computing the percentage.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::vector&lt;int&gt; answers{1,0};

Earlier explanation — std::vector&lt;int&gt; answers{1,0};
auto hits = std::count(
  answers.begin(), answers.end(), 1);
if (answers.empty())
  std::cout &lt;&lt; &quot;empty&quot;;
else std::cout &lt;&lt;
  100.0 * hits / answers.size();

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::vector<int> answers{1,0};
auto hits = std::count(
  answers.begin(), answers.end(), 1);
if (answers.empty())
  std::cout << "empty";
else std::cout <<
  100.0 * hits / answers.size();
```

One correct answer out of two gives 50 percent.

### Lesson 51 · Report and test a round

Combine input, filtering and scoring, then test unusual rounds.

Earlier description — Combine input, scoring and output

**Current example**

```cpp
std::istringstream in("1 8 0 1 0");
std::vector<int> a;
int x;
while (in >> x)
  if (x == 0 || x == 1) a.push_back(x);
auto hits = std::count(a.begin(),a.end(),1);
if (a.empty()) std::cout << "empty";
else std::cout << 100.0*hits/a.size() << "%";
```

**Walkthrough**

1. **Line 1** — Start with the five tokens in the test round.  
   <code>Input → 1 8 0 1 0</code>
2. **Line 5** — Keep the first one. Skip eight because it is neither zero nor one.  
   <code>a = [1]</code>
3. **Line 5** — The remaining three tokens all pass the filter.  
   <code>a = [1, 0, 1, 0]</code>
4. **Line 6** — Two of the four accepted attempts are hits.  
   <code>hits = 2</code>
5. **Line 7** — The list contains data, so use the percentage branch.  
   <code>empty() → false</code>
6. **Line 8** — Two hits across four attempts make half the total. Append a percent sign to the number.  
   <code>Output → 50%</code>

#### classic-17-3-q1 · Predict the output

What appears on screen?


```cpp
std::istringstream in("1 8 0 1 0");
std::vector<int> a;
int x;
while (in >> x)
  if (x == 0 || x == 1) a.push_back(x);
auto hits = std::count(a.begin(),a.end(),1);
if (a.empty()) std::cout << "empty";
else std::cout << 100.0*hits/a.size() << "%";
```

Changed fields — answer choices, hint, per-option feedback.

Earlier choices — <code>50%</code> · <code>40%</code> · <code>empty</code>

Earlier hint — Run this complete round inside main using the four headers from stage one.

**Hint** — Combine input, filtering and scoring, then test unusual rounds.

- **✓** <code>50%</code> — Discard 8 first. Two hits across four attempts give 50%.
- <code>40%</code> — Including 8 would incorrectly count five attempts.
- <code>empty</code> — Four tokens pass the filter.
- <code>100%</code> — The two zeros are valid misses.

#### classic-17-3-q2 · Fill the blank

Complete the example to display 50%.


```cpp
std::istringstream in("1 8 0 1 0");
std::vector<int> a;
int x;
while (in >> x)
  if (x == 0 || x == 1) a.push_back(x);
auto hits = std::___(a.begin(),a.end(),1);
if (a.empty()) std::cout << "empty";
else std::cout << 100.0*hits/a.size() << "%";
```

Changed fields — answer choices, hint, explanation, per-option feedback.

Earlier choices — <code>sort</code> · <code>find</code> · <code>count</code>

Earlier hint — Combine input, scoring and output

Earlier explanation — Run this complete round inside main using the four headers from stage one. Then replace in &gt;&gt; x with std::cin &gt;&gt; x and enter a letter to end the round. Test all wrong, all correct and no valid answers. Finally save the report with ofstream and read it back.

**Hint** — Find how often the integer 1 appears in the range.

- <code>sort</code> — Sorting rearranges the data.
- <code>find</code> — Finding the first hit gives a position.
- **✓** <code>count</code> — std::count returns the number of elements equal to the final argument, 1.
- <code>count_if</code> — The last argument is a value, not a callable test.

#### classic-17-3-q3 · Choose one answer

What should the test 0 0 display?


```cpp
std::istringstream in("0 0");
std::vector<int> a;
int x;
while (in >> x)
  if (x == 0 || x == 1) a.push_back(x);
auto hits = std::count(a.begin(),a.end(),1);
if (a.empty()) std::cout << "empty";
else std::cout << 100.0*hits/a.size() << "%";
```

Changed fields — answer choices, hint, code, per-option feedback.

Earlier choices — <code>empty</code> · <code>100%</code> · <code>0%</code>

Earlier hint — Combine input, scoring and output

No earlier code.

**Hint** — Combine input, filtering and scoring, then test unusual rounds.

- <code>empty</code> — Both zeros pass the filter.
- <code>100%</code> — There are no hits.
- **✓** <code>0%</code> — Zero is a valid attempt. Only a round with no accepted tokens prints empty.
- <code>50%</code> — Neither attempt was correct.

#### classic-17-3-q4 · Predict the output

Trace the changed example. What appears now?


```cpp
std::istringstream in("8");
std::vector<int> a;
int x;
while (in >> x)
  if (x == 0 || x == 1) a.push_back(x);
auto hits = std::count(a.begin(),a.end(),1);
if (a.empty()) std::cout << "empty";
else std::cout << 100.0*hits/a.size() << "%";
```

Changed fields — answer choices, explanation, per-option feedback.

Earlier choices — <code>50%</code> · <code>40%</code> · <code>empty</code>

Earlier explanation — With 8 in place of 1 8 0 1 0, the result is empty. Zero is a valid attempt. Only a round with no accepted tokens prints empty.

**Hint** — Compare 1 8 0 1 0 with 8.

- <code>50%</code> — No token passes the filter.
- <code>40%</code> — The previous round’s tokens are absent.
- **✓** <code>empty</code> — The only token, 8, fails the filter. The empty check prints empty and avoids division by zero.
- <code>0%</code> — An empty round takes the separate branch before division.

#### classic-17-3-q5 · Order the code

Prepare the input, filter the answers and report the score safely.

Changed fields — prompt, hint, explanation.

Earlier prompt — Rebuild the example in its original order.

Earlier hint — Start with std::istringstream in(&quot;1 8 0 1 0&quot;);

Earlier explanation — std::istringstream in(&quot;1 8 0 1 0&quot;);
std::vector&lt;int&gt; a;
int x;
while (in &gt;&gt; x)
  if (x == 0 || x == 1) a.push_back(x);
auto hits = std::count(a.begin(),a.end(),1);
if (a.empty()) std::cout &lt;&lt; &quot;empty&quot;;
else std::cout &lt;&lt; 100.0*hits/a.size() &lt;&lt; &quot;%&quot;;

**Hint** — Find the declarations first. Check that each name exists before it is used.

**Correct sequence**

```cpp
std::istringstream in("1 8 0 1 0");
std::vector<int> a;
int x;
while (in >> x)
  if (x == 0 || x == 1) a.push_back(x);
auto hits = std::count(a.begin(),a.end(),1);
if (a.empty()) std::cout << "empty";
else std::cout << 100.0*hits/a.size() << "%";
```

Discard 8 first. Two hits across four attempts give 50%.

