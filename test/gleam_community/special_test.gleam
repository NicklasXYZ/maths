import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam_community/maths
import gleeunit/should

pub fn float_beta_function_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Invalid input gives an error
  maths.beta(-0.5, 0.5)
  |> should.be_error()

  maths.beta(0.5, -0.5)
  |> should.be_error()

  maths.beta(0.0, 1.0)
  |> should.be_error()

  maths.beta(1.0, 0.0)
  |> should.be_error()

  maths.beta(-1.0, 2.0)
  |> should.be_error()

  // Should be equal to pi since B(1/2, 1/2) = Gamma(1/2)^2 / Gamma(1)
  maths.beta(0.5, 0.5)
  |> result.unwrap(-999.0)
  |> maths.is_close(3.1415926535897927, 0.0, tol)
  |> should.be_true()

  maths.beta(-0.5, 1.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(-2.0, 0.0, tol)
  |> should.be_true()

  // Should be equal to 4! * 4! / 9! = 1/630
  maths.beta(5.0, 5.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(0.0015873015873015873, 0.0, tol)
  |> should.be_true()
}

pub fn float_beta_function_identity_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // The beta function is symmetric
  let assert Ok(beta_xy) = maths.beta(2.5, 4.0)
  let assert Ok(beta_yx) = maths.beta(4.0, 2.5)
  beta_xy
  |> maths.is_close(beta_yx, tol, 0.0)
  |> should.be_true()

  // The beta function agrees with the gamma-function identity
  let assert Ok(gamma_x) = maths.gamma(2.5)
  let assert Ok(gamma_y) = maths.gamma(4.0)
  let assert Ok(gamma_sum) = maths.gamma(6.5)
  beta_xy
  |> maths.is_close(gamma_x *. gamma_y /. gamma_sum, tol, 0.0)
  |> should.be_true()

  // Try with larger inputs where the result is still finite
  // B(100, 120) = 99! * 119! / 219!, approximately 5.0115191541092e-67
  // Calculating the numerator and denominator directly would overflow
  let assert Ok(beta_scale) = float.power(10.0, -67.0)
  maths.beta(100.0, 120.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(5.011519154109174 *. beta_scale, tol, 0.0)
  |> should.be_true()
}

pub fn float_error_function_test() {
  let assert Ok(tol) = float.power(10.0, -6.0)

  // Valid input returns a result
  maths.erf(-0.5)
  |> maths.is_close(-0.5204998778130465, 0.0, tol)
  |> should.be_true()

  maths.erf(0.5)
  |> maths.is_close(0.5204998778130465, 0.0, tol)
  |> should.be_true()
  // For x close to zero, erf(x) is approximately 2x/sqrt(pi)
  // Check using a relative tolerance so that a result of zero does not pass
  maths.erf(1.0e-12)
  |> maths.is_close(1.1283791670955126e-12, 1.0e-12, 0.0)
  |> should.be_true()

  maths.erf(1.0)
  |> maths.is_close(0.8427007929497148, 0.0, tol)
  |> should.be_true()

  maths.erf(2.0)
  |> maths.is_close(0.9953222650189527, 0.0, tol)
  |> should.be_true()

  maths.erf(10.0)
  |> maths.is_close(1.0, 0.0, tol)
  |> should.be_true()
}

pub fn float_complementary_error_function_test() {
  let assert Ok(tol) = float.power(10.0, -6.0)

  maths.erfc(-2.0)
  |> maths.is_close(1.9953222650189528, 0.0, tol)
  |> should.be_true()

  maths.erfc(-0.5)
  |> maths.is_close(1.5204998778130465, 0.0, tol)
  |> should.be_true()

  maths.erfc(0.0)
  |> should.equal(1.0)

  maths.erfc(0.5)
  |> maths.is_close(0.4795001221869535, 0.0, tol)
  |> should.be_true()

  maths.erfc(1.0)
  |> maths.is_close(0.15729920705028513, 0.0, tol)
  |> should.be_true()

  maths.erfc(2.0)
  |> maths.is_close(0.004677734981047265, 0.0, tol)
  |> should.be_true()

  // Expected value from Python's math.erfc(10.0)
  // Allow 5% relative error as documented for large inputs
  // Use zero absolute tolerance so that a result of zero does not pass
  let assert Ok(erfc_tail_scale) = float.power(10.0, -45.0)
  maths.erfc(10.0)
  |> maths.is_close(2.088487583762545 *. erfc_tail_scale, 0.05, 0.0)
  |> should.be_true()

  maths.erf(1.0) +. maths.erfc(1.0)
  |> maths.is_close(1.0, 0.0, tol)
  |> should.be_true()
}

pub fn float_error_function_identity_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  [0.0, 0.5, 1.0, 2.0, 4.0]
  |> list.map(fn(x) {
    let erf_x = maths.erf(x)
    let erfc_x = maths.erfc(x)

    // The error function is odd
    maths.erf(-1.0 *. x)
    |> maths.is_close(-1.0 *. erf_x, 0.0, tol)
    |> should.be_true()

    // The complementary error function satisfies erfc(-x) = 2 - erfc(x)
    maths.erfc(-1.0 *. x)
    |> maths.is_close(2.0 -. erfc_x, 0.0, tol)
    |> should.be_true()

    // The two error functions sum to 1
    erf_x +. erfc_x
    |> maths.is_close(1.0, 0.0, tol)
    |> should.be_true()
  })
}

