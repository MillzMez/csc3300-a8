require 'minitest/autorun'
require_relative 'interp'

class InterpTest < Minitest::Test
  def test_num
    assert_equal 5, interp(NumC.new(5), {})
  end

  def test_str
    assert_equal 'hi', interp(StrC.new('hi'), {})
  end

  def test_id_lookup
    assert_equal 9, interp(IdC.new(:x), { x: 9 })
  end

  def test_id_unbound
    assert_raises(RuntimeError) { interp(IdC.new(:y), {}) }
  end

  def test_plus
    assert_equal 5, interp(BinopC.new(:+, NumC.new(2), NumC.new(3)), {})
  end

  def test_minus
    assert_equal(-1, interp(BinopC.new(:-, NumC.new(2), NumC.new(3)), {}))
  end

  def test_times
    assert_equal 6, interp(BinopC.new(:*, NumC.new(2), NumC.new(3)), {})
  end

  def test_div
    assert_equal 2, interp(BinopC.new(:/, NumC.new(6), NumC.new(3)), {})
  end

  def test_div_by_zero
    assert_raises(RuntimeError) { interp(BinopC.new(:/, NumC.new(6), NumC.new(0)), {}) }
  end

  def test_leq_true
    assert_equal true, interp(BinopC.new(:<=, NumC.new(1), NumC.new(2)), {})
  end

  def test_leq_false
    assert_equal false, interp(BinopC.new(:<=, NumC.new(2), NumC.new(1)), {})
  end

  def test_if_true_branch
    ast = IfC.new(BinopC.new(:<=, NumC.new(1), NumC.new(2)), NumC.new(1), NumC.new(2))
    assert_equal 1, interp(ast, {})
  end

  def test_if_false_branch
    ast = IfC.new(BinopC.new(:<=, NumC.new(2), NumC.new(1)), NumC.new(1), NumC.new(2))
    assert_equal 2, interp(ast, {})
  end

  def test_if_test_must_be_boolean
    assert_raises(RuntimeError) { interp(IfC.new(NumC.new(1), NumC.new(1), NumC.new(2)), {}) }
  end

  def test_nested
    # roughly {if {<= 1 2} {+ 3 4} {- 3 4}}
    ast = IfC.new(BinopC.new(:<=, NumC.new(1), NumC.new(2)),
                   BinopC.new(:+, NumC.new(3), NumC.new(4)),
                   BinopC.new(:-, NumC.new(3), NumC.new(4)))
    assert_equal 7, interp(ast, {})
  end

  def test_id_inside_binop
    ast = BinopC.new(:+, IdC.new(:x), IdC.new(:y))
    assert_equal 12, interp(ast, { x: 5, y: 7 })
  end
end
