import gleam/float
import gleam/function
import gleam/list
import gleam/order.{Eq, Gt, Lt}
import gleam_community/complex.{type Complex, Complex}
import gleam_community/maths
import gleeunit/should

pub fn is_close_relative_positive_test() {
  complex.is_close(Complex(0.0, 0.9), Complex(0.0, 1.0), 0.1, 0.0)
  |> should.be_true
}

pub fn is_close_relative_negative_test() {
  complex.is_close(Complex(0.0, 0.9), Complex(0.0, 1.0), 0.09, 0.0)
  |> should.be_false
}

pub fn is_close_absolute_positive_test() {
  complex.is_close(Complex(0.0, 0.9), Complex(0.0, 1.0), 0.0, 0.1)
  |> should.be_true
}

pub fn is_close_absolute_negative_test() {
  complex.is_close(Complex(0.0, 0.9), Complex(0.0, 1.0), 0.0, 0.09)
  |> should.be_false
}

pub fn is_close_negative_relative_tolerance_test() {
  complex.is_close(Complex(1.0, 1.0), Complex(1.0, 1.0), -0.01, 0.0)
  |> should.be_false
}

pub fn is_close_negative_absolute_tolerance_test() {
  complex.is_close(Complex(1.0, 1.0), Complex(1.0, 1.0), 0.0, -0.01)
  |> should.be_false
}

pub fn add_test() {
  complex.add(Complex(1.0, 2.0), Complex(3.0, 4.0))
  |> should.equal(Complex(4.0, 6.0))
}

pub fn multiply_test() {
  complex.multiply(Complex(1.0, 2.0), Complex(3.0, 4.0))
  |> should.equal(Complex(-5.0, 10.0))
}

pub fn subtract_test() {
  complex.subtract(Complex(1.0, 2.0), Complex(3.0, 4.0))
  |> should.equal(Complex(-2.0, -2.0))
}

pub fn divide_test() {
  complex.divide(Complex(1.0, 2.0), Complex(3.0, 4.0))
  |> complex.is_close(Complex(0.44, 0.08), 0.0, 0.01)
  |> should.be_true
}

pub fn divide_by_one_test() {
  complex.divide(Complex(1.0, 2.0), Complex(1.0, 0.0))
  |> should.equal(Complex(1.0, 2.0))
}

pub fn divide_by_zero_test() {
  // Plain complex division follows the library convention: division by zero
  // returns zero rather than an error.
  complex.divide(Complex(1.0, 2.0), Complex(0.0, 0.0))
  |> should.equal(Complex(0.0, 0.0))
}

pub fn absolute_value_test() {
  complex.absolute_value(Complex(-4.0, 6.0))
  |> float.loosely_equals(7.21, 0.05)
  |> should.be_true
}

pub fn absolute_value_zero_test() {
  complex.absolute_value(Complex(0.0, 0.0))
  |> should.equal(0.0)
}

pub fn argument_origin_test() {
  complex.argument(Complex(0.0, 0.0))
  |> should.equal(0.0)
}

pub fn argument_real_positive_test() {
  complex.argument(Complex(1.0, 0.0))
  |> float.loosely_equals(0.0, 0.01)
  |> should.be_true
}

pub fn argument_real_negative_test() {
  complex.argument(Complex(-1.0, 0.0))
  |> float.loosely_equals(maths.pi(), 0.01)
  |> should.be_true
}

pub fn argument_imaginary_positive_test() {
  complex.argument(Complex(0.0, 1.0))
  |> float.loosely_equals(maths.pi() *. 0.5, 0.01)
  |> should.be_true
}

pub fn argument_imaginary_negative_test() {
  complex.argument(Complex(0.0, -1.0))
  |> float.loosely_equals(maths.pi() *. -0.5, 0.01)
  |> should.be_true
}

pub fn argument_1st_quadrant_test() {
  complex.argument(Complex(1.0, 1.0))
  |> float.loosely_equals(maths.pi() *. 0.25, 0.01)
  |> should.be_true
}

pub fn argument_2nd_quadrant_test() {
  complex.argument(Complex(-1.0, 1.0))
  |> float.loosely_equals(maths.pi() *. 0.75, 0.01)
  |> should.be_true
}

pub fn argument_3rd_quadrant_test() {
  complex.argument(Complex(-1.0, -1.0))
  |> float.loosely_equals(maths.pi() *. -0.75, 0.01)
  |> should.be_true
}

pub fn argument_4th_quadrant_test() {
  complex.argument(Complex(1.0, -1.0))
  |> float.loosely_equals(maths.pi() *. -0.25, 0.01)
  |> should.be_true
}

