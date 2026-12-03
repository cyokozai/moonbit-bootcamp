///| ブラウザ向けに公開する関数群。境界を越えるのは Int だけにしてABIを単純化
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

pub fn gcd(a : Int, b : Int) -> Int {
  if b == 0 {
    a
  } else {
    gcd(b, a % b)
  }
}

///| ベンチマーク用: limit 未満の素数の個数（エラトステネスの篩）
pub fn count_primes(limit : Int) -> Int {
  if limit < 2 {
    return 0
  }
  let sieve = Array::make(limit, true)
  sieve[0] = false
  sieve[1] = false
  let mut i = 2
  while i * i < limit {
    if sieve[i] {
      let mut j = i * i
      while j < limit {
        sieve[j] = false
        j += i
      }
    }
    i += 1
  }
  let mut count = 0
  for p in sieve {
    if p {
      count += 1
    }
  }
  count
}

test "webapi" {
  assert_eq(fib(10), 55)
  assert_eq(gcd(12, 18), 6)
  assert_eq(count_primes(100), 25)
}
