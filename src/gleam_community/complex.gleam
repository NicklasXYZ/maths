//// <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.22/dist/katex.min.css" integrity="sha384-5TcZemv2l/9On385z///+d7MSYlvIEw9FuZTIdZ14vJLqWphw7e7ZPuOiCHJcFCP" crossorigin="anonymous">
//// <script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.22/dist/katex.min.js" integrity="sha384-cMkvdD8LoxVzGF/RPUKAcvmm49FQ0oxwDF3BGKtDXcEc+T1b2N+teh/OJfpU0jr6" crossorigin="anonymous"></script>
//// <script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.22/dist/contrib/auto-render.min.js" integrity="sha384-hCXGrW6PitJEwbkoStFjeJxv+fSOOQKOPbJxSfM6G5sWZjAyWhXiTIIAmQqnlLlh" crossorigin="anonymous"></script>
//// <script>
////   document.addEventListener("DOMContentLoaded", function() {
////     renderMathInElement(document.body, {
////       delimiters: [
////         {left: '$$', right: '$$', display: false},
////         {left: '$', right: '$', display: false},
////         {left: '\\(', right: '\\)', display: false},
////         {left: '\\[', right: '\\]', display: true}
////       ],
////       throwOnError : true
////     });
////   });
//// </script>
//// <style>
////   .katex { font-size: 1.10em; }
////   .katex-display {
////     overflow-x: auto;
////     overflow-y: hidden;
////     padding: 0.2em 0;
////   }
////   .katex-display > .katex { width: max-content; min-width: 100%; }
//// </style>
////
//// Functions for working with complex numbers.
////
//// A complex number is represented by a real component and an imaginary
//// component:
////
//// \\[
//// z = a + bi
//// \\]
////
//// where \\(a, b \in \mathbb{R}\\) and \\(i^2 = -1\\).
////
//// Some complex functions, such as logarithms and square roots, can have several
//// valid results for the same input. Unless otherwise specified, the library
//// returns one chosen result, called the principal value. For example, both 2
//// and -2 are square roots of 4, but [`square_root`](#square_root) returns 2.
////
//// Choosing one result this way can mean that a small change in the input causes
//// a sudden jump in the result. The lines in the complex plane where this happens
//// are called branch cuts. See each function's documentation for its behaviour on
//// these cuts.

import gleam/float
import gleam/int
import gleam/list
import gleam/order.{type Order, Eq, Gt, Lt}
import gleam/result
import gleam_community/maths

/// A complex number with real and imaginary components.
///
/// The value `Complex(3.0, 4.0)` represents \\(3 + 4i\\).
///
pub type Complex {
  Complex(real: Float, imaginary: Float)
}

/// Add two complex numbers:
///
/// \\[
/// (a + bi) + (c + di) = (a + c) + (b + d)i
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.add(complex.Complex(1.0, 2.0), complex.Complex(3.0, 4.0))
///   |> should.equal(complex.Complex(4.0, 6.0))
/// }
/// ```
///
/// </details>
///
pub fn add(a: Complex, b: Complex) -> Complex {
  Complex(a.real +. b.real, a.imaginary +. b.imaginary)
}

/// Subtract one complex number from another:
///
/// \\[
/// (a + bi) - (c + di) = (a - c) + (b - d)i
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.subtract(complex.Complex(5.0, 7.0), complex.Complex(2.0, 3.0))
///   |> should.equal(complex.Complex(3.0, 4.0))
/// }
/// ```
///
/// </details>
///
pub fn subtract(a: Complex, b: Complex) -> Complex {
  Complex(a.real -. b.real, a.imaginary -. b.imaginary)
}

/// Multiply two complex numbers:
///
/// \\[
/// (a + bi)(c + di) = (ac - bd) + (ad + bc)i
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.multiply(complex.Complex(1.0, 2.0), complex.Complex(3.0, 4.0))
///   |> should.equal(complex.Complex(-5.0, 10.0))
/// }
/// ```
///
/// </details>
///
pub fn multiply(a: Complex, b: Complex) -> Complex {
  Complex(
    a.real *. b.real -. a.imaginary *. b.imaginary,
    a.real *. b.imaginary +. a.imaginary *. b.real,
  )
}

/// Divide one complex number by another:
///
/// \\[
/// \begin{aligned}
/// \frac{a + bi}{c + di}
/// &= \frac{ac + bd}{c^2 + d^2} + \frac{bc - ad}{c^2 + d^2}i
/// \end{aligned}
/// \\]
///
/// This function follows the library's total division convention: if the
/// denominator is zero, the result is [`zero()`](#zero).
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.divide(complex.Complex(1.0, 2.0), complex.Complex(3.0, 4.0))
///   |> complex.is_close(complex.Complex(0.44, 0.08), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn divide(a: Complex, b: Complex) -> Complex {
  let denominator = b.real *. b.real +. b.imaginary *. b.imaginary

  case denominator == 0.0 {
    True -> zero()
    False ->
      Complex(
        { a.real *. b.real +. a.imaginary *. b.imaginary } /. denominator,
        { a.imaginary *. b.real -. a.real *. b.imaginary } /. denominator,
      )
  }
}

/// Return the absolute value \\(|z|\\):
///
/// \\[
/// |a + bi| = \sqrt{a^2 + b^2}
/// \\]
///
/// This is the distance from \\(z\\) to zero in the complex plane.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.absolute_value(complex.Complex(3.0, 4.0))
///   |> should.equal(5.0)
/// }
/// ```
///
/// </details>
///
pub fn absolute_value(z: Complex) -> Float {
  // This assertion is safe because a sum of squares is non-negative.
  let assert Ok(result) =
    float.square_root(z.real *. z.real +. z.imaginary *. z.imaginary)
  result
}

