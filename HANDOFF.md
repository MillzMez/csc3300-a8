# Progress Log

Add an entry whenever you wrap up a work session, so everyone knows where
things stand, and so we have actual notes for the presentation later (the
"how much did you implement" + "did you use AI" sections).

Copy the template below for your entry.

---

## Gary Chiu — 12/9/2026, ~5 hours

### Implemented
-substring, equal?, error
-Added primitive type/argument validation to functions that did not have it yet.
-Added closure, local-shadowing, function-arity, local-arity, and primitive-error tests.

### Not implemented / known gaps
-

### Notes for the team
-

### AI tool use (for presentation)
- Tool(s) used: ChatGPT
- What it was good at: Finding test cases.
- What it was bad at:
- How much interaction did it take to get something working: One response, or two if it misunderstood.

---

## Emilio Meza — 12/6/2026, ~5 hours

### Implemented
- AST node types as plain Ruby Structs: NumC (number), StrC (string), IdC
  (variable ref), IfC (if/then/else)
- `interp(expr, env)` handling those 4 node types, plus basic math/comparison
  (+, -, *, /, <=) through a stand-in `BinopC` node
- environment is just a plain Hash (name -> value)
- 16 minitest test cases, all passing

### Not implemented / known gaps
- No LamC/AppC yet, so no functions or closures, and no real way to call
  anything the way DRMG normally does (env right now only ever gets filled in
  by hand in tests, not by evaluating an application)
- `BinopC` is a placeholder for primitive application -- once functions
  exist, math ops should probably get folded into AppC + a primitive
  environment instead of staying their own node. will need to talk through
  with whoever picks up functions
- no `local`, no string ops (substring/strlen), no equal?, no error primitive
- parser -- skipped entirely, per the handout's own suggestion that most
  host languages don't have anything like s-expressions
- a chunk of the 5 hours went to just getting oriented in Ruby (pattern
  matching with `case/in`, Struct, minitest) before writing the actual
  interpreter

### Notes for the team
- Ruby's pattern matching (`case expr in NumC(n:) ... end`) works
  automatically on Structs since Ruby 2.7+, no extra setup needed
- heads up: 0 is truthy in Ruby (only nil/false are falsy), so `if`'s test
  has to explicitly check the result is `true` or `false` rather than
  relying on Ruby's own truthiness -- that's a real gotcha if you're used
  to languages where 0 is falsy
- suggest doing LamC/AppC next -- natural next chunk, and unlocks writing
  actual programs instead of hand-built ASTs in test cases

### AI tool use (for presentation)
- Tool(s) used: Claude
- What it was good at: translating/ teaching me about Ruby, writing the test suite
  , catching the Ruby truthiness gotcha above, organizing/ giving me structure
- What it was bad at: n/a
- How much interaction did it take to get something working: lots of
  small follow-ups

## James Oden — 12/7/2026, ~5 hours

### Implemented
-I added LamC and AppC cases for the interpreter with closure handeling in the AppC case and a case for LocalC. 
-I also created a function of prim operators to use and created an interp_prim function to interp
+, -, *, /, <=, also adding PrimV and `prim_env.
-I also went through updating all the  interpreters to return NumV, BoolV, and StrV values rather than just 5, true, "hi"
-last I added tests for functions, closures, strlen, local, and primitive application.


### Not implemented / known gaps
-I haven't added a few DRMG primitives yet, like substring, equal?, and error
-Could add more tests for things like nested functions, closures, and local bindings
-Primitive operations don't have type checking yet, so invalid inputs can cause errors

### Notes for the team
-LocalC is handled directly in Ruby instead of being desugared into a lambda and function application like Racket
-BinopC handles direct math comparisons but you can do the same thing using PrimV in AppC. 
-The Prim ops I have implemented dont check types right now so we might get errors from invalid inputs

### AI tool use (for presentation)
- Tool(s) used: Claude
- What it was good at: It did a good job explaining ruby and closures in ruby to me as well as debug and help with tests.
- What it was bad at: It sometimes suggested bigger fixes than necessary when I asked it to help debug trying to change everything rather than just the 1 line that gave the error.
- How much interaction did it take to get something working: lots of small follow ups. 

---


---
