# Classic Campaign provenance

The course contains 11 units, 33 lessons and 165 interactions for introductory C++17. Initial units 1–6 retain the original PlayToCode beginner sequence. Units 7–10 add vectors, bounds checking, references, pointer basics, ownership, classes, access control, constructors, namespaces, enums, switch and a first virtual interface.

The extension is adapted from Exercism C++ concepts at revision bb4cfcce36a8164db830a675937f9cc9898048b9:
https://github.com/exercism/cpp/tree/bb4cfcce36a8164db830a675937f9cc9898048b9

The upstream MIT license and source concept snapshots are retained under assets/content/sources/exercism. New lessons contain per-lesson source paths. The mobile questions, hints and explanations are newly authored adaptations, not a claim that the upstream track supplies MCQ labels or endorses the app. The extension is reproducible using tools/expand_curriculum.py.

Scope is a complete introductory non-CS campaign, not all of the C++ standard. Advanced templates, concurrent programming, complex manual allocation and production systems programming are outside this introductory scope. Instructor content review remains separate from structural validation and automated tests.

## Standard input extension

The three `input-l*` lessons are original PlayToCode C++17 lessons covering formatted extraction, `getline`, whitespace and stream failure. They are not claimed to be supplied by Exercism. They are inserted after decisions so the input-validation examples can use `if`/`else`. The curriculum now contains 11 units, 33 lessons and 165 questions.