/// Return the principal argument of \\(z\\) in radians:
///
/// \\[
/// \arg(a + bi) = \operatorname{atan2}(b, a)
/// \\]
///
/// The result lies in the range \\(\[-\pi, \pi\]\\). The argument of zero is
/// returned as \\(0\\).
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
/// import gleam_community/maths
///
/// pub fn example() {
///   complex.argument(complex.Complex(0.0, 1.0))
///   |> should.equal(maths.pi() /. 2.0)
/// }
/// ```
///
/// </details>
///
pub fn argument(z: Complex) -> Float {
  maths.atan2(z.imaginary, z.real)
}

/// Convert a float to a complex number with no imaginary component:
///
/// \\[
/// x \mapsto x + 0i
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.from_float(2.0)
///   |> should.equal(complex.Complex(2.0, 0.0))
/// }
/// ```
///
/// </details>
///
pub fn from_float(real: Float) -> Complex {
  Complex(real, 0.0)
}

/// Create a complex number from polar coordinates:
///
/// \\[
/// r(\cos(\phi) + i\sin(\phi))
/// \\]
///
/// The value \\(r\\) is the distance from zero and \\(\phi\\) is the angle in radians.
/// This function is equivalent to calling
/// [`maths.polar_to_cartesian(r, phi)`](maths.html#polar_to_cartesian)
/// and constructing a complex value from the returned coordinates.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
/// import gleam_community/maths
///
/// pub fn example() {
///   complex.from_polar(1.0, maths.pi() /. 2.0)
///   |> complex.is_close(complex.imaginary_unit(), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn from_polar(r: Float, phi: Float) -> Complex {
  let #(real, imaginary) = maths.polar_to_cartesian(r, phi)

  Complex(real, imaginary)
}

/// Convert \\(z\\) to polar coordinates:
///
/// \\[
/// a + bi \mapsto (|a + bi|, \arg(a + bi))
/// \\]
///
/// The returned tuple is `#(r, phi)`, where \\(r\\) is the [absolute value](#absolute_value)
/// and \\(\phi\\) is the [principal argument](#argument) in radians. This function is
/// equivalent to calling
/// [`maths.cartesian_to_polar(z.real, z.imaginary)`](maths.html#cartesian_to_polar).
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
/// import gleam_community/maths
///
/// pub fn example() {
///   let #(r, phi) = complex.to_polar(complex.Complex(0.0, 1.0))
///   r
///   |> maths.is_close(1.0, 0.0, 0.0000001)
///   |> should.be_true()
///   phi
///   |> maths.is_close(maths.pi() /. 2.0, 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn to_polar(z: Complex) -> #(Float, Float) {
  maths.cartesian_to_polar(z.real, z.imaginary)
}

/// The complex exponential function:
///
/// \\[
/// e^{a + bi} = e^a(\cos(b) + i\sin(b))
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.exponential(complex.zero())
///   |> should.equal(complex.one())
/// }
/// ```
///
/// </details>
///
pub fn exponential(z: Complex) -> Complex {
  from_polar(maths.exponential(z.real), z.imaginary)
}

/// Return the reciprocal of \\(z\\):
///
/// \\[
/// \frac{1}{a + bi} = \frac{a}{a^2 + b^2} - \frac{b}{a^2 + b^2}i
/// \\]
///
/// This function follows the library's total division convention: the
/// reciprocal of zero is [`zero()`](#zero).
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.reciprocal(complex.Complex(2.0, 0.0))
///   |> should.equal(complex.Complex(0.5, 0.0))
/// }
/// ```
///
/// </details>
///
pub fn reciprocal(z: Complex) -> Complex {
  let divisor = z.real *. z.real +. z.imaginary *. z.imaginary

  case divisor == 0.0 {
    True -> zero()
    False -> Complex(z.real /. divisor, 0.0 -. z.imaginary /. divisor)
  }
}

/// Raise \\(z\\) to a complex exponent.
///
/// For non-zero \\(z\\), this function uses the
/// [principal logarithm](#natural_logarithm):
///
/// \\[
/// z^w = e^{w \operatorname{Log}(z)}
/// \\]
///
/// Complex powers are generally multi-valued. This function returns the
/// principal value for non-zero bases.
///
/// If \\(z = 0\\), the logarithm is not evaluated. Zero raised to a positive
/// real exponent returns [`Ok(zero())`](#zero). Zero raised to a zero, negative,
/// or non-real exponent is undefined and returns `Error(Nil)`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) =
///     complex.power(complex.Complex(2.0, 0.0), complex.Complex(3.0, 0.0))
///   result
///   |> complex.is_close(complex.Complex(8.0, 0.0), 0.0, 0.0000001)
///   |> should.be_true()
///
///   complex.power(complex.zero(), complex.zero())
///   |> should.be_error()
/// }
/// ```
///
/// </details>
///
pub fn power(z: Complex, exponent: Complex) -> Result(Complex, Nil) {
  case is_zero(z), is_zero_float(exponent.imaginary), exponent.real >. 0.0 {
    True, True, True -> Ok(zero())
    True, _, _ -> Error(Nil)
    False, _, _ -> {
      use log_z <- result.try(natural_logarithm(z))

      Ok(exponential(multiply(exponent, log_z)))
    }
  }
}

