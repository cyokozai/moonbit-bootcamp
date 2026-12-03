///| 構造体。フィールドはデフォルトで immutable（変更したいなら `mut x : Int`）
#derive(Show, Eq)
pub(all) struct Point {
  x : Int
  y : Int
}

///| メソッドは `Type::name(self, ...)` で定義（Go のレシーバに相当）
pub fn Point::add(self : Point, other : Point) -> Point {
  { x: self.x + other.x, y: self.y + other.y }
}

///| enum = 代数的データ型（Rust の enum と同等）
#derive(Show)
pub(all) enum Expr {
  Num(Int)
  Add(Expr, Expr)
  Mul(Expr, Expr)
  Neg(Expr)
}

///| match は網羅性チェックされる（ケース漏れはコンパイルエラー/警告）
pub fn eval(e : Expr) -> Int {
  match e {
    Num(n) => n
    Add(a, b) => eval(a) + eval(b)
    Mul(a, b) => eval(a) * eval(b)
    Neg(a) => -eval(a)
  }
}

///| トレイト。Go の interface と違い、実装は `impl` で明示する
pub(open) trait Shape {
  area(Self) -> Double
  name(Self) -> String
}

pub(all) struct Circle {
  r : Double
}

pub(all) struct Rect {
  w : Double
  h : Double
}

pub impl Shape for Circle with area(self) {
  3.141592653589793 * self.r * self.r
}

pub impl Shape for Circle with name(_self) {
  "circle"
}

pub impl Shape for Rect with area(self) {
  self.w * self.h
}

pub impl Shape for Rect with name(_self) {
  "rect"
}

///| トレイト境界付きジェネリクス（静的ディスパッチ）
pub fn[S : Shape] describe(s : S) -> String {
  "\{s.name()}: area = \{s.area()}"
}

test "point add" {
  let p : Point = { x: 1, y: 2 }
  assert_eq(p.add({ x: 3, y: 4 }), { x: 4, y: 6 })
}

test "eval" {
  inspect(eval(Add(Num(1), Mul(Num(2), Num(3)))), content="7")
}

test "shape" {
  inspect(describe(Rect::{ w: 2.0, h: 3.0 }), content="rect: area = 6")
}
