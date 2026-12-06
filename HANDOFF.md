# Progress Log

Add an entry whenever you wrap up a work session, so everyone knows where
things stand, and so we have actual notes for the presentation later (the
"how much did you implement" + "did you use AI" sections).

Copy the template below for your entry.

---

## [Name] — [date], ~X hours

### Implemented
-

### Not implemented / known gaps
-

### Notes for the team
-

### AI tool use (for presentation)
- Tool(s) used:
- What it was good at:
- What it was bad at:
- How much interaction did it take to get something working:

---

## Millz — 12/6/2026, ~5 hours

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
- What it was good at: scoping a reasonable 5-hour-sized chunk instead of
  overbuilding, writing the Struct-based AST + interp + full test suite
  quickly, catching the Ruby truthiness gotcha above
- What it was bad at: n/a yet, still early in the project
- How much interaction did it take to get something working: one main pass,
  a couple small follow-ups

---