/// Raise \\(z\\) to a real-valued exponent.
///
/// For non-zero \\(z\\), this function uses the
/// [principal logarithm](#natural_logarithm):
///
/// \\[
/// z^p = e^{p \operatorname{Log}(z)}
/// \\]
///
/// Complex powers with non-integer exponents are generally multi-valued. This
/// function returns the principal value. This is equivalent to calling
/// [`power(z, from_float(exponent))`](#power).
///
/// If \\(z = 0\\), the logarithm is not evaluated. Positive exponents return
/// [`Ok(zero())`](#zero). Zero or negative exponents are undefined and return
/// `Error(Nil)`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) =
///     complex.power_with_real_exponent(complex.Complex(2.0, 0.0), 3.0)
///   result
///   |> complex.is_close(complex.Complex(8.0, 0.0), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn power_with_real_exponent(
  z: Complex,
  exponent: Float,
) -> Result(Complex, Nil) {
  power(z, from_float(exponent))
}

/// Return the \\(n\\)th roots of \\(z\\).
///
/// For positive \\(n\\) and non-zero \\(z = re^{i\phi}\\), the roots are:
///
/// \\[
/// \sqrt[n]{r}e^{i\frac{\phi + 2\pi k}{n}}
/// \quad \text{for} \quad k = 0, 1, \dots, n - 1
/// \\]
///
/// Positive \\(n\\) values return the \\(n\\) complex roots, except that the roots of
/// zero are returned as [`Ok([zero()])`](#zero). Zero or negative root degrees are
/// not supported and return `Error(Nil)`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok([first, second]) =
///     complex.nth_root(complex.Complex(4.0, 0.0), 2)
///   first
///   |> complex.is_close(complex.Complex(2.0, 0.0), 0.0, 0.0000001)
///   |> should.be_true()
///   second
///   |> complex.is_close(complex.Complex(-2.0, 0.0), 0.0, 0.0000001)
///   |> should.be_true()
///
///   complex.nth_root(complex.zero(), 3)
///   |> should.equal(Ok([complex.zero()]))
///
///   complex.nth_root(complex.one(), 0)
///   |> should.be_error()
/// }
/// ```
///
/// </details>
///
pub fn nth_root(z: Complex, n: Int) -> Result(List(Complex), Nil) {
  case n <= 0, is_zero(z) {
    True, _ -> Error(Nil)
    False, True -> Ok([zero()])
    False, False -> {
      let arg = argument(z)
      let r = absolute_value(z)
      // r and n are always positive -> root is defined
      let assert Ok(new_r) = maths.nth_root(r, n)

      Ok(
        int.range(0, n, [], list.prepend)
        |> list.reverse
        |> list.map(fn(k) {
          from_polar(
            new_r,
            { arg +. 2.0 *. int.to_float(k) *. maths.pi() } /. int.to_float(n),
          )
        }),
      )
    }
  }
}

/// Return the additive identity:
///
/// \\[
/// 0 + 0i
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.zero()
///   |> should.equal(complex.Complex(0.0, 0.0))
/// }
/// ```
///
/// </details>
///
pub fn zero() -> Complex {
  Complex(0.0, 0.0)
}

/// Return the multiplicative identity:
///
/// \\[
/// 1 + 0i
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.one()
///   |> should.equal(complex.Complex(1.0, 0.0))
/// }
/// ```
///
/// </details>
///
pub fn one() -> Complex {
  from_float(1.0)
}

/// Return the imaginary unit:
///
/// \\[
/// i = 0 + 1i
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.imaginary_unit()
///   |> should.equal(complex.Complex(0.0, 1.0))
/// }
/// ```
///
/// </details>
///
pub fn imaginary_unit() -> Complex {
  Complex(0.0, 1.0)
}

fn multiplicative_identity() -> Complex {
  one()
}

fn is_zero(z: Complex) -> Bool {
  is_zero_float(z.real) && is_zero_float(z.imaginary)
}

fn is_zero_float(x: Float) -> Bool {
  // Both signs of floating-point zero represent zero in these checks.
  x <=. 0.0 && x >=. 0.0
}

/// Calculate the sum of the elements in a list:
///
/// \\[
/// \sum_{i=1}^n z_i
/// \\]
///
/// The sum of an empty list is [`zero()`](#zero).
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   [complex.Complex(1.0, 2.0), complex.Complex(3.0, 4.0)]
///   |> complex.sum()
///   |> should.equal(complex.Complex(4.0, 6.0))
/// }
/// ```
///
/// </details>
///
pub fn sum(arr: List(Complex)) -> Complex {
  list.fold(arr, zero(), add)
}

/// Calculate the product of the elements in a list:
///
/// \\[
/// \prod_{i=1}^n z_i
/// \\]
///
/// The product of an empty list is [`one()`](#one).
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   [complex.Complex(1.0, 2.0), complex.Complex(3.0, 4.0)]
///   |> complex.product()
///   |> should.equal(complex.Complex(-5.0, 10.0))
/// }
/// ```
///
/// </details>
///
pub fn product(arr: List(Complex)) -> Complex {
  list.fold(arr, multiplicative_identity(), multiply)
}

