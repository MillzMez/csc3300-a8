require 'minitest/autorun'
require_relative 'interp'

class InterpTest < Minitest::Test
  def test_num
    assert_equal NumV.new(5), interp(NumC.new(5), {})
  end

  def test_str
    assert_equal StrV.new('hi'), interp(StrC.new('hi'), {})
  end

  def test_id_lookup
    assert_equal NumV.new(9), interp(IdC.new(:x), { x: NumV.new(9) })
  end

  def test_id_unbound
    assert_raises(RuntimeError) { interp(IdC.new(:y), {}) }
  end

  def test_plus
    assert_equal NumV.new(5), interp(BinopC.new(:+, NumC.new(2), NumC.new(3)), {})
  end

  def test_minus
    assert_equal(NumV.new(-1), interp(BinopC.new(:-, NumC.new(2), NumC.new(3)), {}))
  end

  def test_times
    assert_equal NumV.new(6), interp(BinopC.new(:*, NumC.new(2), NumC.new(3)), {})
  end

  def test_div
    assert_equal NumV.new(2), interp(BinopC.new(:/, NumC.new(6), NumC.new(3)), {})
  end

  def test_div_by_zero
    assert_raises(RuntimeError) { interp(BinopC.new(:/, NumC.new(6), NumC.new(0)), {}) }
  end

  def test_leq_true
    assert_equal BoolV.new(true), interp(BinopC.new(:<=, NumC.new(1), NumC.new(2)), {})
  end

  def test_leq_false
    assert_equal BoolV.new(false), interp(BinopC.new(:<=, NumC.new(2), NumC.new(1)), {})
  end

  def test_if_true_branch
    ast = IfC.new(BinopC.new(:<=, NumC.new(1), NumC.new(2)), NumC.new(1), NumC.new(2))
    assert_equal NumV.new(1), interp(ast, {})
  end

  def test_if_false_branch
    ast = IfC.new(BinopC.new(:<=, NumC.new(2), NumC.new(1)), NumC.new(1), NumC.new(2))
    assert_equal NumV.new(2), interp(ast, {})
  end

  def test_if_test_must_be_boolean
    assert_raises(RuntimeError) { interp(IfC.new(NumC.new(1), NumC.new(1), NumC.new(2)), {}) }
  end

  def test_nested
    # roughly {if {<= 1 2} {+ 3 4} {- 3 4}}
    ast = IfC.new(BinopC.new(:<=, NumC.new(1), NumC.new(2)),
                   BinopC.new(:+, NumC.new(3), NumC.new(4)),
                   BinopC.new(:-, NumC.new(3), NumC.new(4)))
    assert_equal NumV.new(7), interp(ast, {})
  end

  def test_id_inside_binop
    ast = BinopC.new(:+, IdC.new(:x), IdC.new(:y))
    assert_equal NumV.new(12), interp(ast, { x: NumV.new(5), y: NumV.new(7) })
  end

  def test_lambda
    ast = LamC.new([:x], IdC.new(:x))
    result = interp(ast, {})
    assert_instance_of ClosV, result
  end

  def test_function_call
    ast = AppC.new(LamC.new([:x], IdC.new(:x)), [NumC.new(5)])
    assert_equal NumV.new(5), interp(ast, {})
  end

  def test_call_non_function
    ast = AppC.new(NumC.new(5), [NumC.new(2)])
    assert_raises(RuntimeError) { interp(ast, {}) }
  end

  def test_function_adds_one #x-> x + 1
    ast = AppC.new(LamC.new([:x], BinopC.new(:+, IdC.new(:x), NumC.new(1))),
    [NumC.new(5)])
    assert_equal NumV.new(6), interp(ast, {})
  end

  def test_nested_function_call
    inner = LamC.new([:y], BinopC.new(:+, IdC.new(:y), NumC.new(1)))
    outer = LamC.new([:x], BinopC.new(:+, AppC.new(inner, [IdC.new(:x)]), NumC.new(2)))
    ast = AppC.new(outer, [NumC.new(5)]) 
    assert_equal NumV.new(8), interp(ast, {})
  end

  def test_strlen
    expr = AppC.new(IdC.new(:strlen), [StrC.new("hi")])
    assert_equal NumV.new(2), interp(expr, prim_env)
  end

  def test_strlen_empty
    expr = AppC.new(IdC.new(:strlen), [StrC.new("")])
    assert_equal NumV.new(0), interp(expr, prim_env)
  end

  def test_strlen_not_string
    expr = AppC.new(IdC.new(:strlen), [NumC.new(5)])
    assert_raises(RuntimeError) { interp(expr, prim_env) }
  end

  def test_local_adds_two_variables #roughly {local [x = 1] [y = 2] in {+ x y}}
    expr = LocalC.new([:x, :y],
      [NumC.new(1), NumC.new(2)],
      BinopC.new(:+, IdC.new(:x), IdC.new(:y))
    )

    assert_equal NumV.new(3), interp(expr, {})
  end

  def test_primitive_addition
    expr = AppC.new(IdC.new(:+), [NumC.new(3), NumC.new(4)])
    assert_equal NumV.new(7), interp(expr, prim_env)
  end

end
