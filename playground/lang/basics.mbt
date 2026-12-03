///| ループと可変変数。Go の `for i := 0; i < n; i++` に相当
pub fn fib(n : Int) -> Int {
  let mut a = 0
  let mut b = 1
  for _ in 0..<n {
    let t = a + b
    a = b
    b = t
  }
  a
}

///| 高階関数。Array::map はジェネリクスで型推論される
pub fn sum_of_squares(xs : Array[Int]) -> Int {
  let mut sum = 0
  for x in xs.map(fn(x) { x * x }) {
    sum += x
  }
  sum
}

///| クロージャ。状態は Ref で持つ（Go のクロージャによる変数キャプチャと同じ発想）
pub fn make_counter() -> () -> Int {
  let n : Ref[Int] = { val: 0 }
  fn() {
    n.val += 1
    n.val
  }
}

///| ジェネリック関数（Go の func F[T any]() に相当、制約は T : Trait）
pub fn[T : Show] join_all(xs : Array[T], sep : String) -> String {
  let buf = StringBuilder::new()
  for i, x in xs {
    if i > 0 {
      buf.write_string(sep)
    }
    buf.write_string(x.to_string())
  }
  buf.to_string()
}

test "fib" {
  inspect(fib(10), content="55")
}

test "sum_of_squares" {
  assert_eq(sum_of_squares([1, 2, 3]), 14)
}

test "counter" {
  let c = make_counter()
  ignore(c())
  assert_eq(c(), 2)
}

test "join_all" {
  inspect(join_all([1, 2, 3], ", "), content="1, 2, 3")
}