/// Calculate the cumulative sum of the elements in a list:
///
/// \\[
/// v_j = \sum_{i=1}^j z_i \quad \forall j = 1,\dots,n
/// \\]
///
/// The value \\(v_j\\) is the \\(j\\)'th element in the returned list.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   [complex.Complex(1.0, 1.0), complex.Complex(2.0, 2.0)]
///   |> complex.cumulative_sum()
///   |> should.equal([complex.Complex(1.0, 1.0), complex.Complex(3.0, 3.0)])
/// }
/// ```
///
/// </details>
///
pub fn cumulative_sum(arr: List(Complex)) -> List(Complex) {
  list.scan(arr, zero(), add)
}

/// Calculate the cumulative product of the elements in a list:
///
/// \\[
/// v_j = \prod_{i=1}^j z_i \quad \forall j = 1,\dots,n
/// \\]
///
/// The value \\(v_j\\) is the \\(j\\)'th element in the returned list.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   [complex.Complex(1.0, 1.0), complex.Complex(2.0, 0.0)]
///   |> complex.cumulative_product()
///   |> should.equal([complex.Complex(1.0, 1.0), complex.Complex(2.0, 2.0)])
/// }
/// ```
///
/// </details>
///
pub fn cumulative_product(arr: List(Complex)) -> List(Complex) {
  list.scan(arr, multiplicative_identity(), multiply)
}

/// Return the absolute difference between two complex numbers:
///
/// \\[
/// |z_1 - z_2|
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.absolute_difference(complex.Complex(3.0, 4.0), complex.zero())
///   |> should.equal(5.0)
/// }
/// ```
///
/// </details>
///
pub fn absolute_difference(a: Complex, b: Complex) -> Float {
  absolute_value(subtract(a, b))
}

/// Calculate the arithmetic mean of the elements in a list:
///
/// \\[
/// \bar{z} = \frac{1}{n}\sum_{i=1}^n z_i
/// \\]
///
/// The real and imaginary parts are calculated separately using
/// [`maths.mean`](maths.html#mean).
/// This function returns an error for an empty list.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   [complex.Complex(1.0, 2.0), complex.Complex(3.0, 4.0)]
///   |> complex.mean()
///   |> should.equal(Ok(complex.Complex(2.0, 3.0)))
/// }
/// ```
///
/// </details>
///
pub fn mean(arr: List(Complex)) -> Result(Complex, Nil) {
  use real <- result.try(maths.mean(list.map(arr, fn(z) { z.real })))
  use imaginary <- result.try(maths.mean(list.map(arr, fn(z) { z.imaginary })))
  Ok(Complex(real, imaginary))
}

/// Determine if \\(x\\) is close to or equivalent to \\(y\\), based on supplied
/// relative \\(r_{tol}\\) and absolute \\(a_{tol}\\) tolerance values.
///
/// The equivalence is determined by:
///
/// \\[
/// |x - y| \leq a_{tol} + r_{tol}|y|
/// \\]
///
/// Negative tolerance values are invalid and return `False`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let value = complex.Complex(1.01, 2.0)
///   let reference = complex.Complex(1.0, 2.0)
///   complex.is_close(value, reference, 0.01, 0.01)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn is_close(x: Complex, y: Complex, rtol: Float, atol: Float) -> Bool {
  case rtol <. 0.0 || atol <. 0.0 {
    True -> False
    False -> {
      let x = absolute_difference(x, y)
      let y = atol +. rtol *. absolute_value(y)
      x <=. y
    }
  }
}

/// Determine if each complex value is close to its corresponding reference
/// value.
///
/// For each pair \\((x_i, y_i)\\), the equivalence is determined by:
///
/// \\[
/// |x_i - y_i| \leq a_{tol} + r_{tol}|y_i|
/// \\]
///
/// This function returns one boolean result for each pair in the input list.
/// Negative tolerance values make each comparison return `False`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   [
///     #(complex.Complex(1.01, 2.0), complex.Complex(1.0, 2.0)),
///     #(complex.Complex(3.0, 4.0), complex.Complex(3.0, 4.0)),
///   ]
///   |> complex.all_close(0.01, 0.01)
///   |> should.equal([True, True])
/// }
/// ```
///
/// </details>
///
pub fn all_close(
  arr: List(#(Complex, Complex)),
  rtol: Float,
  atol: Float,
) -> List(Bool) {
  list.map(arr, fn(tuple) { is_close(tuple.0, tuple.1, rtol, atol) })
}

/// The principal natural logarithm function:
///
/// \\[
/// \operatorname{Log}(z) = \ln(|z|) + i\arg(z)
/// \\]
///
/// The natural logarithm of zero is undefined and returns `Error(Nil)`.
///
/// This choice of principal value has a branch cut along the negative real
/// axis. On this cut, where the input's imaginary part is zero, the result's
/// imaginary part is either \\(\pi\\) or \\(-\pi\\), following [`argument`](#argument).
/// Using `0.0` or `-0.0` for the input's imaginary part can affect this choice,
/// depending on the target's [`atan2`](maths.html#atan2) behaviour.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.natural_logarithm(complex.Complex(1.0, 0.0))
///   |> should.equal(Ok(complex.zero()))
///
///   complex.natural_logarithm(complex.zero())
///   |> should.be_error()
/// }
/// ```
///
/// </details>
///
pub fn natural_logarithm(z: Complex) -> Result(Complex, Nil) {
  case is_zero(z) {
    True -> Error(Nil)
    False -> {
      let magnitude = absolute_value(z)
      let log_r = case magnitude >=. 0.5 && magnitude <=. 2.0 {
        True -> {
          let real = float.absolute_value(z.real)
          let imaginary = float.absolute_value(z.imaginary)
          let larger = float.max(real, imaginary)
          let smaller = float.min(real, imaginary)
          // log(|z|) = log1p(|z|^2 - 1) / 2. Factoring the difference
          // preserves the small term when |z| itself rounds to one, e.g.
          // z = 1 + 1e-8i. This range also keeps the increment away from -1.
          let increment =
            { larger -. 1.0 } *. { larger +. 1.0 } +. smaller *. smaller
          logarithm_one_plus(increment) /. 2.0
        }
        False -> {
          // Non-zero inputs within the supported arithmetic range have a
          // positive modulus. Away from one, log(modulus) is well-conditioned.
          let assert Ok(log_r) = maths.natural_logarithm(magnitude)
          log_r
        }
      }

      Ok(Complex(log_r, argument(z)))
    }
  }
}

/// Return the logarithm of \\(z\\) with the given complex base:
///
/// \\[
/// \log_b(z) = \frac{\operatorname{Log}(z)}{\operatorname{Log}(b)}
/// \\]
///
/// The logarithm is calculated using
/// [principal natural logarithms](#natural_logarithm). A zero input, zero base,
/// or base whose principal natural logarithm is zero returns `Error(Nil)`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) =
///     complex.logarithm(complex.Complex(8.0, 0.0), complex.Complex(2.0, 0.0))
///   result
///   |> complex.is_close(complex.Complex(3.0, 0.0), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn logarithm(z: Complex, base: Complex) -> Result(Complex, Nil) {
  use log_z <- result.try(natural_logarithm(z))
  use log_base <- result.try(natural_logarithm(base))

  case is_zero(log_base) {
    True -> Error(Nil)
    False -> Ok(divide(log_z, log_base))
  }
}