pub fn float_log_gamma_function_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Invalid input gives an error
  maths.log_gamma(-3.0)
  |> should.be_error()

  maths.log_gamma(-2.0)
  |> should.be_error()

  maths.log_gamma(-1.0)
  |> should.be_error()

  maths.log_gamma(0.0)
  |> should.be_error()

  // Valid input returns the logarithm of the absolute gamma value
  // Should be equal to ln(2 sqrt(pi)) since Gamma(-1/2) = -2 sqrt(pi)
  maths.log_gamma(-0.5)
  |> result.unwrap(-999.0)
  |> maths.is_close(1.265512123484645, 0.0, tol)
  |> should.be_true()

  // Should be equal to ln(pi)/2 since Gamma(1/2) = sqrt(pi)
  maths.log_gamma(0.5)
  |> result.unwrap(-999.0)
  |> maths.is_close(0.5723649429247004, 0.0, tol)
  |> should.be_true()

  maths.log_gamma(1.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(0.0, 0.0, tol)
  |> should.be_true()

  maths.log_gamma(2.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(0.0, 0.0, tol)
  |> should.be_true()

  maths.log_gamma(10.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(12.801827480081467, 0.0, tol)
  |> should.be_true()

  // Try with Gamma(171) = 170!, which is close to the largest finite Float
  // The expected logarithm is ln(170!)
  maths.log_gamma(171.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(706.5730622457874, 0.0, tol)
  |> should.be_true()
}

pub fn float_gamma_log_gamma_identity_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  [-2.5, -1.5, -0.5, 0.5, 1.5, 5.0, 10.0]
  |> list.map(fn(x) {
    let assert Ok(gamma_value) = maths.gamma(x)
    let assert Ok(log_gamma_value) = maths.log_gamma(x)

    maths.exponential(log_gamma_value)
    |> maths.is_close(float.absolute_value(gamma_value), tol, 0.0)
    |> should.be_true()
  })
}

pub fn float_gamma_function_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Invalid input gives an error
  maths.gamma(-3.0)
  |> should.be_error()

  maths.gamma(-2.0)
  |> should.be_error()

  maths.gamma(-1.0)
  |> should.be_error()

  maths.gamma(0.0)
  |> should.be_error()

  // Check that we get an error when the result is too large for a finite Float
  // Gamma(172) = 171!
  maths.gamma(172.0)
  |> should.be_error()

  // Valid input returns a result
  maths.gamma(-0.5)
  |> result.unwrap(-999.0)
  |> maths.is_close(-3.5449077018110318, tol, 0.0)
  |> should.be_true()

  maths.gamma(0.5)
  |> result.unwrap(-999.0)
  |> maths.is_close(1.7724538509055159, tol, 0.0)
  |> should.be_true()

  maths.gamma(1.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(1.0, tol, 0.0)
  |> should.be_true()

  maths.gamma(2.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(1.0, tol, 0.0)
  |> should.be_true()

  maths.gamma(3.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(2.0, tol, 0.0)
  |> should.be_true()

  maths.gamma(10.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(362_880.0, tol, 0.0)
  |> should.be_true()
}

pub fn float_gamma_recurrence_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  [0.5, 1.5, 3.5, -0.5, -1.5, -2.5]
  |> list.map(fn(x) {
    let assert Ok(gamma_x) = maths.gamma(x)
    let assert Ok(gamma_next) = maths.gamma(x +. 1.0)

    gamma_next
    |> maths.is_close(x *. gamma_x, tol, 0.0)
    |> should.be_true()
  })
}

pub fn gamma_near_negative_poles_test() {
  // Check values close to the poles against Python's math.gamma / math.lgamma
  // The expected values use these exact Float inputs, not the integer poles
  [
    // Try with the closest Float values on either side of the even pole at -10
    #(-9.999999999999998, 155_133_915.73559147, 18.859799274361805),
    #(-10.000000000000002, -155_133_915.7355902, 18.8597992743618),
    // Try the same around the odd pole at -1, where the signs should be reversed
    #(-0.9999999999999999, -9_007_199_254_740_992.0, 36.7368005696771),
    #(-1.0000000000000002, 4_503_599_627_370_495.0, 36.04365338911715),
    // Close to zero, Gamma(x) is approximately 1/x - Euler's constant
    #(-1.0e-12, -1_000_000_000_000.5773, 27.63102111592912),
    #(1.0e-12, 999_999_999_999.4226, 27.631021115927975),
  ]
  |> list.each(fn(test_case) {
    let #(x, expected_gamma, expected_log) = test_case
    let assert Ok(actual_gamma) = maths.gamma(x)
    let assert Ok(actual_log) = maths.log_gamma(x)
    actual_gamma
    |> maths.is_close(expected_gamma, 1.0e-12, 0.0)
    |> should.be_true()
    actual_log
    |> maths.is_close(expected_log, 0.0, 1.0e-12)
    |> should.be_true()
  })

  // Check using Gamma(x) = Gamma(x+11) / (x * (x+1) * ... * (x+10))
  // Adding 11 moves these inputs close to +1, so we can calculate the
  // expected value without using the reflection formula
  [-9.999999999999998, -10.000000000000002]
  |> list.each(fn(x) {
    let product =
      int.range(0, 11, 1.0, fn(acc, i) { acc *. { x +. int.to_float(i) } })
    let assert Ok(shifted_gamma) = maths.gamma(x +. 11.0)
    let assert Ok(actual_gamma) = maths.gamma(x)
    actual_gamma
    |> maths.is_close(shifted_gamma /. product, 1.0e-12, 0.0)
    |> should.be_true()

    // Check that B(x, 1) = 1/x also holds for these inputs
    let assert Ok(beta) = maths.beta(x, 1.0)
    beta
    |> maths.is_close(1.0 /. x, 1.0e-12, 0.0)
    |> should.be_true()
  })
}

pub fn float_incomplete_gamma_function_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Invalid input gives an error
  // 1st arg is invalid
  maths.incomplete_gamma(-1.0, 1.0)
  |> should.be_error()

  maths.incomplete_gamma(0.0, 1.0)
  |> should.be_error()

  maths.incomplete_gamma(0.0, 0.0)
  |> should.be_error()

  // 2nd arg is invalid
  maths.incomplete_gamma(1.0, -1.0)
  |> should.be_error()

  // Valid input returns a result
  maths.incomplete_gamma(1.0, 0.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(0.0, 0.0, tol)
  |> should.be_true()

  // For positive integer a, we can check the values below using
  // lower gamma(a, x) = (a-1)! * [1 - exp(-x) * sum(x^k/k!, k=0..a-1)]
  // The cases with a = 5 also check both branches of the implementation
  maths.incomplete_gamma(1.0, 2.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(0.864664716763387308106, 0.0, tol)
  |> should.be_true()

  maths.incomplete_gamma(2.0, 3.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(0.8008517265285442280826, 0.0, tol)
  |> should.be_true()

  maths.incomplete_gamma(3.0, 4.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(1.523793388892911312363, 0.0, tol)
  |> should.be_true()

  // Series branch
  maths.incomplete_gamma(5.0, 1.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(0.08783632385624784, 0.0, tol)
  |> should.be_true()

  // Continued-fraction branch
  maths.incomplete_gamma(5.0, 10.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(23.297935486152937, 0.0, tol)
  |> should.be_true()

  // For a = 1/2 and x = 100, the result should be very close to sqrt(pi)
  // The difference is about 3.7e-45, well within the tolerance
  maths.incomplete_gamma(0.5, 100.0)
  |> result.unwrap(-999.0)
  |> maths.is_close(1.7724538509055159, 0.0, tol)
  |> should.be_true()
}

pub fn incomplete_gamma_tiny_result_test() {
  // Check that very small inputs still give nonzero results
  // The expected values use gamma(1, x) = -expm1(-x) from Python's math.expm1
  // This avoids subtracting two values close to 1 in 1 - exp(-x)
  // Use a relative tolerance so that a result of zero does not pass
  [#(1.0e-12, 9.999999999995e-13), #(1.0e-20, 1.0e-20)]
  |> list.each(fn(test_case) {
    let #(x, expected) = test_case
    let assert Ok(actual) = maths.incomplete_gamma(1.0, x)
    actual
    |> maths.is_close(expected, 1.0e-12, 0.0)
    |> should.be_true()
  })
}

pub fn incomplete_gamma_algorithm_boundary_test() {
  // Check where the implementation changes branches, at x = a + 1 = 1.5
  // Try that value and the closest Float values on either side
  // For a = 1/2, the expected values come from sqrt(pi) * erf(sqrt(x)) in Python
  // All three results round to the same value in this calculation
  [
    #(1.4999999999999998, 1.6248713377014194),
    #(1.5, 1.6248713377014194),
    #(1.5000000000000002, 1.6248713377014194),
  ]
  |> list.each(fn(test_case) {
    let #(x, expected) = test_case
    let assert Ok(actual) = maths.incomplete_gamma(0.5, x)
    actual
    |> maths.is_close(expected, 1.0e-12, 0.0)
    |> should.be_true()
  })
}

pub fn float_incomplete_gamma_identity_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // The lower incomplete gamma function is zero when x = 0, for either sign of zero.
  [0.5, 1.0, 5.0]
  |> list.map(fn(a) {
    [0.0, -0.0]
    |> list.each(fn(zero) {
      maths.incomplete_gamma(a, zero)
      |> should.equal(Ok(0.0))
    })
  })

  // For positive integer a, the lower incomplete gamma has a finite-sum form
  let x = 2.0
  let finite_sum = 1.0 +. x +. x *. x /. 2.0 +. x *. x *. x /. 6.0
  let expected = 6.0 *. { 1.0 -. maths.exponential(-1.0 *. x) *. finite_sum }
  maths.incomplete_gamma(4.0, x)
  |> result.unwrap(-999.0)
  |> maths.is_close(expected, 0.0, tol)
  |> should.be_true()

  // For a = 1/2, the lower incomplete gamma is related to the error function
  let assert Ok(erf_tol) = float.power(10.0, -6.0)
  let assert Ok(sqrt_pi) = float.square_root(maths.pi())
  maths.incomplete_gamma(0.5, 0.25)
  |> result.unwrap(-999.0)
  |> maths.is_close(sqrt_pi *. maths.erf(0.5), 0.0, erf_tol)
  |> should.be_true()

  // The lower incomplete gamma approaches gamma(a) for large x
  [3.0, 5.0]
  |> list.map(fn(a) {
    let assert Ok(lower) = maths.incomplete_gamma(a, 100.0)
    let assert Ok(gamma_a) = maths.gamma(a)

    lower
    |> maths.is_close(gamma_a, 0.0, tol)
    |> should.be_true()
  })
}
