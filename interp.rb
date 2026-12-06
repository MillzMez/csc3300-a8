# CSC 3300 Assignment 8 -- Ruby
#
# Skipping the parser entirely (the handout explicitly says most hosts
# languages don't have anything like s-expressions and suggests doing
# this, or skipping it altogether) -- ASTs below are just built
# directly as Ruby objects. No LamC/AppC (functions/closures) yet --
# that's a big enough chunk on its own that it makes sense to leave it
# for the next person. Primitive math/comparison ops are modeled with
# BinopC for now as a stand-in, since without AppC there's no way to
# "call" + the way DRMG normally does (as a value looked up in env and
# applied) -- whoever adds LamC/AppC will probably want to fold this
# into that instead of keeping it as its own node. Noted in HANDOFF.md.

# AST node types -- plain Ruby Structs. Struct instances automatically
# support Ruby's pattern matching (both array- and hash-style), which
# is what `interp` below uses instead of a big if/elsif chain.
NumC = Struct.new(:n)              # a number
IdC = Struct.new(:name)            # a variable reference (name is a Symbol)
StrC = Struct.new(:s)              # a string
IfC = Struct.new(:test, :then_branch, :else_branch) # {if test then else}
BinopC = Struct.new(:op, :left, :right) # placeholder: {op left right}, op is :+, :-, :*, :/, or :<=

# interp(expr, env) -> whatever Ruby value `expr` evaluates to.
# env is a Hash mapping variable names (Symbols) to their values.
def interp(expr, env)
  case expr
  in NumC(n:)
    n
  in StrC(s:)
    s
  in IdC(name:)
    raise "DRMG unbound identifier: #{name}" unless env.key?(name)
    env[name]
  in IfC(test:, then_branch:, else_branch:)
    test_val = interp(test, env)
    raise "DRMG if test must be a boolean, got #{test_val.inspect}" unless [true, false].include?(test_val)
    test_val ? interp(then_branch, env) : interp(else_branch, env)
  in BinopC(op:, left:, right:)
    l = interp(left, env)
    r = interp(right, env)
    case op
    when :+ then l + r
    when :- then l - r
    when :* then l * r
    when :/
      raise "DRMG division by zero" if r == 0
      l / r
    when :<= then l <= r
    else
      raise "DRMG unknown binop: #{op}"
    end
  else
    raise "DRMG invalid AST node: #{expr.inspect}"
  end
end