/// Return the principal base-10 logarithm of \\(z\\):
///
/// \\[
/// \log_{10}(z)
/// \\]
///
/// The base-10 logarithm of zero is undefined and returns `Error(Nil)`.
///
/// The branch cut lies on the negative real axis. See
/// [`natural_logarithm`](#natural_logarithm) for how `0.0` and `-0.0` in the
/// input's imaginary part can affect the choice of result.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.logarithm_10(complex.Complex(100.0, 0.0))
///   result
///   |> complex.is_close(complex.Complex(2.0, 0.0), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn logarithm_10(z: Complex) -> Result(Complex, Nil) {
  logarithm(z, from_float(10.0))
}

/// Return the principal square root of \\(z\\).
///
/// This function returns the square root with a non-negative real part.
///
/// This choice of principal value has a branch cut along the negative real
/// axis. On this cut, where the input's imaginary part is zero, the result's
/// imaginary part is positive. This choice is the same whether the input's
/// imaginary part is `0.0` or `-0.0`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.square_root(complex.Complex(-1.0, 0.0))
///   |> complex.is_close(complex.imaginary_unit(), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn square_root(z: Complex) -> Complex {
  case is_zero(z) {
    True -> zero()
    False -> {
      // Calculate the larger component without cancellation, then obtain the
      // smaller from 2 * real * imaginary = z.imaginary. Unlike exp(Log(z)/2),
      // this preserves small components beside the real-axis branch cut.
      let assert Ok(larger) =
        float.square_root(
          { absolute_value(z) +. float.absolute_value(z.real) } /. 2.0,
        )
      let smaller = z.imaginary /. { 2.0 *. larger }
      case z.real >=. 0.0, z.imaginary <. 0.0 {
        True, _ -> Complex(larger, smaller)
        False, True -> Complex(0.0 -. smaller, 0.0 -. larger)
        False, False -> Complex(smaller, larger)
      }
    }
  }
}

/// The sine function:
///
/// \\[
/// \sin(a + bi) = \sin(a)\cosh(b) + i\cos(a)\sinh(b)
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain \\(\mathbb{C}\\) as
/// input and returns a complex number in the codomain \\(\mathbb{C}\\). The range
/// is all complex numbers.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.sin(complex.zero())
///   |> should.equal(complex.zero())
/// }
/// ```
///
/// </details>
///
pub fn sin(z: Complex) -> Complex {
  Complex(
    maths.sin(z.real) *. maths.cosh(z.imaginary),
    maths.cos(z.real) *. maths.sinh(z.imaginary),
  )
}

/// The cosine function:
///
/// \\[
/// \cos(a + bi) = \cos(a)\cosh(b) - i\sin(a)\sinh(b)
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain \\(\mathbb{C}\\) as
/// input and returns a complex number in the codomain \\(\mathbb{C}\\). The range
/// is all complex numbers.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.cos(complex.zero())
///   |> should.equal(complex.one())
/// }
/// ```
///
/// </details>
///
pub fn cos(z: Complex) -> Complex {
  Complex(
    maths.cos(z.real) *. maths.cosh(z.imaginary),
    0.0 -. maths.sin(z.real) *. maths.sinh(z.imaginary),
  )
}

