# CSC 3300 Assignment 8 -- Ruby
#
# Skipping the parser entirely (the handout explicitly says most hosts
# languages don't have anything like s-expressions and suggests doing
# this, or skipping it altogether) -- ASTs below are just built
# directly as Ruby objects. No LamC/AppC (functions/closures) yet 
# Primitive math/comparison ops are modeled with
# BinopC for now as a stand-in, since without AppC there's no way to
# "call" + the way DRMG normally does (as a value looked up in env and
# applied) -- if can add LamC/AppC will probably want to fold this
# into that instead of keeping it as its own node. Noted in HANDOFF.md.

#Primitive operations can be handled directly through BinopC now and
#looked up in the environment as PrimV values and called through AppC.

# AST node types -- plain Ruby Structs. Struct instances automatically
# support Ruby's pattern matching (both array- and hash-style), which
# is what `interp` below uses instead of a big if/elsif chain.
NumC = Struct.new(:n)              # a number
IdC = Struct.new(:name)            # a variable reference (name is a Symbol)
StrC = Struct.new(:s)              # a string
IfC = Struct.new(:test, :then_branch, :else_branch) # {if test then else}
BinopC = Struct.new(:op, :left, :right) # placeholder: {op left right}, op is :+, :-, :*, :/, or :<=
LamC = Struct.new(:params, :body) # a lambda function
AppC = Struct.new(:fun, :args) #a function application
#in racket local get desugared into a lambda and a function application
#but here So Racket doesn't need a separate LocalC case in interp. 
#But in Ruby we beed ti take the local expression and turn it into AST nodes for interp to handle.
LocalC = Struct.new(:names, :values, :body) 

#values returned by interp
NumV = Struct.new(:n) #number value
BoolV = Struct.new(:b) #boolean value
StrV = Struct.new(:s) #string value
ClosV = Struct.new(:params, :body, :env) #closure value
PrimV = Struct.new(:op)     #prim op value

#env with prim ops
def prim_env
  {
    :+ => PrimV.new(:+),
    :- => PrimV.new(:-),
    :* => PrimV.new(:*),
    :/ => PrimV.new(:/),
    :<= => PrimV.new(:<=),
    :strlen => PrimV.new(:strlen)
  }
end

#apply prim ops to args
def interp_prim(op, args)
  case op
  when :+
    NumV.new(args[0].n + args[1].n)
  when :-
    NumV.new(args[0].n - args[1].n)
  when :*
    NumV.new(args[0].n * args[1].n)
  when :/
    raise "DRMG division by zero" if args[1].n == 0
    NumV.new(args[0].n / args[1].n)
  when :<=
    BoolV.new(args[0].n <= args[1].n)
  when :strlen
    raise "DRMG strlen expected a string" unless args[0].is_a?(StrV)
    NumV.new(args[0].s.length)
  else
    raise "DRMG unknown primitive operation: #{op}"
  end
end

# interp(expr, env) -> whatever Ruby value `expr` evaluates to.
# env is a Hash mapping variable names (Symbols) to their values.
def interp(expr, env)
  case expr
  in NumC(n:)
    NumV.new(n)
  in StrC(s:)
    StrV.new(s)
  in IdC(name:)
    raise "DRMG unbound identifier: #{name}" unless env.key?(name)
    env[name]
  in IfC(test:, then_branch:, else_branch:)
    test_val = interp(test, env)
    raise "DRMG if test must be a boolean, got #{test_val.inspect}" unless test_val.is_a?(BoolV)
    test_val.b ? interp(then_branch, env) : interp(else_branch, env)
  in BinopC(op:, left:, right:)
    l = interp(left, env)
    r = interp(right, env)
    interp_prim(op, [l, r])
    
  in LamC(params:, body:) #creates a function value and saves param/body/env if lambda
    ClosV.new(params, body, env) 

  in AppC(fun:, args:)
    f = interp(fun, env) #evaluate the function

    if f.is_a?(ClosV) #save function param, body, and env
      raise "DRMG wrong number of arguments" unless f.params.length == args.length

      new_env = f.env.dup #copy the saved environment

      args.each_with_index do |arg, i|
        new_env[f.params[i]] = interp(arg, env) #assign arguments to parameters
      end
      interp(f.body, new_env) #interpret the function body

    elsif f.is_a?(PrimV)
      values = args.map{ |arg| interp(arg, env) } #gets the evaluated args
      interp_prim(f.op, values) #apply the prim op to the values

    else
      raise "DRMG expected a function or primitive operation"
    end
  
  in LocalC(names:, values:, body:)
    new_env = env.dup #copy current env

    values.each_with_index do |value, i| 
      new_env[names[i]] = interp(value, env)# add each parameter and argument
    end

    interp(body, new_env)

  else
    raise "DRMG invalid AST node: #{expr.inspect}"
  end

end

