# C++ Classic Campaign curriculum

This campaign introduces C++ to undergraduate learners who have little or no programming experience. It uses small, deterministic examples and everyday quantities before introducing control flow and collections. It is original instructional content intended for a guided practice app.

## Learning path

There are **17 units, 51 lessons, and 278 exercises**. Each lesson contains a concept list, an explanatory introduction, a worked code example, and five or more questions with a hint and an answer explanation. Lessons are ordered by prerequisite knowledge.

| Unit | Lesson | Learning outcome |
| --- | --- | --- |
| First Steps: Output and Types | Meet a C++ Program | Understand the entry point and follow statements in sequence. |
| First Steps: Output and Types | Printing Clearly | Combine text, numbers, spaces, and line breaks. |
| First Steps: Output and Types | Choosing Data Types | Distinguish whole numbers, decimal values, characters, and true/false values. |
| Variables and Calculations | Store and Update Values | Declare variables and trace assignment step by step. |
| Variables and Calculations | Arithmetic Rules | Use arithmetic operators and predict precedence and integer division. |
| Variables and Calculations | Make Values Change | Use compound assignments and keep independent variables straight. |
| Making Decisions | Compare and Combine | Build true/false expressions with comparisons and logical operators. |
| Making Decisions | Choose with if and else | Run a block conditionally and handle the alternative. |
| Making Decisions | Several Possible Paths | Use ordered else-if checks and distinguish them from separate if statements. |
| Read user input | Read numbers and words | Read numbers and individual words from the keyboard. |
| Read user input | Read a full line | Keep spaces when reading a full line of text. |
| Read user input | Check input before use | Detect an unsuccessful read and decide how to recover. |
| Repeating with Loops | Repeat with while | Trace a condition-controlled loop and understand how it stops. |
| Repeating with Loops | Count with for | Read the three parts of a for loop and avoid extra iterations. |
| Repeating with Loops | Build Totals and Stop Early | Accumulate values, use break, and reason about nested repetition. |
| Reusable Functions | Call a Function | Recognize function definitions, calls, and returned results. |
| Reusable Functions | Parameters and Arguments | Send input values to a function and trace local copies. |
| Reusable Functions | Return, void, and Scope | Distinguish returning from printing and keep local names in their scope. |
| Arrays and Strings | Store a List in an Array | Create a fixed-size array and access or update its elements. |
| Arrays and Strings | Visit Every Element | Combine arrays and loops to print, sum, and count selected values. |
| Arrays and Strings | Work with Text | Use std::string, concatenate text, and access characters. |
| Modern collections | Grow a vector | Add scores to a vector and read its size and first element. |
| Modern collections | Traverse safely | Visit every element and recognize invalid positions. |
| Modern collections | Choose the container | Choose a fixed array or a growing vector for a collection. |
| References and pointers | An alias for a value | Trace how two names can refer to the same integer. |
| References and pointers | Update through a function | Choose between a copy, a mutable reference and a read-only reference. |
| References and pointers | Addresses and ownership | Follow a pointer to a live object and identify who owns it. |
| Objects and constructors | Meet a class | Define a type and access a public member on an instance. |
| Objects and constructors | Protect the state | Keep data private and expose operations that preserve valid values. |
| Objects and constructors | Initialize an object | Initialize members and delegate to another constructor. |
| Organize and extend your code | Names and headers | Use headers, namespaces and scoped enumerations to identify a name. |
| Organize and extend your code | Choose with switch | Follow case labels, breaks and fallthrough in a switch. |
| Organize and extend your code | A shared interface | Predict which implementation runs through a base reference. |
| Records and lookup | Build a player record | Store a name and score together and retrieve one field. |
| Records and lookup | Visit a team | Sum the scores in a collection without copying each player. |
| Records and lookup | Find a score by name | Look up a player and check membership without creating a new entry. |
| Algorithms on collections | Sort the leaderboard | Sort a sequence and find its lowest and highest scores. |
| Algorithms on collections | Count passing scores | Use a lambda to count scores that meet a cutoff. |
| Algorithms on collections | Add a starting bonus | Combine a starting bonus with every score in a range. |
| Files and text streams | Save a score | Build a score message and choose how to save another round. |
| Files and text streams | Read saved lines | Count successful line reads, including a final line without a newline. |
| Files and text streams | Parse a record | Validate a name and a number before using them. |
| Errors and testing | Represent a missing score | Tell a missing score apart from a real score of zero. |
| Errors and testing | Catch a failed lookup | Handle an invalid index with a matching exception handler. |
| Errors and testing | Test the cutoff | Test a rule below, at and above its boundary. |
| Generic code and lifetime | Follow recursive calls | Trace a recursive sum until it reaches its base case. |
| Generic code and lifetime | Reuse a function for two types | Use one template to double both integers and decimal numbers. |
| Generic code and lifetime | Transfer ownership | Move a resource to another owner and check which pointer is empty. |
| Final project · Quiz tracker | Collect valid answers | Keep valid attempts and discard unexpected inputs. |
| Final project · Quiz tracker | Calculate the percentage | Compute a percentage only when the round has valid attempts. |
| Final project · Quiz tracker | Report and test a round | Combine input, filtering and scoring, then test unusual rounds. |