/// The tangent function:
///
/// \\[
/// \tan(z) = \frac{\sin(z)}{\cos(z)}
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain
/// \\(\mathbb{C} \setminus \\{\frac{\pi}{2} + k\pi \mid k \in \mathbb{Z}\\}\\)
/// as input and returns a complex number in the codomain \\(\mathbb{C}\\). The
/// range is \\(\mathbb{C} \setminus \\{-i, i\\}\\).
///
/// Tangent is calculated as \\(\sin(z) / \cos(z)\\). Values outside the domain,
/// where \\(\cos(z) = 0\\), are undefined and return `Error(Nil)`.
///
/// Floating-point values cannot represent the mathematical poles exactly. Values
/// constructed using [`maths.pi()`](maths.html#pi) are evaluated as nearby finite
/// inputs and only return an error if the computed denominator is exactly zero.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.tan(complex.zero())
///   result
///   |> should.equal(complex.zero())
/// }
/// ```
///
/// </details>
///
pub fn tan(z: Complex) -> Result(Complex, Nil) {
  // Reuse the same scalar values in sin(z) and cos(z).
  let cos_real = maths.cos(z.real)
  let cosh_imaginary = maths.cosh(z.imaginary)
  let sin_real = maths.sin(z.real)
  let sinh_imaginary = maths.sinh(z.imaginary)
  let denominator =
    Complex(cos_real *. cosh_imaginary, 0.0 -. sin_real *. sinh_imaginary)

  case is_zero(denominator) {
    True -> Error(Nil)
    False -> {
      let numerator =
        Complex(sin_real *. cosh_imaginary, cos_real *. sinh_imaginary)
      Ok(divide(numerator, denominator))
    }
  }
}

/// The principal inverse sine function:
///
/// \\[
/// \arcsin(z) = -i\operatorname{Log}(iz + \sqrt{1 - z^2})
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain \\(\mathbb{C}\\) as
/// input and returns the principal value in the codomain \\(\mathbb{C}\\). Its
/// principal values lie in the vertical strip
/// \\(-\frac{\pi}{2} \le \operatorname{Re}(y) \le \frac{\pi}{2}\\).
///
/// For finite inputs within the supported arithmetic range, the result is
/// `Ok`.
///
/// On the real-axis branch cuts, where the imaginary part is zero and the real
/// part has absolute value greater than one, the result's imaginary part has
/// the opposite sign to the input's real part. This choice is the same whether the
/// input's imaginary part is `0.0` or `-0.0`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.asin(complex.zero())
///   result
///   |> complex.is_close(complex.zero(), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn asin(z: Complex) -> Result(Complex, Nil) {
  // asin(z) = -i asinh(iz), without forming a cancelling logarithm argument.
  use rotated <- result.try(asinh(Complex(0.0 -. z.imaginary, z.real)))
  Ok(Complex(rotated.imaginary, 0.0 -. rotated.real))
}

/// The principal inverse cosine function:
///
/// \\[
/// \arccos(z) = \frac{\pi}{2} - \arcsin(z)
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain \\(\mathbb{C}\\) as
/// input and returns the principal value in the codomain \\(\mathbb{C}\\). Its
/// principal values lie in the vertical strip
/// \\(0 \le \operatorname{Re}(y) \le \pi\\).
///
/// For finite inputs within the supported arithmetic range, the result is
/// `Ok`.
///
/// On the real-axis branch cuts, where the imaginary part is zero and the real
/// part has absolute value greater than one, the result's imaginary part has
/// the same sign as the input's real part. This choice is the same whether the
/// input's imaginary part is `0.0` or `-0.0`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.acos(complex.one())
///   result
///   |> complex.is_close(complex.zero(), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn acos(z: Complex) -> Result(Complex, Nil) {
  // Half-angle identities avoid the loss of a small result in pi/2 - asin(z).
  let minus_root = square_root(Complex(1.0 -. z.real, 0.0 -. z.imaginary))
  let plus_root = square_root(Complex(1.0 +. z.real, z.imaginary))
  Ok(Complex(
    2.0 *. maths.atan2(minus_root.real, plus_root.real),
    maths.asinh(
      minus_root.imaginary
      *. plus_root.real
      -. minus_root.real
      *. plus_root.imaginary,
    ),
  ))
}

/// The principal inverse tangent function:
///
/// \\[
/// \begin{aligned}
/// \arctan(z)
/// &= -\frac{i}{2}\left(\operatorname{Log}(1 + iz) - \operatorname{Log}(1 - iz)\right)
/// \end{aligned}
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain
/// \\(\mathbb{C} \setminus \\{-i, i\\}\\) as input and returns the principal value
/// in the codomain \\(\mathbb{C}\\). Its principal values lie in the vertical
/// strip \\(-\frac{\pi}{2} \le \operatorname{Re}(y) \le \frac{\pi}{2}\\).
///
/// This function returns `Error(Nil)` when either value inside the principal
/// logarithms is zero, which occurs at \\(z = -i\\) and \\(z = i\\).
///
/// On the imaginary-axis branch cuts, where the real part is zero and the
/// imaginary part has absolute value greater than one, the result's real part
/// has the same sign as the input's imaginary part. This choice is the same whether
/// the input's real part is `0.0` or `-0.0`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.atan(complex.zero())
///   result
///   |> complex.is_close(complex.zero(), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn atan(z: Complex) -> Result(Complex, Nil) {
  use rotated <- result.try(atanh(Complex(0.0 -. z.imaginary, z.real)))
  Ok(Complex(rotated.imaginary, 0.0 -. rotated.real))
}

/// The hyperbolic sine function:
///
/// \\[
/// \sinh(a + bi) = \sinh(a)\cos(b) + i\cosh(a)\sin(b)
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain \\(\mathbb{C}\\) as
/// input and returns a complex number in the codomain \\(\mathbb{C}\\). The range
/// is all complex numbers.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.sinh(complex.zero())
///   |> should.equal(complex.zero())
/// }
/// ```
///
/// </details>
///
pub fn sinh(z: Complex) -> Complex {
  Complex(
    maths.sinh(z.real) *. maths.cos(z.imaginary),
    maths.cosh(z.real) *. maths.sin(z.imaginary),
  )
}

