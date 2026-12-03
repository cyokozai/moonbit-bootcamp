///| Option: `T?` は `Option[T]` の糖衣（Go の (v, ok) パターンの代わり）
pub fn safe_div(a : Int, b : Int) -> Int? {
  if b == 0 {
    None
  } else {
    Some(a / b)
  }
}

///| エラー型の定義。関数シグネチャに `raise` を書くと、型でエラーが伝播する
pub suberror DivByZero

pub fn div_or_raise(a : Int, b : Int) -> Int raise DivByZero {
  if b == 0 {
    raise DivByZero
  }
  a / b
}

test "safe_div" {
  assert_eq(safe_div(10, 2), Some(5))
  assert_eq(safe_div(1, 0), None)
}

test "div_or_raise" {
  let r = try? div_or_raise(1, 0)
  assert_true(r is Err(_))
  assert_eq(div_or_raise(9, 3), 3)
}