## Teaching approach

- Establish execution order, punctuation, and visible output before asking learners to trace changing state.
- Use whole-number counts, short words, and small loops so learners can work through every step by hand.
- Introduce one core idea at a time, then reuse earlier ideas in arithmetic, decisions, loops, functions, and collections.
- Make boundaries explicit: inclusive versus exclusive comparisons, zero iterations, the first matching branch, and the last valid index.
- Distinguish similar concepts directly: assignment versus equality, copying versus sharing, returning versus printing, and array indexes versus stored values.
- Include explanations of distractors when they expose a common misconception. Hints identify a next reasoning step rather than simply repeating the answer.
- Keep code ordering exercises constrained by the stated goal and dependencies; lines are distinct and each supplied order has one intended solution.

## Exercise formats

| Type | Count | Interaction and learning purpose |
| --- | ---: | --- |
| `choice` | 98 | Choose one statement or concept; check understanding and diagnose common mistakes. |
| `output` | 96 | Trace the provided code and choose its exact output. |
| `blank` | 36 | Choose the token or expression that replaces the single `___` placeholder. |
| `order` | 25 | Arrange supplied code lines to satisfy the explicit prompt. |
| `typed` | 17 | Type the missing code. The server hides the single key and trims submitted whitespace. |
| `blocks` | 6 | Fill slots with distinct pieces from a larger set. The key lists one index per slot. |

All answer indexes are zero-based. For choice, output, and blank questions, `answer` identifies the correct item in `options`. For ordering questions, `correctOrder` is a permutation of the indexes in `options`; it lists their intended display order. Ordering questions omit `answer`. Questions without a code snippet omit `code`.

## Code and output conventions

- Examples use a portable beginner subset of C++17 with `std::` qualification.
- Unless a question includes function definitions or a complete program, statements are assumed to be inside `main` with the necessary headers included.
- Output questions assume default stream formatting. Boolean values print as `1` and `0`; unless a snippet explicitly uses `std::boolalpha`.
- Output options contain real newline characters when the answer has multiple lines. A final trailing newline is ignored for the pedagogical comparison.
- `std::cout` never adds spaces automatically. Spaces shown in an output answer come from the code.
- Arithmetic examples avoid overflow and division by zero. Integer division examples use positive operands; fractional division uses a `double` operand.
- Array examples use fixed sizes and valid accesses. An out-of-bounds index is discussed as a mistake to avoid, never evaluated as if it produced a predictable value.
- String examples use ASCII text so the relationship between characters, byte length, and indexes stays straightforward. This is not a lesson in Unicode indexing.
- Increment and decrement appear as standalone statements or ordinary for-loop updates. Exercises avoid tricky evaluation-order behavior.
- A short pass-by-value example introduces `void` in its explanation before the dedicated lesson expands on it.

## Assessment boundaries

The campaign evaluates authored answers locally; it does not invoke a C++ compiler, execute learner-supplied code, or claim that a selected answer demonstrates general coding proficiency. Output questions have intentionally deterministic results. Code ordering tests the precise requested sequence rather than all possible equivalent programs.

The scope ends with short fixed arrays and strings. Input handling, pointers, references, dynamic allocation, classes, templates, recursion, file I/O, exceptions, and the standard algorithms library are deliberately left for later content. Learners should move to writing and running complete programs after completing the campaign.

## Content contract and validation

The source is `assets/content/classic.json`. Its root fields are `schemaVersion`, `id`, `title`, and `units`. The schema version is `1` and the campaign ID is `cpp-classic`. Unit, lesson, and question IDs are stable and globally unique within the file. Preserve IDs when correcting wording so saved progress remains associated with the same exercise.

## Checks

The campaign tests cover all 278 answer keys, incorrect alternatives, ordering permutations, four distinct choices and matching explanations. The app and server copies must remain identical. When editing a question, check its examples and hints alongside the answer and its distractors. A valid answer index alone cannot establish C++ correctness.

## Review

A missed question stays in the retry queue until corrected. Correctly answered questions return after 1, 3, 7, 14 and then 30 days. Early practice leaves the due date in place. Each round contains at most ten questions. Local practice uses the device calendar and connected practice uses UTC. Practice leaves first-attempt accuracy and lesson XP intact.