/// The hyperbolic cosine function:
///
/// \\[
/// \cosh(a + bi) = \cosh(a)\cos(b) + i\sinh(a)\sin(b)
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain \\(\mathbb{C}\\) as
/// input and returns a complex number in the codomain \\(\mathbb{C}\\). The range
/// is all complex numbers.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.cosh(complex.zero())
///   |> should.equal(complex.one())
/// }
/// ```
///
/// </details>
///
pub fn cosh(z: Complex) -> Complex {
  Complex(
    maths.cosh(z.real) *. maths.cos(z.imaginary),
    maths.sinh(z.real) *. maths.sin(z.imaginary),
  )
}

/// The hyperbolic tangent function:
///
/// \\[
/// \tanh(z) = \frac{\sinh(z)}{\cosh(z)}
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain
/// \\(\mathbb{C} \setminus \\{i(\frac{\pi}{2} + k\pi) \mid k \in \mathbb{Z}\\}\\)
/// as input and returns a complex number in the codomain \\(\mathbb{C}\\). The
/// range is \\(\mathbb{C} \setminus \\{-1, 1\\}\\).
///
/// Hyperbolic tangent is calculated as \\(\sinh(z) / \cosh(z)\\). Values outside
/// the domain, where \\(\cosh(z) = 0\\), are undefined and return `Error(Nil)`.
///
/// Floating-point values cannot represent the mathematical poles exactly. Values
/// constructed using [`maths.pi()`](maths.html#pi) are evaluated as nearby finite
/// inputs and only return an error if the computed denominator is exactly zero.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.tanh(complex.zero())
///   result
///   |> should.equal(complex.zero())
/// }
/// ```
///
/// </details>
///
pub fn tanh(z: Complex) -> Result(Complex, Nil) {
  // Reuse the same scalar values in sinh(z) and cosh(z).
  let cosh_real = maths.cosh(z.real)
  let cos_imaginary = maths.cos(z.imaginary)
  let sinh_real = maths.sinh(z.real)
  let sin_imaginary = maths.sin(z.imaginary)
  let denominator =
    Complex(cosh_real *. cos_imaginary, sinh_real *. sin_imaginary)

  case is_zero(denominator) {
    True -> Error(Nil)
    False -> {
      let numerator =
        Complex(sinh_real *. cos_imaginary, cosh_real *. sin_imaginary)
      Ok(divide(numerator, denominator))
    }
  }
}

/// The principal inverse hyperbolic sine function:
///
/// \\[
/// \operatorname{asinh}(z) = \operatorname{Log}(z + \sqrt{z^2 + 1})
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain \\(\mathbb{C}\\) as
/// input and returns the principal value in the codomain \\(\mathbb{C}\\). Its
/// principal values lie in the horizontal strip
/// \\(-\frac{\pi}{2} \le \operatorname{Im}(y) \le \frac{\pi}{2}\\).
///
/// For finite inputs within the supported arithmetic range, the result is
/// `Ok`.
///
/// On the imaginary-axis branch cuts, where the real part is zero and the
/// imaginary part has absolute value greater than one, the result's real part
/// has the same sign as the input's imaginary part. This choice is the same whether
/// the input's real part is `0.0` or `-0.0`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.asinh(complex.zero())
///   result
///   |> complex.is_close(complex.zero(), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn asinh(z: Complex) -> Result(Complex, Nil) {
  // For a = sqrt(1 - iz), b = sqrt(1 + iz), the products below give
  // sinh(Re(asinh(z))) and the real component needed for its argument.
  // Their terms have reinforcing signs, avoiding z + sqrt(z*z + 1).
  let minus_root = square_root(Complex(1.0 +. z.imaginary, 0.0 -. z.real))
  let plus_root = square_root(Complex(1.0 -. z.imaginary, z.real))
  Ok(Complex(
    maths.asinh(
      minus_root.real
      *. plus_root.imaginary
      -. minus_root.imaginary
      *. plus_root.real,
    ),
    maths.atan2(
      z.imaginary,
      minus_root.real
        *. plus_root.real
        -. minus_root.imaginary
        *. plus_root.imaginary,
    ),
  ))
}

/// The principal inverse hyperbolic cosine function:
///
/// \\[
/// \operatorname{acosh}(z) = \operatorname{Log}(z + \sqrt{z + 1}\sqrt{z - 1})
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain \\(\mathbb{C}\\) as
/// input and returns the principal value in the codomain \\(\mathbb{C}\\). Its
/// principal values satisfy \\(\operatorname{Re}(y) \ge 0\\) and
/// \\(-\pi < \operatorname{Im}(y) \le \pi\\).
///
/// For finite inputs within the supported arithmetic range, the result is
/// `Ok`.
///
/// On the real-axis branch cut, where the imaginary part is zero and the real
/// part is less than one, the result's imaginary part is non-negative. This
/// choice is the same whether the input's imaginary part is `0.0` or `-0.0`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.acosh(complex.one())
///   result
///   |> complex.is_close(complex.zero(), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn acosh(z: Complex) -> Result(Complex, Nil) {
  // Half-angle identities preserve small values near the branch point at 1.
  let minus_root = square_root(Complex(z.real -. 1.0, z.imaginary))
  let plus_root = square_root(Complex(z.real +. 1.0, z.imaginary))
  Ok(Complex(
    maths.asinh(
      minus_root.real
      *. plus_root.real
      +. minus_root.imaginary
      *. plus_root.imaginary,
    ),
    2.0 *. maths.atan2(minus_root.imaginary, plus_root.real),
  ))
}

