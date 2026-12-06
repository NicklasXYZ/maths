import gleam/float
import gleam/int
import gleam/list
import gleam/set
import gleam_community/maths
import gleeunit/should

fn assert_close(actual: Float, expected: Float) {
  actual
  |> maths.is_close(expected, 1.0e-12, 0.0)
  |> should.be_true()
}

fn norm_test_cases() {
  // Tuples of #(list, norm, expected result)
  [
    // An empty list will always return 0.0
    #([], 1.0, 0.0),
    #([1.0, 1.0, 1.0], 1.0, 3.0),
    // Check the special case:
    // The pseudo-norm when p = 0 counts non-zero values in the given list.
    #([1.0, 1.0, 1.0], 0.0, 3.0),
    #([1.0, 1.0, 1.0], -1.0, 0.3333333333333333),
    #([-1.0, -1.0, -1.0], -1.0, 0.3333333333333333),
    // Check if we internally correctly remember to take the absolute
    // value of each of the list elements
    #([-1.0, -1.0, -1.0], 1.0, 3.0),
    #([-1.0, -1.0, -1.0], 0.5, 9.0),
    #([0.0, 0.0, 0.0], 1.0, 0.0),
    // Check if we internally handle division by zero appropriately
    #([0.0], -1.0, 0.0),
    #([1.0, 2.0, 3.0, 0.0], -1.0, 0.0),
    #([-1.0, -2.0, -3.0], -10.0, 0.9999007044905545),
    #([-1.0, -2.0, -3.0], -100.0, 1.0),
    // Test the Euclidean norm (p = 2)
    #([-1.0, -2.0, -3.0], 2.0, 3.7416573867739413),
  ]
}

pub fn norm_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  norm_test_cases()
  |> list.map(fn(tuple) {
    let #(arr, p, expected) = tuple
    let assert Ok(result) = maths.norm(arr, p)
    result |> maths.is_close(expected, 0.0, tol) |> should.be_true()
  })
}