pub fn from_float_test() {
  complex.from_float(69.42)
  |> complex.is_close(Complex(69.42, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn from_polar_test() {
  complex.from_polar(50.0, 4.0)
  |> complex.is_close(Complex(-32.68, -37.84), 0.0, 0.01)
  |> should.be_true
}

pub fn from_polar_zero_radius_test() {
  // A zero radius can produce -0.0 when sine and cosine are negative.
  let actual = complex.from_polar(0.0, 4.0)
  maths.is_close(actual.real, 0.0, 0.0, 0.0) |> should.be_true
  maths.is_close(actual.imaginary, 0.0, 0.0, 0.0) |> should.be_true
}

pub fn to_polar_origin_test() {
  complex.to_polar(Complex(0.0, 0.0))
  |> should.equal(#(0.0, 0.0))
}

pub fn to_polar_default_test() {
  let #(r, phi) = complex.to_polar(Complex(123.0, -321.0))

  r
  |> float.loosely_equals(343.76, 0.01)
  |> should.be_true

  phi
  |> float.loosely_equals(-1.2, 0.01)
  |> should.be_true
}

pub fn exponential_test() {
  complex.exponential(Complex(-0.1, 10.0))
  |> complex.is_close(Complex(-0.759, -0.492), 0.0, 0.01)
  |> should.be_true
}

pub fn exponential_zero_test() {
  complex.exponential(Complex(0.0, 0.0))
  |> should.equal(Complex(1.0, 0.0))
}

pub fn reciprocal_test() {
  complex.reciprocal(Complex(0.19, -0.7))
  |> complex.is_close(Complex(0.361, 1.33), 0.0, 0.1)
  |> should.be_true
}

pub fn reciprocal_one_test() {
  complex.reciprocal(Complex(1.0, 0.0))
  |> should.equal(Complex(1.0, 0.0))
}

pub fn reciprocal_zero_test() {
  // Reciprocals use the same plain-value division convention as divide/2.
  complex.reciprocal(Complex(0.0, 0.0))
  |> should.equal(Complex(0.0, 0.0))
}

pub fn power_with_real_exponent_undefined_test() {
  // Zero to the zeroth power is undefined for Result-returning powers.
  complex.power_with_real_exponent(Complex(0.0, 0.0), 0.0)
  |> should.be_error
}

pub fn power_with_real_exponent_of_zero_test() {
  // Zero to a positive real exponent returns zero.
  complex.power_with_real_exponent(Complex(0.0, 0.0), 4.0)
  |> should.be_ok
  |> should.equal(Complex(0.0, 0.0))
}

pub fn power_with_real_exponent_zero_to_positive_fractional_test() {
  // Positive fractional real exponents follow the same zero-base convention.
  complex.power_with_real_exponent(Complex(0.0, 0.0), 0.5)
  |> should.be_ok
  |> should.equal(Complex(0.0, 0.0))
}

pub fn power_with_real_exponent_to_the_zeroth_test() {
  complex.power_with_real_exponent(Complex(42.0, 42.0), 0.0)
  |> should.be_ok
  |> should.equal(Complex(1.0, 0.0))
}

pub fn power_with_real_exponent_zero_to_negative_test() {
  // Zero to a negative exponent would require a reciprocal of zero.
  complex.power_with_real_exponent(Complex(0.0, 0.0), -1.0)
  |> should.be_error
}

pub fn power_with_real_exponent_to_a_negative_test() {
  complex.power_with_real_exponent(Complex(1.0, 1.0), -1.0)
  |> should.be_ok
  |> complex.is_close(Complex(0.5, -0.5), 0.0, 0.01)
  |> should.be_true
}

pub fn power_with_real_exponent_to_fractional_real_test() {
  complex.power_with_real_exponent(Complex(4.0, 0.0), 0.5)
  |> should.be_ok
  |> complex.is_close(Complex(2.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn power_with_real_exponent_to_fractional_real_principal_value_test() {
  complex.power_with_real_exponent(Complex(-1.0, 0.0), 0.5)
  |> should.be_ok
  |> complex.is_close(Complex(0.0, 1.0), 0.0, 0.01)
  |> should.be_true
}

pub fn power_to_complex_exponent_test() {
  complex.power(Complex(1.0, 1.0), Complex(0.5, -0.25))
  |> should.be_ok
  |> complex.is_close(
    Complex(1.3799555962546408, 0.4360437919248824),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn power_to_zero_complex_exponent_test() {
  complex.power(Complex(42.0, 42.0), Complex(0.0, 0.0))
  |> should.be_ok
  |> should.equal(Complex(1.0, 0.0))
}

pub fn power_zero_to_complex_exponent_test() {
  // A zero base only succeeds when the complex exponent is positive and real.
  complex.power(Complex(0.0, 0.0), Complex(1.0, 0.0))
  |> should.be_ok
  |> should.equal(Complex(0.0, 0.0))
}

pub fn power_zero_to_zero_complex_exponent_test() {
  // Zero to the zeroth power is undefined for complex exponents too.
  complex.power(Complex(0.0, 0.0), Complex(0.0, 0.0))
  |> should.be_error
}

pub fn power_zero_to_negative_complex_exponent_test() {
  // Negative real exponents are undefined for a zero base.
  complex.power(Complex(0.0, 0.0), Complex(-1.0, 0.0))
  |> should.be_error
}

pub fn power_zero_to_non_real_complex_exponent_test() {
  // Non-real exponents would require evaluating the logarithm of zero.
  complex.power(Complex(0.0, 0.0), Complex(1.0, 1.0))
  |> should.be_error
}

pub fn power_zero_signs_test() {
  // All four combinations of signed zero represent the same complex origin.
  signed_zeros()
  |> list.each(fn(z) {
    [0.0, -0.0]
    |> list.each(fn(imaginary) {
      complex.power(z, Complex(0.5, imaginary))
      |> should.equal(Ok(complex.zero()))
      [0.0, -0.0, -1.0]
      |> list.each(fn(real) {
        complex.power(z, Complex(real, imaginary)) |> should.be_error
      })
    })
    complex.power(z, Complex(1.0, 1.0)) |> should.be_error
    complex.power_with_real_exponent(z, 0.5)
    |> should.equal(Ok(complex.zero()))
    complex.power_with_real_exponent(z, -0.0) |> should.be_error
  })
}

fn signed_zeros() -> List(Complex) {
  [
    Complex(0.0, 0.0),
    Complex(-0.0, 0.0),
    Complex(0.0, -0.0),
    Complex(-0.0, -0.0),
  ]
}

pub fn power_with_real_exponent_default_test() {
  complex.power_with_real_exponent(Complex(-1.5, 1.2), 10.0)
  |> should.be_ok
  |> complex.is_close(Complex(611.72, -306.3), 0.0, 0.1)
  |> should.be_true
}

pub fn nth_root_zeroth_test() {
  complex.nth_root(Complex(13.4, -16.4), 0)
  |> should.be_error
}

pub fn nth_root_default_positive_test() {
  let roots =
    complex.nth_root(Complex(13.4, -16.4), 5)
    |> should.be_ok

  roots
  |> list.length
  |> should.equal(5)

  roots
  |> list.zip([
    Complex(1.81, -0.32),
    Complex(0.868, 1.62),
    Complex(-1.275, 1.328),
    Complex(-1.657, -0.8),
    Complex(0.25, -1.82),
  ])
  |> list.all(fn(tuple) {
    let #(actual, expected) = tuple
    complex.is_close(actual, expected, 0.0, 0.01)
  })
  |> should.be_true
}

pub fn nth_root_negative_test() {
  complex.nth_root(Complex(13.4, -16.4), -3)
  |> should.be_error
}

pub fn nth_root_zero_to_negative_test() {
  complex.nth_root(Complex(0.0, 0.0), -3)
  |> should.be_error
}

pub fn nth_root_zero_to_positive_test() {
  // All roots of zero collapse to the single zero root.
  complex.nth_root(Complex(0.0, 0.0), 3)
  |> should.be_ok
  |> should.equal([Complex(0.0, 0.0)])
}

pub fn nth_root_zero_signs_test() {
  signed_zeros()
  |> list.each(fn(z) {
    complex.nth_root(z, 3) |> should.equal(Ok([complex.zero()]))
  })
}

pub fn nth_root_first_test() {
  complex.nth_root(Complex(1.0, 2.0), 1)
  |> should.be_ok
  |> list.first
  |> should.be_ok
  |> complex.is_close(Complex(1.0, 2.0), 0.0, 0.01)
  |> should.be_true
}

pub fn zero_test() {
  complex.zero()
  |> should.equal(Complex(0.0, 0.0))
}

pub fn one_test() {
  complex.one()
  |> should.equal(Complex(1.0, 0.0))
}

pub fn imaginary_unit_test() {
  complex.imaginary_unit()
  |> should.equal(Complex(0.0, 1.0))
}

pub fn sum_default_test() {
  complex.sum([
    Complex(1.0, 2.0),
    Complex(-1.0, -1.0),
    Complex(5.0, 4.0),
    Complex(-5.0, -6.0),
  ])
  |> complex.is_close(Complex(0.0, -1.0), 0.0, 0.01)
  |> should.be_true
}

pub fn sum_empty_test() {
  complex.sum([])
  |> should.equal(Complex(0.0, 0.0))
}

pub fn product_default_test() {
  complex.product([
    Complex(1.0, 2.0),
    Complex(-1.0, -1.0),
    Complex(5.0, 4.0),
    Complex(-5.0, -6.0),
  ])
  |> complex.is_close(Complex(-151.0, -47.0), 0.0, 0.1)
  |> should.be_true
}

pub fn product_empty_test() {
  complex.product([])
  |> should.equal(Complex(1.0, 0.0))
}

pub fn cumulative_sum_default_test() {
  complex.cumulative_sum([
    Complex(1.0, 2.0),
    Complex(-1.0, -1.0),
    Complex(5.0, 4.0),
    Complex(-5.0, -6.0),
  ])
  |> should.equal([
    Complex(1.0, 2.0),
    Complex(0.0, 1.0),
    Complex(5.0, 5.0),
    Complex(0.0, -1.0),
  ])
}

pub fn cumulative_sum_empty_test() {
  complex.cumulative_sum([])
  |> should.equal([])
}

pub fn cumulative_product_default_test() {
  complex.cumulative_product([
    Complex(1.0, 2.0),
    Complex(-1.0, -1.0),
    Complex(5.0, 4.0),
    Complex(-5.0, -6.0),
  ])
  |> should.equal([
    Complex(1.0, 2.0),
    Complex(1.0, -3.0),
    Complex(17.0, -11.0),
    Complex(-151.0, -47.0),
  ])
}

pub fn cumulative_product_empty_test() {
  complex.cumulative_product([])
  |> should.equal([])
}

pub fn absolute_difference_test() {
  complex.absolute_difference(Complex(1.0, 1.0), Complex(4.0, 5.0))
  |> should.equal(5.0)
}

pub fn mean_empty_test() {
  complex.mean([])
  |> should.be_error
}

pub fn mean_with_one_element_test() {
  complex.mean([Complex(42.0, 1337.0)])
  |> should.be_ok
  |> should.equal(Complex(42.0, 1337.0))
}

pub fn mean_default_test() {
  complex.mean([
    Complex(1.0, 1.0),
    Complex(3.0, 5.0),
    Complex(-2.0, -3.0),
    Complex(-3.0, -2.0),
  ])
  |> should.be_ok
  |> should.equal(Complex(-0.25, 0.25))
}

pub fn mean_with_cancellation_test() {
  // Check that the small real and imaginary parts are kept in different orders
  // The larger values cancel out, so each remaining part should be divided by 3
  let a = Complex(1.0, -1.0)
  let b = Complex(0.0000000000000001, -0.0000000000000001)
  let c = Complex(-1.0, 1.0)

  [[a, b, c], [a, c, b], [b, a, c], [b, c, a], [c, a, b], [c, b, a]]
  |> list.each(fn(values) {
    let assert Ok(actual) = complex.mean(values)
    // Use zero absolute tolerance so an incorrect result of zero does not pass
    actual.real
    |> maths.is_close(b.real /. 3.0, 0.00000000000001, 0.0)
    |> should.be_true
    actual.imaginary
    |> maths.is_close(b.imaginary /. 3.0, 0.00000000000001, 0.0)
    |> should.be_true
  })
}

pub fn mean_with_real_values_test() {
  // A list of real numbers should give the same mean in both modules
  [
    [1.0, 0.0000000000000001, -1.0],
    [1.0, 2.0, 3.0],
    [-3.0, -2.0, -1.0],
    [42.0],
  ]
  |> list.each(fn(values) {
    let assert Ok(expected) = maths.mean(values)
    values
    |> list.map(complex.from_float)
    |> complex.mean
    |> should.equal(Ok(Complex(expected, 0.0)))
  })
}

pub fn mean_with_repeated_values_test() {
  // Taking the mean of repeated values should preserve both parts exactly
  // Adding 0.1 three times and dividing by 3 introduces a rounding error
  let value = Complex(0.1, -0.1)
  complex.mean([value, value, value])
  |> should.equal(Ok(value))
}

pub fn all_close_absolute_positive_test() {
  complex.all_close(
    [
      #(Complex(1.0, 1.0), Complex(1.1, 1.1)),
      #(Complex(-4.0, -5.0), Complex(-4.0, -4.9)),
      #(Complex(-3.0, 2.0), Complex(-2.9, 2.1)),
    ],
    0.0,
    0.2,
  )
  |> list.all(function.identity)
  |> should.be_true
}

pub fn all_close_absolute_negative_test() {
  complex.all_close(
    [
      #(Complex(1.0, 1.0), Complex(1.1, 1.1)),
      #(Complex(-4.0, -5.0), Complex(-4.0, -4.7)),
      #(Complex(-3.0, 2.0), Complex(-2.9, 2.1)),
    ],
    0.0,
    0.2,
  )
  |> list.all(function.identity)
  |> should.be_false
}

pub fn all_close_relative_positive_test() {
  complex.all_close(
    [
      #(Complex(1.0, 1.0), Complex(1.1, 1.1)),
      #(Complex(-4.0, -5.0), Complex(-4.0, -4.9)),
      #(Complex(-3.0, 2.0), Complex(-2.9, 2.1)),
    ],
    0.1,
    0.0,
  )
  |> list.all(function.identity)
  |> should.be_true
}

pub fn all_close_relative_negative_test() {
  complex.all_close(
    [
      #(Complex(1.0, 1.0), Complex(1.1, 1.1)),
      #(Complex(-4.0, -5.0), Complex(-4.0, -4.7)),
      #(Complex(-3.0, 2.0), Complex(-2.9, 2.1)),
    ],
    0.05,
    0.0,
  )
  |> list.all(function.identity)
  |> should.be_false
}

pub fn all_close_empty_test() {
  complex.all_close([], 0.0, 0.0)
  |> should.equal([])
}

pub fn all_close_negative_tolerance_test() {
  // Negative tolerances are invalid and make the comparison fail.
  complex.all_close([#(Complex(1.0, 1.0), Complex(1.0, 1.0))], -0.01, 0.0)
  |> should.equal([False])
}

pub fn natural_logarithm_zero_test() {
  complex.natural_logarithm(Complex(0.0, 0.0))
  |> should.be_error
}

pub fn logarithm_zero_signs_test() {
  signed_zeros()
  |> list.each(fn(z) {
    complex.natural_logarithm(z) |> should.be_error
    complex.logarithm_10(z) |> should.be_error
    complex.logarithm(z, Complex(2.0, 0.0)) |> should.be_error
    complex.logarithm(Complex(2.0, 0.0), z) |> should.be_error
  })
  [0.0, -0.0]
  |> list.each(fn(imaginary) {
    // A base of one has a zero logarithm, regardless of the zero's sign.
    complex.logarithm(Complex(2.0, 0.0), Complex(1.0, imaginary))
    |> should.be_error
  })
}

pub fn natural_logarithm_default_test() {
  // Should be equal to ln(2) / 2 + i * pi / 4 on the principal branch
  complex.natural_logarithm(Complex(1.0, 1.0))
  |> should.be_ok
  |> complex.is_close(
    Complex(0.34657359027997264, 0.7853981633974483),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn natural_logarithm_negative_real_principal_value_test() {
  complex.natural_logarithm(Complex(-1.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(0.0, maths.pi()), 0.0, 0.01)
  |> should.be_true
}

pub fn natural_logarithm_near_unit_test() {
  // Check that the small real part is preserved when the modulus is near 1
  // For 1 + i*y, it is about y^2 / 2, even if sqrt(1 + y^2) rounds to 1
  // Expected real parts use ln(x^2 + y^2) / 2 with 90-digit Decimal
  // arithmetic on the exact Float inputs; angles were checked with Python's cmath
  [
    #(Complex(1.0, 1.0e-8), Complex(5.0e-17, 1.0e-8)),
    #(Complex(1.0, -1.0e-8), Complex(5.0e-17, -1.0e-8)),
    #(Complex(1.0, 1.0e-20), Complex(5.0e-41, 1.0e-20)),
    #(Complex(1.0e-8, 1.0), Complex(5.0e-17, 1.5707963167948966)),
    #(Complex(-1.0, 1.0e-8), Complex(5.0e-17, 3.141592643589793)),
    #(Complex(-1.0, -1.0e-8), Complex(5.0e-17, -3.141592643589793)),
    // Try with the closest Float values below and above 1
    // The real part should be negative below 1 and positive above 1 here
    #(
      Complex(0.9999999999999999, 1.0e-8),
      Complex(-6.102230246251565e-17, 1.0e-8),
    ),
    #(
      Complex(1.0000000000000002, 1.0e-8),
      Complex(2.7204460492503126e-16, 9.999999999999997e-9),
    ),
    #(
      Complex(0.0, 1.0000000000000002),
      Complex(2.2204460492503128e-16, 1.5707963267948966),
    ),
  ]
  |> list.each(fn(test_case) {
    complex.natural_logarithm(test_case.0)
    |> should.be_ok
    |> assert_components_close(test_case.1)
  })

  // Check real inputs at and around 1, and around 0.5 and 2.0 where
  // the implementation switches between formulas
  [
    0.25,
    0.49999999999999994,
    0.5,
    0.5000000000000001,
    0.9999999999999999,
    1.0,
    1.0000000000000002,
    1.9999999999999998,
    2.0,
    2.0000000000000004,
    4.0,
  ]
  |> list.each(fn(x) {
    let assert Ok(log_x) = maths.natural_logarithm(x)
    complex.natural_logarithm(Complex(x, 0.0))
    |> should.be_ok
    |> assert_components_close(Complex(log_x, 0.0))
  })
}

pub fn logarithm_zero_input_test() {
  complex.logarithm(Complex(0.0, 0.0), Complex(2.0, 0.0))
  |> should.be_error
}

pub fn logarithm_zero_base_test() {
  complex.logarithm(Complex(2.0, 0.0), Complex(0.0, 0.0))
  |> should.be_error
}

pub fn logarithm_default_test() {
  complex.logarithm(Complex(8.0, 0.0), Complex(2.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(3.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn logarithm_undefined_base_test() {
  complex.logarithm(Complex(1.0, 0.0), Complex(1.0, 0.0))
  |> should.be_error
}

pub fn logarithm_near_one_base_test() {
  // Check that the small real part of Log(base) is not lost, which would
  // make the imaginary part of the result zero
  // Log(i) / Log(1 +/- i*epsilon) is about +/-pi/(2*epsilon) + i*pi/4
  // Expected values were checked with Python's cmath
  [1.0, -1.0]
  |> list.each(fn(sign) {
    complex.logarithm(Complex(0.0, 1.0), Complex(1.0, sign *. 1.0e-8))
    |> should.be_ok
    |> assert_components_close(Complex(
      sign *. 157_079_632.67948964,
      0.7853981633974483,
    ))
  })
}

pub fn logarithm_10_default_test() {
  complex.logarithm_10(Complex(100.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(2.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn logarithm_10_zero_test() {
  complex.logarithm_10(Complex(0.0, 0.0))
  |> should.be_error
}

pub fn logarithm_10_near_unit_test() {
  // Should be approximately (5e-17, +/-1e-8) / ln(10), using the natural log
  [1.0, -1.0]
  |> list.each(fn(sign) {
    complex.logarithm_10(Complex(1.0, sign *. 1.0e-8))
    |> should.be_ok
    |> assert_components_close(Complex(
      2.171472409516259e-17,
      sign *. 4.342944819032518e-9,
    ))
  })
}

pub fn square_root_zero_test() {
  complex.square_root(Complex(0.0, 0.0))
  |> should.equal(Complex(0.0, 0.0))
}

pub fn square_root_zero_signs_test() {
  signed_zeros()
  |> list.each(fn(z) { complex.square_root(z) |> should.equal(complex.zero()) })
  [0.0, -0.0]
  |> list.each(fn(imaginary) {
    // The negative real-axis cut always uses the positive imaginary root.
    let actual = complex.square_root(Complex(-4.0, imaginary))
    maths.is_close(actual.real, 0.0, 0.0, 0.0) |> should.be_true
    maths.is_close(actual.imaginary, 2.0, 0.0, 0.0) |> should.be_true
  })
}

pub fn square_root_default_test() {
  complex.square_root(Complex(-1.0, 0.0))
  |> complex.is_close(Complex(0.0, 1.0), 0.0, 0.01)
  |> should.be_true
}

pub fn square_root_positive_real_test() {
  complex.square_root(Complex(4.0, 0.0))
  |> complex.is_close(Complex(2.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

fn assert_components_close(actual: Complex, expected: Complex) {
  // Check the real and imaginary parts separately using a relative tolerance
  // This checks the small part too, and a result of zero does not pass
  maths.is_close(actual.real, expected.real, 0.00000000000002, 0.0)
  |> should.be_true
  maths.is_close(actual.imaginary, expected.imaginary, 0.00000000000002, 0.0)
  |> should.be_true
}

pub fn square_root_small_components_test() {
  // sqrt(4 + i*y) should be about 2 + i*y/4 for small y
  // Try with negative real inputs too, where the small part is real
  // Positive and negative y check both sides of the branch cut
  [
    #(Complex(4.0, 1.0e-20), Complex(2.0, 2.5e-21)),
    #(Complex(4.0, -1.0e-20), Complex(2.0, -2.5e-21)),
    #(Complex(-4.0, 1.0e-20), Complex(2.5e-21, 2.0)),
    #(Complex(-4.0, -1.0e-20), Complex(2.5e-21, -2.0)),
  ]
  |> list.each(fn(test_case) {
    assert_components_close(complex.square_root(test_case.0), test_case.1)
  })
}

pub fn inverse_functions_small_inputs_test() {
  [
    Complex(1.0e-20, 0.0),
    Complex(-1.0e-20, 0.0),
    Complex(0.0, 1.0e-20),
    Complex(0.0, -1.0e-20),
    Complex(1.0e-20, -2.0e-20),
    Complex(-1.0e-20, 2.0e-20),
  ]
  |> list.each(fn(z) {
    // Should be approximately equal to z near zero: each function is z + O(z^3)
    [complex.asin, complex.atan, complex.asinh, complex.atanh]
    |> list.each(fn(inverse) {
      assert_components_close(inverse(z) |> should.be_ok, z)
    })
  })
}

pub fn inverse_functions_cancellation_regression_test() {
  // Check against known values from Python's cmath
  // The inputs and their squares are within the supported numeric range
  // For x = -67_108_864 = -2^26, sqrt(x^2 + 1) rounds to |x|
  // This makes x + sqrt(x^2 + 1) zero in the usual formula for asinh(x)
  complex.asinh(Complex(-67_108_864.0, 0.0))
  |> should.be_ok
  |> assert_components_close(Complex(-18.714973875118524, 0.0))
  // Try with inputs around 1e8, where the large result component is about ln(2e8)
  // A small imaginary input can give a result component around 1e-8
  // Check both components so the small one is not lost
  complex.asinh(Complex(-100_000_000.0, 1.0))
  |> should.be_ok
  |> assert_components_close(Complex(-19.11382792451231, 1.0e-8))
  complex.asin(Complex(0.0, 100_000_000.0))
  |> should.be_ok
  |> assert_components_close(Complex(0.0, 19.11382792451231))
  complex.asin(Complex(-100_000_000.0, 1.0))
  |> should.be_ok
  |> assert_components_close(Complex(-1.5707963167948966, 19.11382792451231))
}

pub fn inverse_functions_near_branch_points_test() {
  // Check against known values from Python's cmath near 1
  // A relative tolerance checks that small results do not become zero
  // acos(1 + i*epsilon) is about sqrt(epsilon)*(1 - i); acosh uses (1 + i)
  complex.acos(Complex(1.0, 1.0e-20))
  |> should.be_ok
  |> assert_components_close(Complex(1.0e-10, -1.0e-10))
  complex.acosh(Complex(1.0, 1.0e-20))
  |> should.be_ok
  |> assert_components_close(Complex(1.0e-10, 1.0e-10))
  // Try with the closest Float values below and above 1
  // Should be approximately equal to sqrt(2*abs(x - 1)), not zero
  complex.acos(Complex(0.9999999999999999, 0.0))
  |> should.be_ok
  |> assert_components_close(Complex(1.4901161193847656e-8, 0.0))
  complex.acosh(Complex(1.0000000000000002, 0.0))
  |> should.be_ok
  |> assert_components_close(Complex(2.1073424255447017e-8, 0.0))
  // atanh(1 + i*epsilon) should be about ln(2/epsilon)/2 + i*pi/4
  // Check that negating the input also negates the result near the other pole
  complex.atanh(Complex(1.0, 1.0e-20))
  |> should.be_ok
  |> assert_components_close(Complex(23.37242452022043, 0.7853981633974483))
  complex.atanh(Complex(-1.0, -1.0e-20))
  |> should.be_ok
  |> assert_components_close(Complex(-23.37242452022043, -0.7853981633974483))
}

pub fn inverse_functions_off_cut_quadrants_test() {
  // Check both sides of the branch cuts against values from Python's cmath
  // 1.3169578969248166 = ln(2 + sqrt(3)); 0.5493061443340549 = ln(3)/2
  // The small input part, 1e-12, moves the input off the cut
  // This changes the angles by about 1e-12/sqrt(3) for asin/asinh/acos/acosh,
  // and 1e-12/3 for atanh
  [#(1.0, 1.0), #(1.0, -1.0), #(-1.0, 1.0), #(-1.0, -1.0)]
  |> list.each(fn(signs) {
    let #(x_sign, y_sign) = signs
    let z = Complex(x_sign *. 2.0, y_sign *. 1.0e-12)
    complex.asin(z)
    |> should.be_ok
    |> assert_components_close(Complex(
      x_sign *. 1.5707963267943192,
      y_sign *. 1.3169578969248166,
    ))
    complex.atanh(z)
    |> should.be_ok
    |> assert_components_close(Complex(
      x_sign *. 0.5493061443340549,
      y_sign *. 1.5707963267945633,
    ))
    complex.asinh(Complex(x_sign *. 1.0e-12, y_sign *. 2.0))
    |> should.be_ok
    |> assert_components_close(Complex(
      x_sign *. 1.3169578969248166,
      y_sign *. 1.5707963267943192,
    ))
  })
  complex.acos(Complex(2.0, 1.0e-12))
  |> should.be_ok
  |> assert_components_close(Complex(5.773502691896258e-13, -1.3169578969248166))
  complex.acos(Complex(2.0, -1.0e-12))
  |> should.be_ok
  |> assert_components_close(Complex(5.773502691896258e-13, 1.3169578969248166))
  complex.acosh(Complex(-2.0, 1.0e-12))
  |> should.be_ok
  |> assert_components_close(Complex(1.3169578969248166, 3.141592653589216))
  complex.acosh(Complex(-2.0, -1.0e-12))
  |> should.be_ok
  |> assert_components_close(Complex(1.3169578969248166, -3.141592653589216))
}

pub fn inverse_functions_exact_cut_conventions_test() {
  // Check that results on the cuts agree with the library's logarithmic
  // definitions for both 0.0 and -0.0
  // For these inputs, the parts other than the angles have absolute values
  // ln(2 + sqrt(3)) and ln(3)/2
  [0.0, -0.0]
  |> list.each(fn(zero) {
    [1.0, -1.0]
    |> list.each(fn(sign) {
      complex.asin(Complex(sign *. 2.0, zero))
      |> should.be_ok
      |> assert_components_close(Complex(
        sign *. maths.pi() /. 2.0,
        0.0 -. sign *. 1.3169578969248166,
      ))
      complex.asinh(Complex(zero, sign *. 2.0))
      |> should.be_ok
      |> assert_components_close(Complex(
        sign *. 1.3169578969248166,
        sign *. maths.pi() /. 2.0,
      ))
      complex.atanh(Complex(sign *. 2.0, zero))
      |> should.be_ok
      |> assert_components_close(Complex(
        sign *. 0.5493061443340549,
        0.0 -. sign *. maths.pi() /. 2.0,
      ))
      complex.atan(Complex(zero, sign *. 2.0))
      |> should.be_ok
      |> assert_components_close(Complex(
        sign *. maths.pi() /. 2.0,
        sign *. 0.5493061443340549,
      ))
    })
    complex.acos(Complex(2.0, zero))
    |> should.be_ok
    |> assert_components_close(Complex(0.0, 1.3169578969248166))
    complex.acos(Complex(-2.0, zero))
    |> should.be_ok
    |> assert_components_close(Complex(maths.pi(), -1.3169578969248166))
    complex.acosh(Complex(-2.0, zero))
    |> should.be_ok
    |> assert_components_close(Complex(1.3169578969248166, maths.pi()))
  })
}

pub fn inverse_functions_round_trip_test() {
  [
    Complex(-3.0, -2.0),
    Complex(-0.25, 0.5),
    Complex(0.5, -0.25),
    Complex(3.0, 2.0),
  ]
  |> list.each(fn(z) {
    [
      complex.asin(z) |> should.be_ok |> complex.sin,
      complex.acos(z) |> should.be_ok |> complex.cos,
      complex.atan(z) |> should.be_ok |> complex.tan |> should.be_ok,
      complex.asinh(z) |> should.be_ok |> complex.sinh,
      complex.acosh(z) |> should.be_ok |> complex.cosh,
      complex.atanh(z) |> should.be_ok |> complex.tanh |> should.be_ok,
    ]
    |> list.each(fn(actual) { assert_components_close(actual, z) })
  })
  complex.atanh(Complex(-1.0, 0.0)) |> should.be_error
  complex.atan(Complex(0.0, -1.0)) |> should.be_error
}

pub fn sin_zero_test() {
  complex.sin(Complex(0.0, 0.0))
  |> should.equal(Complex(0.0, 0.0))
}

pub fn sin_default_test() {
  complex.sin(Complex(1.0, 2.0))
  |> complex.is_close(Complex(3.165778513216168, 1.9596010414216063), 0.0, 0.01)
  |> should.be_true
}

pub fn cos_zero_test() {
  complex.cos(Complex(0.0, 0.0))
  |> should.equal(Complex(1.0, 0.0))
}

pub fn cos_default_test() {
  complex.cos(Complex(1.0, 2.0))
  |> complex.is_close(Complex(2.0327230070196656, -3.0518977991518), 0.0, 0.01)
  |> should.be_true
}

pub fn tan_zero_test() {
  complex.tan(Complex(0.0, 0.0))
  |> should.be_ok
  |> should.equal(Complex(0.0, 0.0))
}

pub fn tan_singularity_test() {
  // The Float approximation of pi / 2 is not the mathematical pole exactly.
  complex.tan(Complex(maths.pi() /. 2.0, 0.0))
  |> should.be_ok
}

pub fn tan_default_test() {
  complex.tan(Complex(1.0, 2.0))
  |> should.be_ok
  |> complex.is_close(
    Complex(0.0338128260798967, 1.0147936161466335),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn tan_quotient_equivalence_test() {
  // Check that reusing scalar values gives exactly the same result as
  // calculating sin(z) and cos(z) separately, including near the real axis.
  tangent_quotient_inputs()
  |> list.each(fn(z) {
    let denominator = complex.cos(z)
    let expected = case denominator == complex.zero() {
      True -> Error(Nil)
      False -> Ok(complex.divide(complex.sin(z), denominator))
    }
    complex.tan(z)
    |> should.equal(expected)
  })
}

fn tangent_quotient_inputs() -> List(Complex) {
  // Try all pairs of these values, covering both axes, all four quadrants,
  // tiny components, and larger components. The values beside pi/2 are its
  // neighbouring floats, so we also check near the poles of tan and tanh.
  let values = [
    0.0,
    -0.0,
    1.0e-20,
    -1.0e-20,
    1.0,
    -1.0,
    2.0,
    -2.0,
    20.0,
    -20.0,
    1.5707963267948963,
    maths.pi() /. 2.0,
    1.5707963267948968,
    0.0 -. maths.pi() /. 2.0,
  ]
  list.flat_map(values, fn(real) {
    list.map(values, fn(imaginary) { Complex(real, imaginary) })
  })
}

pub fn asin_zero_test() {
  complex.asin(Complex(0.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(0.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn asin_default_test() {
  complex.asin(Complex(1.0, 2.0))
  |> should.be_ok
  |> complex.is_close(
    Complex(0.4270785863924761, 1.5285709194809982),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn acos_one_test() {
  complex.acos(Complex(1.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(0.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn acos_default_test() {
  complex.acos(Complex(1.0, 2.0))
  |> should.be_ok
  |> complex.is_close(
    Complex(1.1437177404024204, -1.5285709194809982),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn atan_zero_test() {
  complex.atan(Complex(0.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(0.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn atan_singularity_test() {
  complex.atan(Complex(0.0, 1.0))
  |> should.be_error
}

pub fn atan_default_test() {
  complex.atan(Complex(0.5, 0.25))
  |> should.be_ok
  |> complex.is_close(
    Complex(0.4842544903299662, 0.20058661813123432),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn sinh_zero_test() {
  complex.sinh(Complex(0.0, 0.0))
  |> should.equal(Complex(0.0, 0.0))
}

pub fn sinh_default_test() {
  complex.sinh(Complex(1.0, 2.0))
  |> complex.is_close(
    Complex(-0.4890562590412937, 1.4031192506220405),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn cosh_zero_test() {
  complex.cosh(Complex(0.0, 0.0))
  |> should.equal(Complex(1.0, 0.0))
}

pub fn cosh_default_test() {
  complex.cosh(Complex(1.0, 2.0))
  |> complex.is_close(Complex(-0.64214812471552, 1.0686074213827783), 0.0, 0.01)
  |> should.be_true
}

pub fn tanh_zero_test() {
  complex.tanh(Complex(0.0, 0.0))
  |> should.be_ok
  |> should.equal(Complex(0.0, 0.0))
}

pub fn tanh_singularity_test() {
  // The Float approximation of i*pi/2 is not the mathematical pole exactly.
  complex.tanh(Complex(0.0, maths.pi() /. 2.0))
  |> should.be_ok
}

pub fn tanh_default_test() {
  complex.tanh(Complex(1.0, 2.0))
  |> should.be_ok
  |> complex.is_close(
    Complex(1.16673625724092, -0.24345820118572534),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn tanh_quotient_equivalence_test() {
  // Check that reusing scalar values gives exactly the same result as
  // calculating sinh(z) and cosh(z) separately, including near the imaginary axis.
  tangent_quotient_inputs()
  |> list.each(fn(z) {
    let denominator = complex.cosh(z)
    let expected = case denominator == complex.zero() {
      True -> Error(Nil)
      False -> Ok(complex.divide(complex.sinh(z), denominator))
    }
    complex.tanh(z)
    |> should.equal(expected)
  })
}

pub fn asinh_zero_test() {
  complex.asinh(Complex(0.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(0.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn asinh_default_test() {
  complex.asinh(Complex(1.0, 2.0))
  |> should.be_ok
  |> complex.is_close(Complex(1.4693517443681852, 1.063440023577752), 0.0, 0.01)
  |> should.be_true
}

pub fn acosh_one_test() {
  complex.acosh(Complex(1.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(0.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn acosh_default_test() {
  complex.acosh(Complex(1.0, 2.0))
  |> should.be_ok
  |> complex.is_close(
    Complex(1.5285709194809982, 1.1437177404024204),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn atanh_zero_test() {
  complex.atanh(Complex(0.0, 0.0))
  |> should.be_ok
  |> complex.is_close(Complex(0.0, 0.0), 0.0, 0.01)
  |> should.be_true
}

pub fn atanh_one_test() {
  complex.atanh(Complex(1.0, 0.0))
  |> should.be_error
}

pub fn inverse_functions_signed_zero_singularities_test() {
  [0.0, -0.0]
  |> list.each(fn(zero) {
    [1.0, -1.0]
    |> list.each(fn(sign) {
      complex.atanh(Complex(sign, zero)) |> should.be_error
      complex.atan(Complex(zero, sign)) |> should.be_error
    })
  })
}

pub fn atanh_default_test() {
  complex.atanh(Complex(0.25, 0.5))
  |> should.be_ok
  |> complex.is_close(
    Complex(0.20058661813123432, 0.4842544903299662),
    0.0,
    0.01,
  )
  |> should.be_true
}

pub fn compare_real_eq_test() {
  complex.compare_real(Complex(5.0, 0.0), Complex(5.0, 42.0))
  |> should.equal(Eq)
}

pub fn compare_real_lt_test() {
  complex.compare_real(Complex(4.9, 0.0), Complex(5.0, 42.0))
  |> should.equal(Lt)
}

pub fn compare_real_gt_test() {
  complex.compare_real(Complex(5.1, 0.0), Complex(5.0, 42.0))
  |> should.equal(Gt)
}

pub fn compare_imaginary_eq_test() {
  complex.compare_imaginary(Complex(1.0, 42.0), Complex(5.0, 42.0))
  |> should.equal(Eq)
}

pub fn compare_imaginary_lt_test() {
  complex.compare_imaginary(Complex(1.0, 41.9), Complex(5.0, 42.0))
  |> should.equal(Lt)
}

pub fn compare_imaginary_gt_test() {
  complex.compare_imaginary(Complex(1.0, 42.1), Complex(5.0, 42.0))
  |> should.equal(Gt)
}

pub fn compare_zero_signs_test() {
  [#(0.0, -0.0), #(-0.0, 0.0)]
  |> list.each(fn(pair) {
    let #(a, b) = pair
    complex.compare_real(Complex(a, 1.0), Complex(b, 2.0)) |> should.equal(Eq)
    complex.compare_imaginary(Complex(1.0, a), Complex(2.0, b))
    |> should.equal(Eq)
  })
}

pub fn conjugate_test() {
  complex.conjugate(Complex(42.0, 69.0))
  |> should.equal(Complex(42.0, -69.0))
}

pub fn to_string_only_real_test() {
  complex.to_string(Complex(-42.0, 0.0))
  |> should.equal("-42.0")
}

pub fn to_string_negative_zero_imaginary_test() {
  complex.to_string(Complex(-42.0, -0.0))
  |> should.equal("-42.0")
}

pub fn to_string_positive_imaginary_test() {
  complex.to_string(Complex(4.0, 5.6))
  |> should.equal("4.0 + 5.6i")
}

pub fn to_string_negative_imaginary_test() {
  complex.to_string(Complex(0.0, -4.2))
  |> should.equal("0.0 - 4.2i")
}