/// The principal inverse hyperbolic tangent function:
///
/// \\[
/// \begin{aligned}
/// \operatorname{atanh}(z)
/// &= \frac{1}{2}\left(\operatorname{Log}(1 + z) - \operatorname{Log}(1 - z)\right)
/// \end{aligned}
/// \\]
///
/// The function takes a complex number \\(z\\) in its domain
/// \\(\mathbb{C} \setminus \\{-1, 1\\}\\) as input and returns the principal value
/// in the codomain \\(\mathbb{C}\\). Its principal values lie in the horizontal
/// strip \\(-\frac{\pi}{2} \le \operatorname{Im}(y) \le \frac{\pi}{2}\\).
///
/// This function returns `Error(Nil)` when either value inside the principal
/// logarithms is zero, which occurs at \\(z = -1\\) and \\(z = 1\\).
///
/// On the real-axis branch cuts, where the imaginary part is zero and the real
/// part has absolute value greater than one, the result's imaginary part has
/// the opposite sign to the input's real part. This choice is the same whether the
/// input's imaginary part is `0.0` or `-0.0`.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   let assert Ok(result) = complex.atanh(complex.zero())
///   result
///   |> complex.is_close(complex.zero(), 0.0, 0.0000001)
///   |> should.be_true()
/// }
/// ```
///
/// </details>
///
pub fn atanh(z: Complex) -> Result(Complex, Nil) {
  let x = float.absolute_value(z.real)
  let real_input = is_zero_float(z.imaginary)
  case x == 1.0 && real_input {
    True -> Error(Nil)
    False -> {
      // The squared modulus ratio is 1 + 4|x| / ((1-|x|)^2 + y^2).
      // Using its positive increment avoids both cancellation at small x and
      // a logarithm argument rounded to zero near x = -1.
      let distance = 1.0 -. x
      let denominator = distance *. distance +. z.imaginary *. z.imaginary
      let magnitude = logarithm_one_plus(4.0 *. x /. denominator) /. 4.0
      let real = case z.real <. 0.0 {
        True -> 0.0 -. magnitude
        False -> magnitude
      }
      let imaginary = case real_input, x >. 1.0 {
        True, True ->
          case z.real >. 0.0 {
            True -> 0.0 -. maths.pi() /. 2.0
            False -> maths.pi() /. 2.0
          }
        True, False -> 0.0
        False, _ ->
          maths.atan2(
            2.0 *. z.imaginary,
            { 1.0 -. z.real } *. { 1.0 +. z.real } -. z.imaginary *. z.imaginary,
          )
          /. 2.0
      }
      Ok(Complex(real, imaginary))
    }
  }
}

// The callers pass x > -1, with negative increments bounded away from -1.
fn logarithm_one_plus(x: Float) -> Float {
  let assert Ok(logarithm) = maths.natural_logarithm_one_plus(x)
  logarithm
}

/// Compare two complex numbers by their real components.
///
/// This function only compares the real components and does not define a
/// mathematical ordering of complex numbers.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleam/order
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.compare_real(complex.Complex(1.0, 10.0), complex.Complex(2.0, 0.0))
///   |> should.equal(order.Lt)
/// }
/// ```
///
/// </details>
///
pub fn compare_real(a: Complex, b: Complex) -> Order {
  compare_float(a.real, b.real)
}

/// Compare two complex numbers by their imaginary components.
///
/// This function only compares the imaginary components and does not define a
/// mathematical ordering of complex numbers.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleam/order
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.compare_imaginary(complex.Complex(10.0, 1.0), complex.Complex(0.0, 2.0))
///   |> should.equal(order.Lt)
/// }
/// ```
///
/// </details>
///
pub fn compare_imaginary(a: Complex, b: Complex) -> Order {
  compare_float(a.imaginary, b.imaginary)
}

fn compare_float(a: Float, b: Float) -> Order {
  // Numeric comparisons consider 0.0 and -0.0 equal on both targets.
  case a <. b, a >. b {
    True, _ -> Lt
    _, True -> Gt
    _, _ -> Eq
  }
}

/// Return the complex conjugate of \\(z\\):
///
/// \\[
/// \overline{a + bi} = a - bi
/// \\]
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.conjugate(complex.Complex(1.0, 2.0))
///   |> should.equal(complex.Complex(1.0, -2.0))
/// }
/// ```
///
/// </details>
///
pub fn conjugate(z: Complex) -> Complex {
  Complex(z.real, 0.0 -. z.imaginary)
}

/// Convert \\(z\\) to a string.
///
/// The output is formatted as `"a"`, `"a + bi"`, or `"a - bi"` depending on the
/// sign of the imaginary component.
///
/// <details>
/// <summary>Examples</summary>
///
/// ```gleam
/// import gleeunit/should
/// import gleam_community/complex
///
/// pub fn example() {
///   complex.to_string(complex.Complex(1.0, -2.0))
///   |> should.equal("1.0 - 2.0i")
/// }
/// ```
///
/// </details>
///
pub fn to_string(z: Complex) -> String {
  float.to_string(z.real)
  <> case compare_float(z.imaginary, 0.0) {
    Eq -> ""
    Gt -> " + " <> float.to_string(z.imaginary) <> "i"
    Lt -> " - " <> float.to_string(0.0 -. z.imaginary) <> "i"
  }
}