pub fn norm_with_weights_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Check that the weighted version of the norm function aligns with the
  // non-weighted version by re-using the test cases for the non-weighted
  // version by associating a weight of 1.0 to each element of the input lists
  norm_test_cases()
  |> list.map(fn(tuple) {
    let #(arr, p, expected) = tuple
    let new_arr = list.map(arr, fn(element) { #(element, 1.0) })
    let assert Ok(result) = maths.norm_with_weights(new_arr, p)
    result |> maths.is_close(expected, 0.0, tol) |> should.be_true()
  })

  // Check that the function agrees, at some additional arbitrary input points
  // with known function values
  let assert Ok(result) =
    [#(1.0, 1.0), #(1.0, 1.0), #(1.0, 1.0)]
    |> maths.norm_with_weights(1.0)
  result
  |> maths.is_close(3.0, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    [#(1.0, 0.5), #(1.0, 0.5), #(1.0, 0.5)]
    |> maths.norm_with_weights(1.0)
  result
  |> maths.is_close(1.5, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    [#(1.0, 0.5), #(2.0, 0.5), #(3.0, 0.5)]
    |> maths.norm_with_weights(2.0)
  result
  |> maths.is_close(2.6457513110645907, 0.0, tol)
  |> should.be_true()

  // Negative weights are invalid for weighted norms.
  [#(1.0, -1.0)]
  |> maths.norm_with_weights(2.0)
  |> should.be_error()

  // With p < 0, an input with no positive weights returns zero.
  [#(1.0, 0.0)]
  |> maths.norm_with_weights(-1.0)
  |> should.equal(Ok(0.0))

  // With p < 0, zero-weighted values are ignored.
  let assert Ok(result) =
    [#(2.0, 0.0), #(4.0, 1.0)]
    |> maths.norm_with_weights(-1.0)
  result
  |> maths.is_close(4.0, 0.0, tol)
  |> should.be_true()

  // A zero value with zero weight is ignored rather than forcing Ok(0.0).
  let assert Ok(result) =
    [#(0.0, 0.0), #(4.0, 1.0)]
    |> maths.norm_with_weights(-1.0)
  result
  |> maths.is_close(4.0, 0.0, tol)
  |> should.be_true()

  // All-zero weights mean there are no positive-weighted terms to aggregate.
  [#(2.0, 0.0), #(4.0, 0.0)]
  |> maths.norm_with_weights(-1.0)
  |> should.equal(Ok(0.0))
}

pub fn norm_signed_zero_test() {
  // Both signs of zero should be handled as zero values and zero exponents.
  [0.0, -0.0]
  |> list.each(fn(zero) {
    [0.0, -0.0]
    |> list.each(fn(p) {
      maths.norm([zero, 2.0, -3.0], p)
      |> should.equal(Ok(2.0))

      maths.norm_with_weights([#(zero, 1.0), #(2.0, 0.0), #(-3.0, 1.0)], p)
      |> should.equal(Ok(2.0))
    })

    maths.norm([zero, 2.0], -1.0)
    |> should.equal(Ok(0.0))

    maths.norm_with_weights([#(zero, 1.0), #(2.0, 1.0)], -1.0)
    |> should.equal(Ok(0.0))
  })
}

pub fn norm_with_weights_signed_zero_test() {
  // A zero-weighted value should be ignored even when the value is also zero.
  [0.0, -0.0]
  |> list.each(fn(weight) {
    [0.0, -0.0]
    |> list.each(fn(value) {
      maths.norm_with_weights([#(value, weight), #(4.0, 1.0)], -1.0)
      |> should.equal(Ok(4.0))
    })

    maths.norm_with_weights([#(2.0, weight)], -1.0)
    |> should.equal(Ok(0.0))
  })
}

pub fn manhattan_distance_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  maths.manhattan_distance([])
  |> should.be_error()

  maths.manhattan_distance_with_weights([])
  |> should.be_error()

  // Try with valid input (same as Minkowski distance with p = 1)
  let assert Ok(result) = maths.manhattan_distance([#(0.0, 1.0), #(0.0, 2.0)])
  result
  |> maths.is_close(3.0, 0.0, tol)
  |> should.be_true()

  maths.manhattan_distance([#(1.0, 4.0), #(2.0, 5.0), #(3.0, 6.0)])
  |> should.equal(Ok(9.0))

  maths.manhattan_distance([#(1.0, 2.0), #(2.0, 3.0)])
  |> should.equal(Ok(2.0))

  maths.manhattan_distance_with_weights([#(1.0, 2.0, 0.5), #(2.0, 3.0, 1.0)])
  |> should.equal(Ok(1.5))

  maths.manhattan_distance_with_weights([
    #(1.0, 4.0, 1.0),
    #(2.0, 5.0, 1.0),
    #(3.0, 6.0, 1.0),
  ])
  |> should.equal(Ok(9.0))

  maths.manhattan_distance_with_weights([
    #(1.0, 4.0, 1.0),
    #(2.0, 5.0, 2.0),
    #(3.0, 6.0, 3.0),
  ])
  |> should.equal(Ok(18.0))

  maths.manhattan_distance_with_weights([
    #(1.0, 4.0, -7.0),
    #(2.0, 5.0, -8.0),
    #(3.0, 6.0, -9.0),
  ])
  |> should.be_error()
}

pub fn minkowski_distance_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Test order < 1
  maths.minkowski_distance([#(0.0, 0.0), #(0.0, 0.0)], -1.0)
  |> should.be_error()

  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  let assert Ok(result) =
    maths.minkowski_distance([#(1.0, 1.0), #(1.0, 1.0)], 1.0)
  result
  |> maths.is_close(0.0, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    maths.minkowski_distance([#(0.0, 1.0), #(0.0, 1.0)], 10.0)
  result
  |> maths.is_close(1.0717734625362931, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    maths.minkowski_distance([#(0.0, 1.0), #(0.0, 1.0)], 100.0)
  result
  |> maths.is_close(1.0069555500567189, 0.0, tol)
  |> should.be_true()

  // Euclidean distance (p = 2)
  let assert Ok(result) =
    maths.minkowski_distance([#(0.0, 1.0), #(0.0, 2.0)], 2.0)
  result
  |> maths.is_close(2.23606797749979, 0.0, tol)
  |> should.be_true()

  // Manhattan distance (p = 1)
  let assert Ok(result) =
    maths.minkowski_distance([#(0.0, 1.0), #(0.0, 2.0)], 1.0)
  result
  |> maths.is_close(3.0, 0.0, tol)
  |> should.be_true()

  // Try different valid input
  let assert Ok(result) =
    maths.minkowski_distance([#(1.0, 4.0), #(2.0, 5.0), #(3.0, 6.0)], 4.0)
  result
  |> maths.is_close(3.9482220388574776, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    maths.minkowski_distance_with_weights(
      [#(1.0, 4.0, 1.0), #(2.0, 5.0, 1.0), #(3.0, 6.0, 1.0)],
      4.0,
    )
  result
  |> maths.is_close(3.9482220388574776, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    maths.minkowski_distance_with_weights(
      [#(1.0, 4.0, 1.0), #(2.0, 5.0, 2.0), #(3.0, 6.0, 3.0)],
      4.0,
    )
  result
  |> maths.is_close(4.6952537402198615, 0.0, tol)
  |> should.be_true()

  // Try invalid input with weights that are negative
  maths.minkowski_distance_with_weights(
    [#(1.0, 4.0, -7.0), #(2.0, 5.0, -8.0), #(3.0, 6.0, -9.0)],
    2.0,
  )
  |> should.be_error()
}

pub fn euclidean_distance_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Empty lists returns an error
  maths.euclidean_distance([])
  |> should.be_error()

  // Try with valid input (same as Minkowski distance with p = 2)
  let assert Ok(result) = maths.euclidean_distance([#(0.0, 1.0), #(0.0, 2.0)])
  result
  |> maths.is_close(2.23606797749979, 0.0, tol)
  |> should.be_true()

  // Try different valid input
  let assert Ok(result) =
    maths.euclidean_distance([#(1.0, 4.0), #(2.0, 5.0), #(3.0, 6.0)])
  result
  |> maths.is_close(5.196152422706632, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    maths.euclidean_distance_with_weights([
      #(1.0, 4.0, 1.0),
      #(2.0, 5.0, 1.0),
      #(3.0, 6.0, 1.0),
    ])
  result
  |> maths.is_close(5.196152422706632, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    maths.euclidean_distance_with_weights([
      #(1.0, 4.0, 1.0),
      #(2.0, 5.0, 2.0),
      #(3.0, 6.0, 3.0),
    ])
  result
  |> maths.is_close(7.3484692283495345, 0.0, tol)
  |> should.be_true()

  // Try invalid input with weights that are negative
  maths.euclidean_distance_with_weights([
    #(1.0, 4.0, -7.0),
    #(2.0, 5.0, -8.0),
    #(3.0, 6.0, -9.0),
  ])
  |> should.be_error()
}

fn statistics_test_cases() -> List(List(Float)) {
  [
    [-4.0, -1.0, 0.0, 7.0, 9.0],
    [1.0, 2.0, 4.0, 8.0],
    [
      1_000_000_000_000.0,
      1_000_000_000_001.0,
      1_000_000_000_002.0,
      1_000_000_000_007.0,
    ],
    // Try values separated by only one or two representable steps.
    [1.0, 1.0, 1.0000000000000002, 1.0000000000000004],
    [-1.0e16, -1.0, 1.0, 1.0e16],
    [-1.0e-40, 1.0e-40, 2.0e-40, 7.0e-40],
  ]
}

pub fn moment_test() {
  // An empty list returns an error
  []
  |> maths.moment(0)
  |> should.be_error()

  [1.0, 2.0, 3.0]
  |> maths.moment(-1)
  |> should.be_error()

  [2.0]
  |> maths.moment(0)
  |> should.equal(Ok(1.0))

  [2.0]
  |> maths.moment(1)
  |> should.equal(Ok(0.0))

  [2.0]
  |> maths.moment(2)
  |> should.equal(Ok(0.0))

  // 0th moment about the mean is 1.0 by definition
  [0.0, 1.0, 2.0, 3.0, 4.0]
  |> maths.moment(0)
  |> should.equal(Ok(1.0))

  // 1st moment about the mean is 0.0 by definition
  [0.0, 1.0, 2.0, 3.0, 4.0]
  |> maths.moment(1)
  |> should.equal(Ok(0.0))

  // 2nd moment about the mean
  [0.0, 1.0, 2.0, 3.0, 4.0]
  |> maths.moment(2)
  |> should.equal(Ok(2.0))
}

pub fn moment_consistency_test() {
  // Check that calculating both moments together gives exactly the same
  // skewness and kurtosis as calculating each moment separately.
  statistics_test_cases()
  |> list.each(fn(values) {
    [values, list.reverse(values)]
    |> list.each(fn(values) {
      let assert Ok(m2) = maths.moment(values, 2)
      let assert Ok(m3) = maths.moment(values, 3)
      let assert Ok(m4) = maths.moment(values, 4)
      let assert Ok(skewness_denominator) = float.power(m2, 1.5)
      let assert Ok(kurtosis_denominator) = float.power(m2, 2.0)

      maths.skewness(values)
      |> should.equal(Ok(m3 /. skewness_denominator))
      maths.kurtosis(values)
      |> should.equal(Ok(m4 /. kurtosis_denominator -. 3.0))
    })
  })
}

pub fn skewness_and_kurtosis_translation_test() {
  let values = [0.0, 1.0, 2.0, 7.0]
  let expected_skewness = maths.skewness(values)
  let expected_kurtosis = maths.kurtosis(values)

  // Check that adding a common offset leaves both results unchanged. All
  // values and their differences can still be represented exactly here.
  [1_000_000_000_000.0, -1_000_000_000_000.0]
  |> list.each(fn(offset) {
    let translated = list.map(values, fn(value) { value +. offset })
    maths.skewness(translated)
    |> should.equal(expected_skewness)
    maths.kurtosis(translated)
    |> should.equal(expected_kurtosis)
  })
}

pub fn mean_test() {
  // An empty list returns an error
  []
  |> maths.mean()
  |> should.be_error()

  // Valid input returns a result

  [5.0]
  |> maths.mean()
  |> should.equal(Ok(5.0))

  [1.0, 2.0, 3.0]
  |> maths.mean()
  |> should.equal(Ok(2.0))

  [-1.0, -2.0, -3.0]
  |> maths.mean()
  |> should.equal(Ok(-2.0))
}

pub fn mean_compensated_summation_test() {
  // Check that the small value is kept, regardless of the input order
  // Adding 1e-10 directly to 1e8 loses it, but the mean should be 1e-10 / 3
  // Use zero absolute tolerance so an incorrect result of zero does not pass
  [
    [100_000_000.0, 0.0000000001, -100_000_000.0],
    [100_000_000.0, -100_000_000.0, 0.0000000001],
    [0.0000000001, 100_000_000.0, -100_000_000.0],
    [0.0000000001, -100_000_000.0, 100_000_000.0],
    [-100_000_000.0, 100_000_000.0, 0.0000000001],
    [-100_000_000.0, 0.0000000001, 100_000_000.0],
  ]
  |> list.each(fn(values) {
    let assert Ok(actual) = maths.mean(values)
    actual
    |> maths.is_close(0.0000000001 /. 3.0, 0.00000000000001, 0.0)
    |> should.be_true()
  })

  maths.mean([0.1, 0.1, 0.1]) |> should.equal(Ok(0.1))

  // Try with values that are not evenly spread around zero
  // The last value is the next float above 50_000_000, so the sum is 2^-27
  // The mean should be 2^-27 / 3, not 1e-8 / 3 as the decimal suggests
  let assert Ok(actual) =
    maths.mean([-100_000_000.0, 50_000_000.0, 50_000_000.00000001])
  actual
  |> maths.is_close(0.000000002483526865641276, 0.00000000000001, 0.0)
  |> should.be_true()
}

pub fn mean_with_weights_test() {
  maths.mean_with_weights([])
  |> should.be_error()

  [#(1.0, 0.0), #(2.0, 0.0)]
  |> maths.mean_with_weights()
  |> should.be_error()

  [#(1.0, -1.0), #(2.0, 2.0)]
  |> maths.mean_with_weights()
  |> should.be_error()

  // Check that a negative weight is rejected even after zero-weighted values.
  [#(1.0, 0.0), #(2.0, -1.0)]
  |> maths.mean_with_weights()
  |> should.be_error()

  [#(3.0, 2.0)]
  |> maths.mean_with_weights()
  |> should.equal(Ok(3.0))

  // Should be (1 * 1 + 3 * 3) / (1 + 3) = 2.5.
  [#(1.0, 1.0), #(3.0, 3.0)]
  |> maths.mean_with_weights()
  |> should.equal(Ok(2.5))
}

pub fn mean_with_weights_equal_test() {
  // Check that equal weights give the same result as the ordinary mean.
  [
    [1.0, 2.0, 3.0],
    [-1.0, -2.0, -3.0],
    [-3.0, 1.0, 2.0],
    [1.0e-100, 2.0e-100, 3.0e-100],
    [1.0e16, 1.0, -1.0e16],
  ]
  |> list.each(fn(values) {
    let assert Ok(expected) = maths.mean(values)
    let assert Ok(actual) =
      values
      |> list.map(fn(value) { #(value, 1.0) })
      |> maths.mean_with_weights()
    assert_close(actual, expected)
  })
}

pub fn mean_with_weights_scaled_test() {
  // Check that multiplying all weights by the same positive number does not
  // change the mean. The weights do not need to sum to one.
  [1.0e-50, 0.5, 1.0, 10.0, 1.0e50]
  |> list.each(fn(scale) {
    let assert Ok(actual) =
      [#(1.0, scale), #(3.0, 3.0 *. scale)]
      |> maths.mean_with_weights()
    assert_close(actual, 2.5)
  })
}

pub fn mean_with_weights_zero_test() {
  // Check that zero-weighted values are ignored, including when choosing the
  // point around which to sum. A distant value should not hide the small ones.
  let assert Ok(actual) =
    [#(1.0e100, 0.0), #(1.0e-20, 1.0), #(2.0e-20, 1.0)]
    |> maths.mean_with_weights()
  assert_close(actual, 1.5e-20)

  [#(2.0, 1.0), #(-1.0e100, 0.0)]
  |> maths.mean_with_weights()
  |> should.equal(Ok(2.0))
}

pub fn mean_with_weights_signed_zero_test() {
  // Both signs of zero mean that the value has no weight in the mean.
  [0.0, -0.0]
  |> list.each(fn(weight) {
    maths.mean_with_weights([#(3.0, weight)])
    |> should.be_error()

    maths.mean_with_weights([#(3.0, weight), #(4.0, 1.0)])
    |> should.equal(Ok(4.0))

    maths.mean_with_weights([#(3.0, weight), #(4.0, -1.0)])
    |> should.be_error()
  })
}

pub fn mean_with_weights_cancellation_test() {
  // Check that the middle term is kept when the larger terms cancel.
  // Should be (1e16 + 2 - 1e16) / 4 = 0.5.
  [#(1.0e16, 1.0), #(1.0, 2.0), #(-1.0e16, 1.0)]
  |> maths.mean_with_weights()
  |> should.equal(Ok(0.5))

  // Try with both small values and small weights. Their products still fit
  // within the supported numeric range.
  let assert Ok(actual) =
    [#(1.0e-200, 1.0e-100), #(3.0e-200, 3.0e-100)]
    |> maths.mean_with_weights()
  assert_close(actual, 2.5e-200)
}

pub fn mean_with_weights_translation_test() {
  // Check that a common offset does not hide the differences between values.
  [
    #(1_000_000_000_000.0, 1.0),
    #(1_000_000_000_001.0, 2.0),
    #(1_000_000_000_003.0, 1.0),
  ]
  |> maths.mean_with_weights()
  |> should.equal(Ok(1_000_000_000_001.25))

  // These are adjacent floats. The weighted mean rounds to the second one.
  [#(1.0, 1.0), #(1.0000000000000002, 3.0)]
  |> maths.mean_with_weights()
  |> should.equal(Ok(1.0000000000000002))
}

pub fn mean_with_weights_unequal_test() {
  // Check that a small result is kept when most of the weight is on the
  // smaller value. Both terms contribute 1e-20 to the weighted sum.
  let assert Ok(positive) =
    [#(1.0e-20, 1.0), #(1.0, 1.0e-20)]
    |> maths.mean_with_weights()
  assert_close(positive, 2.0e-20)

  // Try with negative values as well, including the opposite list ordering.
  let assert Ok(negative) =
    [#(-1.0, 1.0e-20), #(-1.0e-20, 1.0)]
    |> maths.mean_with_weights()
  assert_close(negative, -2.0e-20)

  // Try with a small contribution from the more distant value as well.
  // Should be approximately 1e-8 + 1e8 * 1e-20 = 1.0001e-8.
  let assert Ok(positive) =
    [#(1.0e-8, 1.0), #(1.0e8, 1.0e-20)]
    |> maths.mean_with_weights()
  assert_close(positive, 1.0001e-8)

  let assert Ok(negative) =
    [#(-1.0e-8, 1.0), #(-1.0e8, 1.0e-20)]
    |> maths.mean_with_weights()
  assert_close(negative, -1.0001e-8)
}

pub fn harmonic_mean_test() {
  // An empty list returns an error
  []
  |> maths.harmonic_mean()
  |> should.be_error()

  [1.0, 2.0, 0.0]
  |> maths.harmonic_mean()
  |> should.equal(Ok(0.0))

  [0.0, -1.0]
  |> maths.harmonic_mean()
  |> should.be_error()

  [-1.0, 0.0]
  |> maths.harmonic_mean()
  |> should.be_error()

  // List with negative numbers returns an error
  [-1.0, -3.0, -6.0]
  |> maths.harmonic_mean()
  |> should.be_error()

  // Valid input returns a result
  [4.0]
  |> maths.harmonic_mean()
  |> should.equal(Ok(4.0))

  [1.0, 3.0, 6.0]
  |> maths.harmonic_mean()
  |> should.equal(Ok(2.0))
}

pub fn geometric_mean_test() {
  // An empty list returns an error
  []
  |> maths.geometric_mean()
  |> should.be_error()

  // List with negative numbers returns an error
  [-1.0, -3.0, -6.0]
  |> maths.geometric_mean()
  |> should.be_error()

  // Valid input returns a result
  [5.0]
  |> maths.geometric_mean()
  |> should.equal(Ok(5.0))

  [1.0, 2.0, 0.0]
  |> maths.geometric_mean()
  |> should.equal(Ok(0.0))

  [0.0, -1.0]
  |> maths.geometric_mean()
  |> should.be_error()

  [-1.0, 0.0]
  |> maths.geometric_mean()
  |> should.be_error()

  [1.0, 3.0, 9.0]
  |> maths.geometric_mean()
  |> should.equal(Ok(3.0))
}

pub fn harmonic_and_geometric_mean_signed_zero_test() {
  // A zero value makes these means zero, but negative values are still invalid.
  [maths.harmonic_mean, maths.geometric_mean]
  |> list.each(fn(mean) {
    [0.0, -0.0]
    |> list.each(fn(zero) {
      [[zero], [zero, 2.0], [2.0, zero]]
      |> list.each(fn(values) {
        mean(values)
        |> should.equal(Ok(0.0))
      })

      [[zero, -1.0], [-1.0, zero]]
      |> list.each(fn(values) {
        mean(values)
        |> should.be_error()
      })
    })
  })
}

pub fn median_test() {
  // An empty list returns an error
  []
  |> maths.median()
  |> should.be_error()

  // A single-element list returns the element itself
  [42.0]
  |> maths.median()
  |> should.equal(Ok(42.0))

  // A two-element list returns the average of the two elements
  [10.0, 20.0]
  |> maths.median()
  |> should.equal(Ok(15.0))

  // An odd-length list returns the middle element
  [1.0, 3.0, 5.0]
  |> maths.median()
  |> should.equal(Ok(3.0))

  // An even-length list returns the average of the middle two elements
  [1.0, 2.0, 3.0, 4.0]
  |> maths.median()
  |> should.equal(Ok(2.5))

  // Make sure an unsorted list is sorted before calculating the median
  [9.0, 1.0, 4.0, 2.0, 8.0]
  |> maths.median()
  |> should.equal(Ok(4.0))

  [8.0, 2.0, 4.0, 1.0, 9.0]
  |> maths.median()
  |> should.equal(Ok(4.0))

  [4.0, 8.0, 9.0, 2.0, 1.0]
  |> maths.median()
  |> should.equal(Ok(4.0))
}

pub fn variance_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)
  // Degrees of freedom
  let ddof = 1

  // An empty list returns an error
  []
  |> maths.variance(ddof)
  |> should.be_error()

  // Valid input returns a result
  [1.0, 2.0, 3.0]
  |> maths.variance(ddof)
  |> should.equal(Ok(1.0))

  // Population variance (ddof = 0): The variance of [1, 2, 3] is 2/3
  let assert Ok(v0) = maths.variance([1.0, 2.0, 3.0], 0)
  v0
  |> maths.is_close(0.6666666666666666, 0.0, tol)
  |> should.be_true()

  // Try a constant list: variance should be 0 for any 0 <= ddof < n
  maths.variance([5.0, 5.0, 5.0], 0) |> should.equal(Ok(0.0))
  maths.variance([5.0, 5.0, 5.0], 1) |> should.equal(Ok(0.0))
  maths.variance([5.0, 5.0, 5.0], 2) |> should.equal(Ok(0.0))

  // Try a constant list with decimal values: variance should still be zero
  maths.variance([0.1, 0.1, 0.1], 0)
  |> should.equal(Ok(0.0))

  // Check that adding 1e12 to [1, 2, 3] does not change the sample variance
  // Should still be equal to 1, even though the values are now close together
  // compared to their mean
  let assert Ok(offset_variance) =
    maths.variance(
      [1_000_000_000_001.0, 1_000_000_000_002.0, 1_000_000_000_003.0],
      1,
    )
  offset_variance
  |> maths.is_close(1.0, 0.0, tol)
  |> should.be_true()
  // Single element, ddof 0: population variance should be 0
  maths.variance([42.0], 0) |> should.equal(Ok(0.0))
  // Single element, ddof 1: population variance should be undefined
  maths.variance([42.0], 1) |> should.be_error()
  maths.variance([42.0], 2) |> should.be_error()

  // Negative ddof -> Error
  maths.variance([1.0, 2.0], -1) |> should.be_error()

  // Test if we actually get an error when: ddof == n
  maths.variance([1.0, 2.0, 3.0], 3) |> should.be_error()

  // Test if we actually get an error when: ddof > n 
  // (denominator is negative, which is invalid)
  maths.variance([1.0, 2.0, 3.0], 4) |> should.be_error()
}

pub fn variance_domain_test() {
  // Check that all three functions reject invalid degrees of freedom.
  [#([], 0), #([1.0], -1), #([1.0], 1), #([1.0, 2.0], 3)]
  |> list.each(fn(test_case) {
    let #(values, ddof) = test_case
    maths.variance(values, ddof) |> should.be_error()
    maths.standard_deviation(values, ddof) |> should.be_error()
    maths.zscore(values, ddof) |> should.be_error()
  })

  // A constant sample has valid zero variance and standard deviation, but
  // z-scores are undefined because they would involve division by zero.
  [#([0.1], 0), #([0.1, 0.1, 0.1], 0), #([0.1, 0.1, 0.1], 2)]
  |> list.each(fn(test_case) {
    let #(values, ddof) = test_case
    maths.variance(values, ddof) |> should.equal(Ok(0.0))
    maths.standard_deviation(values, ddof) |> should.equal(Ok(0.0))
    maths.zscore(values, ddof) |> should.be_error()
  })
}

pub fn variance_consistency_test() {
  statistics_test_cases()
  |> list.each(fn(values) {
    [0, 1, list.length(values) - 1]
    |> list.each(fn(ddof) {
      let assert Ok(variance) = maths.variance(values, ddof)
      let assert Ok(expected_stdev) = float.square_root(variance)
      maths.standard_deviation(values, ddof)
      |> should.equal(Ok(expected_stdev))

      // Check that z-scores retain every observation and have unit variance
      // when the same degrees of freedom are used.
      let assert Ok(scores) = maths.zscore(values, ddof)
      list.length(scores) |> should.equal(list.length(values))
      let assert Ok(score_variance) = maths.variance(scores, ddof)
      score_variance
      |> maths.is_close(1.0, 1.0e-12, 0.0)
      |> should.be_true()
    })
  })
}

pub fn standard_deviation_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Degrees of freedom
  let ddof = 1

  // An empty list returns an error
  []
  |> maths.standard_deviation(ddof)
  |> should.be_error()

  // Valid input returns a result
  [1.0, 2.0, 3.0]
  |> maths.standard_deviation(ddof)
  |> should.equal(Ok(1.0))

  // Population stdev (ddof = 0) is sqrt(2/3)
  let assert Ok(s0) = maths.standard_deviation([1.0, 2.0, 3.0], 0)
  s0
  |> maths.is_close(0.816496580927726, 0.0, tol)
  |> should.be_true()

  // Corrected stdev (ddof = 1) is sqrt(1/3)
  let assert Ok(s1) = maths.standard_deviation([1.0, 1.0, 2.0, 2.0], 1)
  s1
  |> maths.is_close(0.5773502691896257, 0.0, tol)
  |> should.be_true()

  // Try a constant list: standard deviation should be 0 for any 0 <= ddof < n
  maths.standard_deviation([5.0, 5.0, 5.0], 0) |> should.equal(Ok(0.0))
  maths.standard_deviation([5.0, 5.0, 5.0], 1) |> should.equal(Ok(0.0))

  // Single element: population stdev 0
  maths.standard_deviation([42.0], 0) |> should.equal(Ok(0.0))
  // Single element, ddof 1: corrected stdev should be undefined
  maths.standard_deviation([42.0], 1) |> should.be_error()
  maths.standard_deviation([42.0], 2) |> should.be_error()

  // Negative ddof -> Error
  maths.standard_deviation([1.0, 2.0], -1) |> should.be_error()

  // Test if we actually get an error when: ddof == n
  maths.standard_deviation([1.0, 2.0, 3.0], 3) |> should.be_error()

  // Test if we actually get an error when: ddof > n 
  // (denominator is negative, which is invalid)
  maths.standard_deviation([1.0, 2.0, 3.0], 4) |> should.be_error()
}

pub fn adjacent_float_statistics_test() {
  // Try with 1 and the next float above it, which is 1 + 2^-52
  // The mean is halfway between them and cannot be represented exactly
  // The population variance should still be (spacing / 2)^2
  // Use zero absolute tolerance so an incorrect result of zero does not pass
  let low = 1.0
  let high = 1.0000000000000002
  let spacing = high -. low
  let half_spacing = spacing /. 2.0
  let expected_variance = spacing *. spacing /. 4.0
  [[low, high], [high, low]]
  |> list.each(fn(values) {
    let assert Ok(population_variance) = maths.variance(values, 0)
    population_variance
    |> maths.is_close(expected_variance, 0.00000000000001, 0.0)
    |> should.be_true()

    population_variance |> should.equal(half_spacing *. half_spacing)

    let assert Ok(sample_variance) = maths.variance(values, 1)
    sample_variance
    |> maths.is_close(2.0 *. expected_variance, 0.00000000000001, 0.0)
    |> should.be_true()

    let assert Ok(stdev) = maths.standard_deviation(values, 0)
    stdev
    |> maths.is_close(spacing /. 2.0, 0.00000000000001, 0.0)
    |> should.be_true()

    stdev |> should.equal(half_spacing)

    let assert Ok(second_moment) = maths.moment(values, 2)
    second_moment
    |> maths.is_close(expected_variance, 0.00000000000001, 0.0)
    |> should.be_true()
    maths.moment(values, 3) |> should.equal(Ok(0.0))
  })

  // Using only the rounded mean would give z-scores of [0, 2]
  maths.zscore([low, high], 0) |> should.equal(Ok([-1.0, 1.0]))
  maths.zscore([high, low], 0) |> should.equal(Ok([1.0, -1.0]))

  // Should give the same results as [0, 0, 1] and [0, 0, 0, 1]
  // Population skewness = 1/sqrt(2), excess kurtosis = -2/3
  let assert Ok(skewness) = maths.skewness([low, low, high])
  skewness
  |> maths.is_close(0.7071067811865475, 0.00000000000001, 0.0)
  |> should.be_true()
  let assert Ok(kurtosis) = maths.kurtosis([low, low, low, high])
  kurtosis
  |> maths.is_close(-0.6666666666666666, 0.00000000000001, 0.0)
  |> should.be_true()
}

pub fn constant_decimal_statistics_test() {
  // Try constant lists with decimals that cannot be represented exactly
  // The variance should still be zero since all values in each list are equal
  [[0.1, 0.1, 0.1], [0.1, 0.1, 0.1, 0.1, 0.1, 0.1], [-0.3, -0.3, -0.3, -0.3]]
  |> list.each(fn(values) {
    maths.moment(values, 2) |> should.equal(Ok(0.0))
    maths.moment(values, 3) |> should.equal(Ok(0.0))
    maths.moment(values, 4) |> should.equal(Ok(0.0))
    maths.variance(values, 0) |> should.equal(Ok(0.0))
    maths.standard_deviation(values, 1) |> should.equal(Ok(0.0))
    maths.skewness(values) |> should.be_error()
    maths.kurtosis(values) |> should.be_error()
    maths.zscore(values, 0) |> should.be_error()
  })
}

pub fn kurtosis_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // An empty list returns an error
  []
  |> maths.kurtosis()
  |> should.be_error()

  // To calculate kurtosis at least four values are needed, so
  // test that we receive an error with list sizes 1, 2, and 3.
  [1.0]
  |> maths.kurtosis()
  |> should.be_error()

  [1.0, 2.0]
  |> maths.kurtosis()
  |> should.be_error()

  [1.0, 2.0, 3.0]
  |> maths.kurtosis()
  |> should.be_error()

  [1.0, 2.0, 3.0, 4.0]
  |> maths.kurtosis()
  |> should.equal(Ok(-1.36))

  // Try with a homogeneous list (variance is zero, so kurtosis is undefined)
  [1.0, 1.0, 1.0, 1.0]
  |> maths.kurtosis()
  |> should.be_error()

  // Try with another non-homogeneous list
  let assert Ok(result) =
    [1.0, 1.0, 1.0, 2.0]
    |> maths.kurtosis()
  result
  |> maths.is_close(-0.666666666666666, 0.0, tol)
  |> should.be_true()

  // Try with a larger input list
  let assert Ok(result) =
    [6.0, 7.0, 5.0, 7.0, 5.0, 4.0, 4.0, 6.0, 1.0, 3.0, 2.0, 8.0]
    |> maths.kurtosis()
  result
  |> maths.is_close(-0.8548263591730101, 0.0, tol)
  |> should.be_true()
}

pub fn skewness_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // An empty list returns an error
  []
  |> maths.skewness()
  |> should.be_error()

  // To calculate skewness at least three values are needed, so
  // test that we receive an error with list of size 1, 2, 3.
  [1.0]
  |> maths.skewness()
  |> should.be_error()

  [1.0, 2.0]
  |> maths.skewness()
  |> should.be_error()

  // No skewness (zero skewness)
  [1.0, 2.0, 3.0]
  |> maths.skewness()
  |> should.equal(Ok(0.0))

  [1.0, 2.0, 3.0, 4.0]
  |> maths.skewness()
  |> should.equal(Ok(0.0))

  [1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 3.0, 3.0, 4.0]
  |> maths.skewness()
  |> should.equal(Ok(0.6))

  // Try with a homogeneous list (variance is zero, so skewness is undefined)
  [1.0, 1.0, 1.0, 1.0]
  |> maths.skewness()
  |> should.be_error()

  // Try with another non-homogeneous list
  let assert Ok(result) =
    [1.0, 1.0, 1.0, 2.0]
    |> maths.skewness()
  result
  |> maths.is_close(1.1547005383792515, 0.0, tol)
  |> should.be_true()

  // Try with a larger input list
  let assert Ok(result) =
    [6.0, 7.0, 5.0, 7.0, 5.0, 4.0, 4.0, 6.0, 1.0, 3.0, 2.0, 8.0]
    |> maths.skewness()
  result
  |> maths.is_close(-0.3078992452957464, 0.0, tol)
  |> should.be_true()
}

pub fn percentile_test() {
  // An empty list returns an error
  []
  |> maths.percentile(40)
  |> should.be_error()

  // Percentile 0 (minimum value)
  [15.0, 20.0, 35.0, 40.0, 50.0]
  |> maths.percentile(0)
  |> should.equal(Ok(15.0))

  // Calculate 40th percentile
  [15.0, 20.0, 35.0, 40.0, 50.0]
  |> maths.percentile(40)
  |> should.equal(Ok(29.0))

  // Percentile 100 (maximum value)
  [15.0, 20.0, 35.0, 40.0, 50.0]
  |> maths.percentile(100)
  |> should.equal(Ok(50.0))

  // Percentile 40 (interpolated value)
  [15.0, 20.0, 35.0, 40.0, 50.0]
  |> maths.percentile(40)
  |> should.equal(Ok(29.0))

  // Percentile for a single-element list (valid percentiles return the element)
  [25.0]
  |> maths.percentile(0)
  |> should.equal(Ok(25.0))

  [25.0]
  |> maths.percentile(50)
  |> should.equal(Ok(25.0))

  [25.0]
  |> maths.percentile(100)
  |> should.equal(Ok(25.0))

  [25.0]
  |> maths.percentile(-10)
  |> should.be_error()

  [25.0]
  |> maths.percentile(110)
  |> should.be_error()

  // Percentile 50 (median) for an even-length list
  [10.0, 20.0, 30.0, 40.0]
  |> maths.percentile(50)
  // Interpolates between 20.0 and 30.0
  |> should.equal(Ok(25.0))

  // Percentile 50 (median) for an odd-length list
  [10.0, 20.0, 30.0, 40.0, 50.0]
  |> maths.percentile(50)
  // Middle value
  |> should.equal(Ok(30.0))

  // Percentile 25 (lower quartile)
  [10.0, 20.0, 30.0, 40.0, 50.0]
  |> maths.percentile(25)
  |> should.equal(Ok(20.0))

  // Percentile 75 (upper quartile)
  [10.0, 20.0, 30.0, 40.0, 50.0]
  |> maths.percentile(75)
  |> should.equal(Ok(40.0))

  // Percentile for a two-element list (interpolation)
  [10.0, 20.0]
  |> maths.percentile(50)
  // Interpolates between 10.0 and 20.0
  |> should.equal(Ok(15.0))

  // Percentile outside valid range (negative percentile)
  [10.0, 20.0, 30.0]
  |> maths.percentile(-10)
  |> should.be_error()

  // Percentile outside valid range (greater than 100)
  [10.0, 20.0, 30.0]
  |> maths.percentile(110)
  |> should.be_error()

  // Percentile 0 and 100 for an unsorted list (valid result after sorting)
  [50.0, 20.0, 40.0, 10.0, 30.0]
  |> maths.percentile(0)
  // Minimum after sorting
  |> should.equal(Ok(10.0))

  [50.0, 20.0, 40.0, 10.0, 30.0]
  |> maths.percentile(100)
  // Maximum after sorting
  |> should.equal(Ok(50.0))
}

pub fn quantile_invalid_input_test() {
  maths.quantile([], 0.5)
  |> should.be_error()

  // Check that invalid quantiles also return an error for a list with one value
  [[], [1.0], [1.0, 2.0, 3.0]]
  |> list.each(fn(values) {
    maths.quantile(values, -0.01)
    |> should.be_error()

    maths.quantile(values, 1.01)
    |> should.be_error()
  })
}

pub fn quantile_single_value_test() {
  [0.0, 0.025, 0.5, 0.975, 1.0]
  |> list.each(fn(q) {
    maths.quantile([0.1], q)
    |> should.equal(Ok(0.1))
  })
}

pub fn quantile_signed_zero_test() {
  // Both signs of zero select the first value in the sorted list.
  [0.0, -0.0]
  |> list.each(fn(q) {
    maths.quantile([4.0, 1.0, 3.0, 2.0], q)
    |> should.equal(Ok(1.0))
  })
}

pub fn quantile_interpolation_test() {
  // The zero-based rank is 4 * 0.975 = 3.9, so the result should be
  // 30 + (40 - 30) * 0.9 = 39 (the 97.5th percentile)
  maths.quantile([0.0, 10.0, 20.0, 30.0, 40.0], 0.975)
  |> should.equal(Ok(39.0))

  // Check that the input is sorted before finding the quantile
  let values = [5.0, 1.0, 4.0, 2.0, 3.0]
  [#(0.0, 1.0), #(0.25, 2.0), #(0.5, 3.0), #(0.75, 4.0), #(1.0, 5.0)]
  |> list.each(fn(test_case) {
    let #(q, expected) = test_case
    maths.quantile(values, q)
    |> should.equal(Ok(expected))
  })

  maths.quantile([4.0, 1.0, 3.0, 2.0], 0.5)
  |> should.equal(Ok(2.5))
}

pub fn quantile_percentile_agreement_test() {
  // Check that whole-number percentiles use the same interpolation
  let values = [0.1, -3.0, 6.25, 1.0, -0.5, 12.0]
  int.range(0, 101, [], list.prepend)
  |> list.each(fn(n) {
    maths.quantile(values, int.to_float(n) /. 100.0)
    |> should.equal(maths.percentile(values, n))
  })
}

pub fn quantile_constant_values_test() {
  // Check that interpolation does not change equal values, including decimals
  [0.1, -0.1, 0.3]
  |> list.each(fn(value) {
    [0.0, 0.025, 0.3, 0.5, 0.975, 1.0]
    |> list.each(fn(q) {
      maths.quantile([value, value, value, value], q)
      |> should.equal(Ok(value))
    })
  })
}

pub fn quantile_close_values_test() {
  // Check that a large common offset does not lose the small difference
  maths.quantile([1_000_000_000_000.0, 1_000_000_000_001.0], 0.25)
  |> should.equal(Ok(1_000_000_000_000.25))

  // These are adjacent floating-point values. The quarter and three-quarter
  // points should round to the lower and upper values, respectively
  let lower = 1.0
  let upper = 1.0000000000000002
  [#(0.0, lower), #(0.25, lower), #(0.75, upper), #(1.0, upper)]
  |> list.each(fn(test_case) {
    let #(q, expected) = test_case
    maths.quantile([upper, lower], q)
    |> should.equal(Ok(expected))
  })
}

pub fn quantile_near_endpoint_test() {
  // These quantiles are 1 - 2^-53 and 2^-53. Check that calculating close to
  // either endpoint does not lose a small, non-zero result. The expected values
  // were calculated from the exact Float inputs using 90-digit Decimal arithmetic
  let assert Ok(near_upper) =
    maths.quantile([-100_000_000.0, 1.0e-8], 0.9999999999999999)
  maths.is_close(near_upper, -1.1022302462515662e-9, 2.0e-15, 0.0)
  |> should.be_true()

  let assert Ok(near_lower) =
    maths.quantile([-1.0e-8, 100_000_000.0], 1.1102230246251565e-16)
  maths.is_close(near_lower, 1.1022302462515662e-9, 2.0e-15, 0.0)
  |> should.be_true()
}

pub fn quantile_midpoint_across_zero_test() {
  // The next float above 1 is 1 + 2^-52. Its midpoint with -1 is 2^-53.
  // Subtracting the endpoints first can lose this small remainder.
  let high = 1.0000000000000002
  let midpoint = 1.1102230246251565e-16
  [#([-1.0, high], midpoint), #([0.0 -. high, 1.0], 0.0 -. midpoint)]
  |> list.each(fn(test_case) {
    let #(values, expected) = test_case
    [values, list.reverse(values)]
    |> list.each(fn(values) {
      maths.quantile(values, 0.5)
      |> should.equal(Ok(expected))
      maths.percentile(values, 50)
      |> should.equal(Ok(expected))
      maths.median(values)
      |> should.equal(Ok(expected))
      let assert Ok(#(_, q2, _)) = maths.quartiles(values)
      q2 |> should.equal(expected)
    })
  })

  // A midpoint can also fall at the first or third quartile, not only the median
  maths.quantile([-1.0, high, 3.0], 0.25)
  |> should.equal(Ok(midpoint))
  maths.quantile([-3.0, 0.0 -. high, 1.0], 0.75)
  |> should.equal(Ok(0.0 -. midpoint))
}

pub fn zscore_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // An empty list returns an error
  []
  // Use degrees of freedom = 1
  |> maths.zscore(1)
  |> should.be_error()

  [1.0, 2.0, 3.0]
  // Use degrees of freedom = 1
  |> maths.zscore(1)
  |> should.equal(Ok([-1.0, 0.0, 1.0]))

  // A single-element list should return an error
  [42.0]
  |> maths.zscore(1)
  |> should.be_error()

  // A typical case with multiple values
  [1.0, 2.0, 3.0]
  |> maths.zscore(1)
  |> should.equal(Ok([-1.0, 0.0, 1.0]))

  // Degrees of freedom = 0 (population standard deviation)
  // Mean = 2, variance = 2/3, so the scores are [-sqrt(3/2), 0, sqrt(3/2)]
  let assert Ok(zscores) =
    [1.0, 2.0, 3.0]
    |> maths.zscore(0)

  zscores |> list.length() |> should.equal(3)
  maths.all_close(
    list.zip(zscores, [-1.224744871391589, 0.0, 1.224744871391589]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Handling negative degrees of freedom (invalid input)
  [1.0, 2.0, 3.0]
  |> maths.zscore(-1)
  |> should.be_error()

  // A list with all identical values should return an error because
  // standardized scores are not meaningful when stdev = 0
  [5.0, 5.0, 5.0]
  |> maths.zscore(1)
  |> should.be_error()

  // A list with negative and positive values
  [-2.0, 0.0, 2.0]
  |> maths.zscore(1)
  |> should.equal(Ok([-1.0, 0.0, 1.0]))

  // A list with fractional values
  [1.5, 2.5, 3.5]
  |> maths.zscore(1)
  |> should.equal(Ok([-1.0, 0.0, 1.0]))
}

pub fn quartiles_test() {
  // An empty list returns an error
  []
  |> maths.quartiles()
  |> should.be_error()

  // A single-element list returns the element for all three quartiles
  [42.0]
  |> maths.quartiles()
  |> should.equal(Ok(#(42.0, 42.0, 42.0)))

  // A two-element list interpolates all three quartiles
  [10.0, 20.0]
  |> maths.quartiles()
  |> should.equal(Ok(#(12.5, 15.0, 17.5)))

  // A valid input with an odd number of elements
  [1.0, 2.0, 3.0, 4.0, 5.0]
  |> maths.quartiles()
  |> should.equal(Ok(#(2.0, 3.0, 4.0)))

  // A valid input with an even number of elements
  [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]
  |> maths.quartiles()
  |> should.equal(Ok(#(2.25, 3.5, 4.75)))

  // Make sure an unsorted list is sorted before calculating the quartiles
  [9.0, 1.0, 4.0, 2.0, 8.0, 3.0, 7.0]
  |> maths.quartiles()
  |> should.equal(Ok(#(2.5, 4.0, 7.5)))

  // Quartiles mirror the 25th, 50th, and 75th percentiles
  let arr = [10.0, 20.0, 30.0, 40.0, 50.0]
  let assert Ok(q1) = maths.percentile(arr, 25)
  let assert Ok(q2) = maths.percentile(arr, 50)
  let assert Ok(q3) = maths.percentile(arr, 75)

  arr
  |> maths.quartiles()
  |> should.equal(Ok(#(q1, q2, q3)))
}

pub fn quartiles_quantile_agreement_test() {
  maths.quartiles([]) |> should.be_error()
  maths.interquartile_range([]) |> should.be_error()

  // Check that sharing the sorted input gives the same values as separate calls
  [
    [0.1],
    [0.1, 0.1, 0.1, 0.1],
    [5.0, -3.0, 0.1, 6.25, 0.1, 12.0],
    [-1.0, 1.0000000000000002, 3.0],
    [-3.0, -1.0000000000000002, 1.0],
    [1.0000000000000002, 1.0],
    [1_000_000_000_003.0, 1_000_000_000_000.0, 1_000_000_000_001.0],
  ]
  |> list.each(fn(values) {
    let assert Ok(q1) = maths.quantile(values, 0.25)
    let assert Ok(q2) = maths.quantile(values, 0.5)
    let assert Ok(q3) = maths.quantile(values, 0.75)
    maths.quartiles(values) |> should.equal(Ok(#(q1, q2, q3)))
    maths.interquartile_range(values) |> should.equal(Ok(q3 -. q1))
    maths.quartiles(list.reverse(values)) |> should.equal(Ok(#(q1, q2, q3)))
    maths.interquartile_range(list.reverse(values))
    |> should.equal(Ok(q3 -. q1))
  })
}

pub fn interquartile_range_test() {
  // An empty list returns an error
  []
  |> maths.interquartile_range()
  |> should.be_error()

  // A single-element list has zero interquartile range
  [42.0]
  |> maths.interquartile_range()
  |> should.equal(Ok(0.0))

  // Try a two-element list
  [10.0, 20.0]
  |> maths.interquartile_range()
  // Q1 = 12.5, Q3 = 17.5, IQR = Q3 - Q1 = 5.0
  |> should.equal(Ok(5.0))

  // A valid input with an odd number of elements
  [1.0, 2.0, 3.0, 4.0, 5.0]
  |> maths.interquartile_range()
  // Q1 = 2.0, Q3 = 4.0, IQR = Q3 - Q1 = 2.0
  |> should.equal(Ok(2.0))

  // A valid input with an even number of elements
  [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]
  |> maths.interquartile_range()
  // Q1 = 2.25, Q3 = 4.75, IQR = Q3 - Q1 = 2.5
  |> should.equal(Ok(2.5))

  // Make sure an unsorted list is sorted before calculating the IQR
  [9.0, 1.0, 4.0, 2.0, 8.0, 3.0, 7.0]
  |> maths.interquartile_range()
  // Sorted: [1.0, 2.0, 3.0, 4.0, 7.0, 8.0, 9.0], IQR = 7.5 - 2.5 = 5.0
  |> should.equal(Ok(5.0))

  // A list with duplicates still computes the correct IQR
  [1.0, 2.0, 2.0, 3.0, 3.0, 4.0, 5.0]
  |> maths.interquartile_range()
  // Q1 = 2.0, Q3 = 3.5, IQR = Q3 - Q1 = 1.5
  |> should.equal(Ok(1.5))

  // A list with all identical elements should return IQR = 0.0
  [5.0, 5.0, 5.0, 5.0, 5.0]
  |> maths.interquartile_range()
  // Q1 = 5.0, Q3 = 5.0, IQR = Q3 - Q1 = 0.0
  |> should.equal(Ok(0.0))
}

pub fn covariance_domain_test() {
  maths.covariance([], 0)
  |> should.be_error()

  maths.covariance([#(1.0, 2.0), #(3.0, 4.0)], -1)
  |> should.be_error()

  maths.covariance([#(1.0, 2.0), #(3.0, 4.0)], 2)
  |> should.be_error()

  maths.covariance([#(1.0, 2.0), #(3.0, 4.0)], 3)
  |> should.be_error()

  maths.covariance([#(1.0, 2.0)], 1)
  |> should.be_error()

  maths.covariance([#(1.0, 2.0)], 0)
  |> should.equal(Ok(0.0))
}

pub fn covariance_test() {
  let pairs = [#(1.0, 2.0), #(2.0, 4.0), #(3.0, 6.0)]

  // Check sample and population covariance. The sum of products of the
  // deviations is 4, divided by n - 1 = 2 or n = 3, respectively.
  maths.covariance(pairs, 1)
  |> should.equal(Ok(2.0))

  let assert Ok(population) = maths.covariance(pairs, 0)
  assert_close(population, 4.0 /. 3.0)

  // Try with a negative relationship between the two samples.
  [#(1.0, 6.0), #(2.0, 4.0), #(3.0, 2.0)]
  |> maths.covariance(1)
  |> should.equal(Ok(-2.0))

  // Check that a constant sample gives zero covariance, unlike correlation.
  [#(2.0, 1.0), #(2.0, 3.0), #(2.0, 4.0)]
  |> maths.covariance(1)
  |> should.equal(Ok(0.0))

  [#(1.0, 2.0), #(3.0, 2.0), #(4.0, 2.0)]
  |> maths.covariance(0)
  |> should.equal(Ok(0.0))
}

pub fn covariance_self_test() {
  // Check that the covariance of a sample with itself equals its variance.
  [
    [1.0, 2.0, 3.0],
    [1.0e-100, 2.0e-100, 3.0e-100],
    [1_000_000_000_000.0, 1_000_000_000_001.0, 1_000_000_000_003.0],
    [1.0, 1.0000000000000002],
  ]
  |> list.each(fn(values) {
    [0, 1]
    |> list.each(fn(ddof) {
      let assert Ok(expected) = maths.variance(values, ddof)
      let assert Ok(actual) =
        values
        |> list.map(fn(value) { #(value, value) })
        |> maths.covariance(ddof)
      assert_close(actual, expected)
    })
  })
}

pub fn covariance_symmetry_and_translation_test() {
  let pairs = [#(1.0, 4.0), #(2.0, 2.0), #(4.0, 1.0)]
  let assert Ok(expected) = maths.covariance(pairs, 1)

  // Check that swapping the samples or adding a separate common offset to
  // each sample does not change the result.
  let assert Ok(swapped) =
    pairs
    |> list.map(fn(pair) { #(pair.1, pair.0) })
    |> maths.covariance(1)
  assert_close(swapped, expected)

  let assert Ok(translated) =
    pairs
    |> list.map(fn(pair) { #(pair.0 +. 1000.0, pair.1 -. 2000.0) })
    |> maths.covariance(1)
  assert_close(translated, expected)
}

pub fn covariance_adjacent_floats_test() {
  // Each sample contains adjacent floats, separated by 2^-52 and 2^-51.
  // Sample covariance should be their product / 2 = 2^-104. Computing rounded
  // means first would lose the midpoints and give twice the expected result.
  let pairs = [#(1.0, 2.0), #(1.0000000000000002, 2.0000000000000004)]
  let assert Ok(sample) = maths.covariance(pairs, 1)
  assert_close(sample, 4.930380657631324e-32)

  let assert Ok(population) = maths.covariance(pairs, 0)
  assert_close(population, 2.465190328815662e-32)
}

pub fn correlation_test() {
  // An empty list returns an error
  maths.correlation([])
  |> should.be_error()

  // Lists with fewer than 2 elements return an error
  maths.correlation([#(1.0, 1.0)])
  |> should.be_error()

  // Constant inputs have zero variance, so correlation is undefined
  maths.correlation([#(1.0, 1.0), #(2.0, 1.0), #(3.0, 1.0)])
  |> should.be_error()
  // Try a constant list with decimal values: correlation is still undefined
  maths.correlation([#(1.0, 0.1), #(2.0, 0.1), #(3.0, 0.1)])
  |> should.be_error()

  // Perfect positive correlation
  let xarr =
    int.range(0, 100, [], list.prepend)
    |> list.map(fn(x) { int.to_float(x) })
  let yarr =
    int.range(0, 100, [], list.prepend)
    |> list.map(fn(y) { int.to_float(y) })
  list.zip(xarr, yarr)
  |> maths.correlation()
  |> should.equal(Ok(1.0))

  // Perfect negative correlation
  let xarr =
    int.range(0, 100, [], list.prepend)
    |> list.map(fn(x) { -1.0 *. int.to_float(x) })
  let yarr =
    int.range(0, 100, [], list.prepend)
    |> list.map(fn(y) { int.to_float(y) })
  list.zip(xarr, yarr)
  |> maths.correlation()
  |> should.equal(Ok(-1.0))

  // No linear correlation
  let xarr = [-1.0, 0.0, 1.0]
  let yarr = [1.0, 0.0, 1.0]
  list.zip(xarr, yarr)
  |> maths.correlation()
  |> should.equal(Ok(0.0))
}

pub fn correlation_adjacent_floats_test() {
  // Try with 1 and the next float above it
  // Two distinct pairs should have correlation +/-1, even when the values
  // are this close together
  let low = 1.0
  let high = 1.0000000000000002
  [
    #([#(0.0, low), #(1.0, high)], 1.0),
    #([#(low, 0.0), #(high, 1.0)], 1.0),
    #([#(1.0, high), #(0.0, low)], 1.0),
    #([#(0.0, high), #(1.0, low)], -1.0),
    #([#(high, 0.0), #(low, 1.0)], -1.0),
    #([#(1.0, low), #(0.0, high)], -1.0),
  ]
  |> list.each(fn(test_case) {
    maths.correlation(test_case.0) |> should.equal(Ok(test_case.1))
  })
}

pub fn correlation_symmetry_and_translation_test() {
  // Correlation for x = [1, 2, 3] and y = [2, 4, 8] is sqrt(27/28)
  // Check that reversing the order, swapping x and y, or adding offsets of
  // 1e8 does not change the result (large offsets can cause rounding errors)
  let expected = 0.9819805060619657
  let pairs = [#(1.0, 2.0), #(2.0, 4.0), #(3.0, 8.0)]
  [
    pairs,
    list.reverse(pairs),
    list.map(pairs, fn(pair) { #(pair.1, pair.0) }),
    list.map(pairs, fn(pair) {
      #(pair.0 +. 100_000_000.0, pair.1 -. 100_000_000.0)
    }),
  ]
  |> list.each(fn(values) {
    let assert Ok(actual) = maths.correlation(values)
    actual
    |> maths.is_close(expected, 0.00000000000001, 0.0)
    |> should.be_true()
  })
}

pub fn jaccard_index_test() {
  // Identical empty sets are treated as perfectly similar for Jaccard.
  maths.jaccard_index(set.from_list([]), set.from_list([]))
  |> should.equal(Ok(1.0))

  let set_a = set.from_list([0, 1, 2, 5, 6, 8, 9])
  let set_b = set.from_list([0, 2, 3, 4, 5, 7, 9])
  maths.jaccard_index(set_a, set_b)
  |> should.equal(Ok(4.0 /. 10.0))

  let set_c = set.from_list([0, 1, 2, 3, 4, 5])
  let set_d = set.from_list([6, 7, 8, 9, 10])
  maths.jaccard_index(set_c, set_d)
  |> should.equal(Ok(0.0))

  let set_e = set.from_list(["cat", "dog", "hippo", "monkey"])
  let set_f = set.from_list(["monkey", "rhino", "ostrich", "salmon"])
  maths.jaccard_index(set_e, set_f)
  |> should.equal(Ok(1.0 /. 7.0))
}

pub fn sorensen_dice_coefficient_test() {
  // Identical empty sets are treated as perfectly similar for Sorensen-Dice.
  maths.sorensen_dice_coefficient(set.from_list([]), set.from_list([]))
  |> should.equal(Ok(1.0))

  let set_a = set.from_list([0, 1, 2, 5, 6, 8, 9])
  let set_b = set.from_list([0, 2, 3, 4, 5, 7, 9])
  maths.sorensen_dice_coefficient(set_a, set_b)
  |> should.equal(Ok(2.0 *. 4.0 /. { 7.0 +. 7.0 }))

  let set_c = set.from_list([0, 1, 2, 3, 4, 5])
  let set_d = set.from_list([6, 7, 8, 9, 10])
  maths.sorensen_dice_coefficient(set_c, set_d)
  |> should.equal(Ok(0.0))

  let set_e = set.from_list(["cat", "dog", "hippo", "monkey"])
  let set_f = set.from_list(["monkey", "rhino", "ostrich", "salmon", "spider"])
  maths.sorensen_dice_coefficient(set_e, set_f)
  |> should.equal(Ok(2.0 *. 1.0 /. { 4.0 +. 5.0 }))
}

pub fn tversky_index_test() {
  // Identical empty sets are treated as perfectly similar for Tversky.
  maths.tversky_index(set.from_list([]), set.from_list([]), 1.0, 1.0)
  |> should.equal(Ok(1.0))

  let set_a = set.from_list([0, 1, 2, 5, 6, 8, 9])
  let set_b = set.from_list([0, 2, 3, 4, 5, 7, 9])
  maths.tversky_index(set_a, set_b, 0.5, 0.25)
  |> should.equal(Ok(4.0 /. 6.25))

  // With disjoint non-empty sets and zero alpha/beta, the denominator is zero.
  maths.tversky_index(set.from_list([1]), set.from_list([2]), 0.0, 0.0)
  |> should.be_error()

  // Negative alpha or beta weights are invalid.
  maths.tversky_index(set.from_list([1]), set.from_list([2]), -1.0, 1.0)
  |> should.be_error()
}

pub fn overlap_coefficient_test() {
  // The denominator is the smaller set size, so any empty set is undefined.
  maths.overlap_coefficient(set.from_list([]), set.from_list([]))
  |> should.be_error()

  maths.overlap_coefficient(set.from_list([]), set.from_list([1]))
  |> should.be_error()

  let set_a = set.from_list([0, 1, 2, 5, 6, 8, 9])
  let set_b = set.from_list([0, 2, 3, 4, 5, 7, 9])
  maths.overlap_coefficient(set_a, set_b)
  |> should.equal(Ok(4.0 /. 7.0))

  let set_c = set.from_list([0, 1, 2, 3, 4, 5])
  let set_d = set.from_list([6, 7, 8, 9, 10])
  maths.overlap_coefficient(set_c, set_d)
  |> should.equal(Ok(0.0))

  let set_e = set.from_list(["horse", "dog", "hippo", "monkey", "bird"])
  let set_f = set.from_list(["monkey", "bird", "ostrich", "salmon"])
  maths.overlap_coefficient(set_e, set_f)
  |> should.equal(Ok(2.0 /. 4.0))
}

pub fn cosine_similarity_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // An empty list returns an error
  maths.cosine_similarity([])
  |> should.be_error()

  // A zero vector has no direction, so cosine similarity is undefined
  maths.cosine_similarity([#(0.0, 1.0), #(0.0, 2.0)])
  |> should.be_error()

  // Two orthogonal vectors (represented by lists)
  maths.cosine_similarity([#(-1.0, 1.0), #(1.0, 1.0), #(0.0, -1.0)])
  |> should.equal(Ok(0.0))

  // Two identical (parallel) vectors (represented by lists)
  maths.cosine_similarity([#(1.0, 1.0), #(2.0, 2.0), #(3.0, 3.0)])
  |> should.equal(Ok(1.0))

  // Two parallel, but oppositely oriented vectors (represented by lists)
  maths.cosine_similarity([#(-1.0, 1.0), #(-2.0, 2.0), #(-3.0, 3.0)])
  |> should.equal(Ok(-1.0))

  // Try with arbitrary valid input
  let assert Ok(result) =
    maths.cosine_similarity([#(1.0, 4.0), #(2.0, 5.0), #(3.0, 6.0)])
  result
  |> maths.is_close(0.9746318461970762, 0.0, tol)
  |> should.be_true()

  // An empty list returns an error
  maths.cosine_similarity_with_weights([])
  |> should.be_error()

  // A zero weighted vector has no direction, so cosine similarity is undefined
  maths.cosine_similarity_with_weights([#(0.0, 1.0, 1.0), #(0.0, 2.0, 1.0)])
  |> should.be_error()

  // All-zero weights also make both weighted norms zero
  maths.cosine_similarity_with_weights([#(1.0, 1.0, 0.0), #(2.0, 2.0, 0.0)])
  |> should.be_error()

  // Try valid input with weights
  let assert Ok(result) =
    maths.cosine_similarity_with_weights([
      #(1.0, 4.0, 1.0),
      #(2.0, 5.0, 1.0),
      #(3.0, 6.0, 1.0),
    ])
  result
  |> maths.is_close(0.9746318461970762, 0.0, tol)
  |> should.be_true()

  // Try with different weights
  let assert Ok(result) =
    maths.cosine_similarity_with_weights([
      #(1.0, 4.0, 1.0),
      #(2.0, 5.0, 2.0),
      #(3.0, 6.0, 3.0),
    ])
  result
  |> maths.is_close(0.9855274566525745, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    maths.cosine_similarity_with_weights([
      #(1.0, 1.0, 2.0),
      #(2.0, 2.0, 3.0),
      #(3.0, 3.0, 4.0),
    ])
  result
  |> maths.is_close(1.0, 0.0, tol)
  |> should.be_true()

  let assert Ok(result) =
    maths.cosine_similarity_with_weights([
      #(-1.0, 1.0, 1.0),
      #(-2.0, 2.0, 0.5),
      #(-3.0, 3.0, 0.33),
    ])
  result
  |> maths.is_close(-1.0, 0.0, tol)
  |> should.be_true()

  // Try invalid input with weights that are negative
  maths.cosine_similarity_with_weights([
    #(1.0, 4.0, -7.0),
    #(2.0, 5.0, -8.0),
    #(3.0, 6.0, -9.0),
  ])
  |> should.be_error()
}

pub fn chebyshev_distance_test() {
  // An empty list returns an error
  maths.chebyshev_distance([])
  |> should.be_error()

  // Try different types of valid input
  maths.chebyshev_distance([#(1.0, 0.0), #(0.0, 2.0)])
  |> should.equal(Ok(2.0))

  maths.chebyshev_distance([#(1.0, 2.0), #(0.0, 0.0)])
  |> should.equal(Ok(1.0))

  maths.chebyshev_distance([#(1.0, -2.0), #(0.0, 0.0)])
  |> should.equal(Ok(3.0))

  maths.chebyshev_distance([#(-5.0, -1.0), #(-10.0, -12.0), #(-3.0, -3.0)])
  |> should.equal(Ok(4.0))

  maths.chebyshev_distance([#(1.0, 1.0), #(2.0, 2.0), #(3.0, 3.0)])
  |> should.equal(Ok(0.0))

  maths.chebyshev_distance_with_weights([
    #(-5.0, -1.0, 0.5),
    #(-10.0, -12.0, 1.0),
    #(-3.0, -3.0, 1.0),
  ])
  |> should.equal(Ok(2.0))

  maths.chebyshev_distance_with_weights([])
  |> should.be_error()

  maths.chebyshev_distance_with_weights([
    #(-5.0, -1.0, 0.5),
    #(-10.0, -12.0, -1.0),
    #(-3.0, -3.0, 1.0),
  ])
  |> should.be_error()

  maths.chebyshev_distance_with_weights([
    #(-5.0, -1.0, 0.0),
    #(-10.0, -12.0, 0.0),
    #(-3.0, -3.0, 0.0),
  ])
  |> should.equal(Ok(0.0))
}

pub fn canberra_distance_test() {
  // An empty list returns an error
  maths.canberra_distance([])
  |> should.be_error()

  // Try different types of valid input
  maths.canberra_distance([#(0.0, 0.0), #(0.0, 0.0)])
  |> should.equal(Ok(0.0))

  maths.canberra_distance([#(1.0, -2.0), #(2.0, -1.0)])
  |> should.equal(Ok(2.0))

  maths.canberra_distance([#(1.0, 0.0), #(0.0, 2.0)])
  |> should.equal(Ok(2.0))

  maths.canberra_distance([#(1.0, 2.0), #(0.0, 0.0)])
  |> should.equal(Ok(1.0 /. 3.0))

  maths.canberra_distance_with_weights([#(1.0, 0.0, 1.0), #(0.0, 2.0, 1.0)])
  |> should.equal(Ok(2.0))

  maths.canberra_distance_with_weights([#(1.0, 0.0, 1.0), #(0.0, 2.0, 0.5)])
  |> should.equal(Ok(1.5))

  maths.canberra_distance_with_weights([#(1.0, 0.0, 0.5), #(0.0, 2.0, 0.5)])
  |> should.equal(Ok(1.0))

  maths.canberra_distance_with_weights([#(0.0, 0.0, 1.0), #(0.0, 0.0, 0.5)])
  |> should.equal(Ok(0.0))

  // Try invalid input with weights that are negative
  maths.canberra_distance_with_weights([
    #(1.0, 4.0, -7.0),
    #(2.0, 5.0, -8.0),
    #(3.0, 6.0, -9.0),
  ])
  |> should.be_error()
}

pub fn braycurtis_distance_test() {
  // An empty list returns an error
  maths.braycurtis_distance([])
  |> should.be_error()

  // A zero denominator makes the Bray-Curtis distance undefined
  maths.braycurtis_distance([#(0.0, 0.0), #(0.0, 0.0)])
  |> should.be_error()

  maths.braycurtis_distance([#(1.0, -1.0)])
  |> should.be_error()

  maths.braycurtis_distance([#(1.0, -2.0), #(2.0, -1.0)])
  |> should.equal(Ok(3.0))

  maths.braycurtis_distance([#(1.0, 0.0), #(0.0, 2.0)])
  |> should.equal(Ok(1.0))

  maths.braycurtis_distance([#(1.0, 3.0), #(2.0, 4.0)])
  |> should.equal(Ok(0.4))

  maths.braycurtis_distance_with_weights([#(1.0, 3.0, 1.0), #(2.0, 4.0, 1.0)])
  |> should.equal(Ok(0.4))

  maths.braycurtis_distance_with_weights([#(1.0, 3.0, 0.5), #(2.0, 4.0, 1.0)])
  |> should.equal(Ok(0.375))

  maths.braycurtis_distance_with_weights([#(1.0, 3.0, 0.25), #(2.0, 4.0, 0.25)])
  |> should.equal(Ok(0.4))

  maths.braycurtis_distance_with_weights([#(0.0, 0.0, 1.0), #(0.0, 0.0, 0.5)])
  |> should.be_error()

  // All-zero weights leave a zero denominator, so the distance is undefined.
  maths.braycurtis_distance_with_weights([#(1.0, 3.0, 0.0), #(2.0, 4.0, 0.0)])
  |> should.be_error()

  // Try invalid input with weights that are negative
  maths.braycurtis_distance_with_weights([
    #(1.0, 4.0, -7.0),
    #(2.0, 5.0, -8.0),
    #(3.0, 6.0, -9.0),
  ])
  |> should.be_error()
}
