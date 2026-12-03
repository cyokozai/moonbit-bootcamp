///| エントリポイント。native / js / wasm / wasm-gc どのターゲットでも同じコードが動く
fn main {
  println("== MoonBit playground ==")

  // --- 基本: ループ・関数 ---
  println("fib(20) = \{@lang.fib(20)}")
  println("sum_of_squares([1,2,3,4]) = \{[1, 2, 3, 4] |> @lang.sum_of_squares}")

  // --- クロージャ ---
  let next = @lang.make_counter()
  ignore(next())
  ignore(next())
  println("counter = \{next()}")

  // --- 構造体とメソッド ---
  let p = @lang.Point::{ x: 1, y: 2 }.add({ x: 10, y: 20 })
  println("point = \{p}")

  // --- 代数的データ型 + パターンマッチ（Go には無い部分） ---
  let e : @lang.Expr = Add(Num(1), Mul(Num(2), Neg(Num(3))))
  println("eval(\{e}) = \{@lang.eval(e)}")

  // --- トレイト（Go の interface に近いが、明示的に impl する） ---
  println(@lang.describe(@lang.Circle::{ r: 1.0 }))
  println(@lang.describe(@lang.Rect::{ w: 2.0, h: 3.0 }))

  // --- Option / エラー ---
  println("safe_div(10, 0) = \{@lang.safe_div(10, 0)}")
  match (try? @lang.div_or_raise(10, 0)) {
    Ok(v) => println("div_or_raise = \{v}")
    Err(_) => println("div_or_raise(10, 0) -> DivByZero を捕捉")
  }
}
