import gleam/float
import gleam/list
import gleam/yielder
import gleam_community/maths
import gleeunit/should

// Check the lengths first, since zip would otherwise ignore any extra values
fn zip_equal_length(actual: List(a), expected: List(b)) -> List(#(a, b)) {
  list.length(actual) |> should.equal(list.length(expected))
  list.zip(actual, expected)
}

fn assert_linear_points(
  start: Float,
  stop: Float,
  steps: Int,
  endpoint: Bool,
  expected: List(Float),
) {
  let assert Ok(eager) = maths.linear_space(start, stop, steps, endpoint)
  let assert Ok(lazy) = maths.yield_linear_space(start, stop, steps, endpoint)
  let lazy = yielder.to_list(lazy)
  eager |> list.length() |> should.equal(steps)
  lazy |> list.length() |> should.equal(steps)
  eager |> should.equal(expected)
  lazy |> should.equal(expected)
}

pub fn linear_space_indexed_interpolation_test() {
  // Try with endpoints only two float steps apart (a difference of 2^-51)
  // Four intervals give increments of 2^-53, half the spacing between floats
  // Rounding ties to even gives repeated values, but the endpoints should
  // still be included and the sequence should not get stuck at the start
  assert_linear_points(1.0, 1.0000000000000004, 5, True, [
    1.0,
    1.0,
    1.0000000000000002,
    1.0000000000000004,
    1.0000000000000004,
  ])
  assert_linear_points(1.0000000000000004, 1.0, 5, True, [
    1.0000000000000004,
    1.0000000000000004,
    1.0000000000000002,
    1.0,
    1.0,
  ])

  // Check that the endpoint is kept even when start + (stop - start) loses it
  assert_linear_points(-1.0, 1.0e-16, 3, True, [-1.0, -0.5, 1.0e-16])
  assert_linear_points(0.0, 1.0, 4, True, [
    0.0,
    0.3333333333333333,
    0.6666666666666666,
    1.0,
  ])
  assert_linear_points(10.0, 20.0, 5, True, [10.0, 12.5, 15.0, 17.5, 20.0])
  assert_linear_points(20.0, 10.0, 5, True, [20.0, 17.5, 15.0, 12.5, 10.0])
  assert_linear_points(10.0, 20.0, 5, False, [10.0, 12.0, 14.0, 16.0, 18.0])
  assert_linear_points(20.0, 10.0, 5, False, [20.0, 18.0, 16.0, 14.0, 12.0])
  assert_linear_points(0.1, 0.1, 3, True, [0.1, 0.1, 0.1])
  assert_linear_points(1.0, 2.0, 0, True, [])
  assert_linear_points(1.0, 2.0, 1, True, [1.0])
  assert_linear_points(1.0, 2.0, 1, False, [1.0])

  let assert Ok(points) = maths.linear_space(0.0, 1.0, 10, True)
  let assert Ok(lazy) = maths.yield_linear_space(0.0, 1.0, 10, True)
  points |> list.length() |> should.equal(10)
  points |> list.first() |> should.equal(Ok(0.0))
  points |> list.last() |> should.equal(Ok(1.0))
  points |> list.all(fn(x) { x >=. 0.0 && x <=. 1.0 }) |> should.be_true()
  lazy |> yielder.to_list() |> should.equal(points)
}

pub fn yield_linear_space_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  // ---> With endpoint included
  let assert Ok(linspace) = maths.yield_linear_space(10.0, 50.0, 5, True)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 20.0, 30.0, 40.0, 50.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.yield_linear_space(10.0, 20.0, 5, True)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 12.5, 15.0, 17.5, 20.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.yield_linear_space(10.0, 20.0, 1, True)
  linspace
  |> yielder.to_list()
  |> should.equal([10.0])

  let assert Ok(linspace) = maths.yield_linear_space(10.0, 20.0, 1, False)
  linspace
  |> yielder.to_list()
  |> should.equal([10.0])

  // Zero steps return an empty yielder.
  let assert Ok(linspace) = maths.yield_linear_space(10.0, 20.0, 0, True)
  linspace
  |> yielder.to_list()
  |> should.equal([])

  let assert Ok(linspace) = maths.yield_linear_space(10.0, 20.0, 0, False)
  linspace
  |> yielder.to_list()
  |> should.equal([])

  // Without endpoint included
  let assert Ok(linspace) = maths.yield_linear_space(10.0, 50.0, 5, False)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 18.0, 26.0, 34.0, 42.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.yield_linear_space(10.0, 20.0, 5, False)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 12.0, 14.0, 16.0, 18.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Try with negative stop
  let assert Ok(linspace) = maths.yield_linear_space(10.0, -50.0, 5, False)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, -2.0, -14.0, -26.0, -38.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.yield_linear_space(10.0, -20.0, 5, True)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 2.5, -5.0, -12.5, -20.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Try with negative start
  let assert Ok(linspace) = maths.yield_linear_space(-10.0, 50.0, 5, False)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([-10.0, 2.0, 14.0, 26.0, 38.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.yield_linear_space(-10.0, 20.0, 5, True)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([-10.0, -2.5, 5.0, 12.5, 20.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Check that when start == stop and steps > 0, then
  // the value (start/stop) is just repeated, since the
  // step increment will be 0
  let assert Ok(linspace) = maths.yield_linear_space(10.0, 10.0, 5, True)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 10.0, 10.0, 10.0, 10.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.yield_linear_space(10.0, 10.0, 5, False)
  maths.all_close(
    linspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 10.0, 10.0, 10.0, 10.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // A negative number of points is invalid (-5)
  maths.yield_linear_space(10.0, 50.0, -5, True)
  |> should.be_error()
}

pub fn linear_space_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  // ---> With endpoint included
  let assert Ok(linspace) = maths.linear_space(10.0, 50.0, 5, True)
  maths.all_close(
    linspace |> zip_equal_length([10.0, 20.0, 30.0, 40.0, 50.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.linear_space(10.0, 20.0, 5, True)
  maths.all_close(
    linspace |> zip_equal_length([10.0, 12.5, 15.0, 17.5, 20.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.linear_space(10.0, 20.0, 1, True)
  linspace
  |> should.equal([10.0])

  let assert Ok(linspace) = maths.linear_space(10.0, 20.0, 1, False)
  linspace
  |> should.equal([10.0])

  // Zero steps return an empty list.
  let assert Ok(linspace) = maths.linear_space(10.0, 20.0, 0, True)
  linspace
  |> should.equal([])

  let assert Ok(linspace) = maths.linear_space(10.0, 20.0, 0, False)
  linspace
  |> should.equal([])

  // Without endpoint included
  let assert Ok(linspace) = maths.linear_space(10.0, 50.0, 5, False)
  maths.all_close(
    linspace |> zip_equal_length([10.0, 18.0, 26.0, 34.0, 42.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.linear_space(10.0, 20.0, 5, False)
  maths.all_close(
    linspace |> zip_equal_length([10.0, 12.0, 14.0, 16.0, 18.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Try with negative stop
  let assert Ok(linspace) = maths.linear_space(10.0, -50.0, 5, False)
  maths.all_close(
    linspace
      |> zip_equal_length([10.0, -2.0, -14.0, -26.0, -38.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.linear_space(10.0, -20.0, 5, True)
  maths.all_close(
    linspace
      |> zip_equal_length([10.0, 2.5, -5.0, -12.5, -20.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Try with negative start
  let assert Ok(linspace) = maths.linear_space(-10.0, 50.0, 5, False)
  maths.all_close(
    linspace |> zip_equal_length([-10.0, 2.0, 14.0, 26.0, 38.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.linear_space(-10.0, 20.0, 5, True)
  maths.all_close(
    linspace |> zip_equal_length([-10.0, -2.5, 5.0, 12.5, 20.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Check that when start == stop and steps > 0, then
  // the value (start/stop) is just repeated, since the
  // step increment will be 0
  let assert Ok(linspace) = maths.linear_space(10.0, 10.0, 5, True)
  maths.all_close(
    linspace |> zip_equal_length([10.0, 10.0, 10.0, 10.0, 10.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(linspace) = maths.linear_space(10.0, 10.0, 5, False)
  maths.all_close(
    linspace |> zip_equal_length([10.0, 10.0, 10.0, 10.0, 10.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // A negative number of points is invalid (-5)
  maths.linear_space(10.0, 50.0, -5, True)
  |> should.be_error()
}

pub fn yield_logarithmic_space_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)
  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  // ---> With endpoint included
  // - Positive start, stop
  let assert Ok(logspace) =
    maths.yield_logarithmic_space(1.0, 3.0, 3, True, 10.0)

  maths.all_close(
    logspace |> yielder.to_list() |> zip_equal_length([10.0, 100.0, 1000.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(logspace) =
    maths.yield_logarithmic_space(1.0, 3.0, 1, True, 10.0)
  logspace
  |> yielder.to_list()
  |> should.equal([10.0])

  let assert Ok(logspace) =
    maths.yield_logarithmic_space(1.0, 3.0, 1, False, 10.0)
  logspace
  |> yielder.to_list()
  |> should.equal([10.0])

  let assert Ok(logspace) =
    maths.yield_logarithmic_space(1.0, 3.0, 0, True, 10.0)
  logspace
  |> yielder.to_list()
  |> should.equal([])

  let assert Ok(logspace) =
    maths.yield_logarithmic_space(1.0, 3.0, 0, False, 10.0)
  logspace
  |> yielder.to_list()
  |> should.equal([])

  // With zero steps, no values are generated, so the base is not validated.
  let assert Ok(logspace) =
    maths.yield_logarithmic_space(1.0, 3.0, 0, True, 0.0)
  logspace
  |> yielder.to_list()
  |> should.equal([])

  // - Positive start, negative stop
  let assert Ok(logspace) =
    maths.yield_logarithmic_space(1.0, -3.0, 3, True, 10.0)
  maths.all_close(
    logspace |> yielder.to_list() |> zip_equal_length([10.0, 0.1, 0.001]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // - Positive stop, negative start
  let assert Ok(logspace) =
    maths.yield_logarithmic_space(-1.0, 3.0, 3, True, 10.0)
  maths.all_close(
    logspace |> yielder.to_list() |> zip_equal_length([0.1, 10.0, 1000.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // ----> Without endpoint included
  // - Positive start, stop
  let assert Ok(logspace) =
    maths.yield_logarithmic_space(1.0, 3.0, 3, False, 10.0)
  // Without the endpoint, the values should be 10^1, 10^(5/3), and 10^(7/3)
  maths.all_close(
    logspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 46.41588833612779, 215.44346900318834]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Check that when start == stop and steps > 0, then
  // the value (start/stop) is just repeated, since the
  // step increment will be 0
  let assert Ok(logspace) =
    maths.yield_logarithmic_space(5.0, 5.0, 5, True, 5.0)
  maths.all_close(
    logspace
      |> yielder.to_list()
      |> zip_equal_length([3125.0, 3125.0, 3125.0, 3125.0, 3125.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()
  let assert Ok(logspace) =
    maths.yield_logarithmic_space(5.0, 5.0, 5, False, 5.0)
  maths.all_close(
    logspace
      |> yielder.to_list()
      |> zip_equal_length([3125.0, 3125.0, 3125.0, 3125.0, 3125.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // A negative number of points is invalid (-3)
  maths.yield_logarithmic_space(1.0, 3.0, -3, True, 10.0)
  |> should.be_error()

  // A negative base is invalid (-10)
  maths.yield_logarithmic_space(1.0, 3.0, 3, True, -10.0)
  |> should.be_error()

  // A zero base is invalid
  maths.yield_logarithmic_space(1.0, 3.0, 3, True, 0.0)
  |> should.be_error()
}

pub fn logarithmic_space_eager_lazy_agreement_test() {
  // The eager path builds powers directly, while the lazy path transforms a
  // linear yielder. Both paths should preserve exactly the same ordered values.
  [
    #(-3.0, 3.0, 10.0),
    #(3.0, -3.0, 10.0),
    #(0.1, 0.9, 0.5),
    #(1.0, 1.0000000000000004, 2.0),
    #(0.0, 0.0, 1.0),
  ]
  |> list.each(fn(test_case) {
    let #(start, stop, base) = test_case
    [False, True]
    |> list.each(fn(endpoint) {
      [0, 1, 2, 3, 7, 32, 257]
      |> list.each(fn(steps) {
        let assert Ok(eager) =
          maths.logarithmic_space(start, stop, steps, endpoint, base)
        let assert Ok(lazy) =
          maths.yield_logarithmic_space(start, stop, steps, endpoint, base)
        eager |> list.length() |> should.equal(steps)
        eager |> should.equal(yielder.to_list(lazy))
      })
    })
  })
}

pub fn logarithmic_space_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)
  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  // ---> With endpoint included
  // - Positive start, stop
  let assert Ok(logspace) = maths.logarithmic_space(1.0, 3.0, 3, True, 10.0)
  maths.all_close(logspace |> zip_equal_length([10.0, 100.0, 1000.0]), 0.0, tol)
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(logspace) = maths.logarithmic_space(1.0, 3.0, 1, True, 10.0)
  logspace
  |> should.equal([10.0])

  let assert Ok(logspace) = maths.logarithmic_space(1.0, 3.0, 1, False, 10.0)
  logspace
  |> should.equal([10.0])

  let assert Ok(logspace) = maths.logarithmic_space(1.0, 3.0, 0, True, 10.0)
  logspace
  |> should.equal([])

  let assert Ok(logspace) = maths.logarithmic_space(1.0, 3.0, 0, False, 10.0)
  logspace
  |> should.equal([])

  // With zero steps, no values are generated, so the base is not validated.
  let assert Ok(logspace) = maths.logarithmic_space(1.0, 3.0, 0, True, 0.0)
  logspace
  |> should.equal([])

  // - Positive start, negative stop
  let assert Ok(logspace) = maths.logarithmic_space(1.0, -3.0, 3, True, 10.0)
  maths.all_close(logspace |> zip_equal_length([10.0, 0.1, 0.001]), 0.0, tol)
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // - Positive stop, negative start
  let assert Ok(logspace) = maths.logarithmic_space(-1.0, 3.0, 3, True, 10.0)
  maths.all_close(logspace |> zip_equal_length([0.1, 10.0, 1000.0]), 0.0, tol)
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // ----> Without endpoint included
  // - Positive start, stop
  let assert Ok(logspace) = maths.logarithmic_space(1.0, 3.0, 3, False, 10.0)
  // Without the endpoint, the values should be 10^1, 10^(5/3), and 10^(7/3)
  maths.all_close(
    logspace
      |> zip_equal_length([10.0, 46.41588833612779, 215.44346900318834]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Check the special case when `base` is equal to zero
  maths.logarithmic_space(-1.0, 3.0, 3, False, 0.0) |> should.be_error()
  maths.logarithmic_space(1.0, -3.0, 3, False, 0.0) |> should.be_error()
  maths.logarithmic_space(-1.0, -3.0, 3, False, 0.0) |> should.be_error()

  // Check that when start == stop and steps > 0, then
  // the value (start/stop) is just repeated, since the
  // step increment will be 0
  let assert Ok(logspace) = maths.logarithmic_space(5.0, 5.0, 5, True, 5.0)
  maths.all_close(
    logspace
      |> zip_equal_length([3125.0, 3125.0, 3125.0, 3125.0, 3125.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()
  let assert Ok(logspace) = maths.logarithmic_space(5.0, 5.0, 5, False, 5.0)
  maths.all_close(
    logspace
      |> zip_equal_length([3125.0, 3125.0, 3125.0, 3125.0, 3125.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // A negative number of points is invalid (-3)
  maths.logarithmic_space(1.0, 3.0, -3, True, 10.0)
  |> should.be_error()

  // A negative base is invalid (-10)
  maths.logarithmic_space(1.0, 3.0, 3, True, -10.0)
  |> should.be_error()
}

pub fn yield_geometric_space_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)
  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  // ---> With endpoint included
  // - Positive start, stop
  let assert Ok(logspace) = maths.yield_geometric_space(10.0, 1000.0, 3, True)
  maths.all_close(
    logspace |> yielder.to_list() |> zip_equal_length([10.0, 100.0, 1000.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(logspace) = maths.yield_geometric_space(10.0, 1000.0, 1, True)
  logspace
  |> yielder.to_list()
  |> should.equal([10.0])

  let assert Ok(logspace) = maths.yield_geometric_space(10.0, 1000.0, 1, False)
  logspace
  |> yielder.to_list()
  |> should.equal([10.0])

  let assert Ok(logspace) = maths.yield_geometric_space(10.0, 1000.0, 0, True)
  logspace
  |> yielder.to_list()
  |> should.equal([])

  let assert Ok(logspace) = maths.yield_geometric_space(10.0, 1000.0, 0, False)
  logspace
  |> yielder.to_list()
  |> should.equal([])

  // With zero steps, non-positive bounds are not validated.
  let assert Ok(logspace) = maths.yield_geometric_space(0.0, 1000.0, 0, True)
  logspace
  |> yielder.to_list()
  |> should.equal([])

  // - Decreasing positive range
  let assert Ok(logspace) = maths.yield_geometric_space(10.0, 0.001, 3, True)
  maths.all_close(
    logspace |> yielder.to_list() |> zip_equal_length([10.0, 0.1, 0.001]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // - Increasing positive range with fractional start
  let assert Ok(logspace) = maths.yield_geometric_space(0.1, 1000.0, 3, True)
  maths.all_close(
    logspace |> yielder.to_list() |> zip_equal_length([0.1, 10.0, 1000.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // ----> Without endpoint included
  // - Positive start, stop
  let assert Ok(logspace) = maths.yield_geometric_space(10.0, 1000.0, 3, False)
  // Without the endpoint, the ratio is (1000/10)^(1/3) = 10^(2/3)
  // The values should therefore be 10^1, 10^(5/3), and 10^(7/3)
  maths.all_close(
    logspace
      |> yielder.to_list()
      |> zip_equal_length([10.0, 46.41588833612779, 215.44346900318834]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Check that when start == stop and steps > 0, then
  // the value (start/stop) is just repeated, since the
  // step increment will be 0
  let assert Ok(logspace) = maths.yield_geometric_space(5.0, 5.0, 5, True)
  maths.all_close(
    logspace
      |> yielder.to_list()
      |> zip_equal_length([5.0, 5.0, 5.0, 5.0, 5.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(logspace) = maths.yield_geometric_space(5.0, 5.0, 5, False)
  maths.all_close(
    logspace
      |> yielder.to_list()
      |> zip_equal_length([5.0, 5.0, 5.0, 5.0, 5.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Test invalid input: start and stop must both be greater than 0.0
  maths.yield_geometric_space(0.0, 1000.0, 3, False)
  |> should.be_error()

  maths.yield_geometric_space(-1000.0, 1000.0, 3, False)
  |> should.be_error()

  maths.yield_geometric_space(10.0, 0.0, 3, False)
  |> should.be_error()

  maths.yield_geometric_space(10.0, -1000.0, 3, False)
  |> should.be_error()

  // A negative number of points is invalid
  maths.yield_geometric_space(10.0, 1000.0, -3, False)
  |> should.be_error()
}

pub fn geometric_space_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)
  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  // ---> With endpoint included
  // - Positive start, stop
  let assert Ok(logspace) = maths.geometric_space(10.0, 1000.0, 3, True)
  maths.all_close(logspace |> zip_equal_length([10.0, 100.0, 1000.0]), 0.0, tol)
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(logspace) = maths.geometric_space(10.0, 1000.0, 1, True)
  logspace
  |> should.equal([10.0])

  let assert Ok(logspace) = maths.geometric_space(10.0, 1000.0, 1, False)
  logspace
  |> should.equal([10.0])

  let assert Ok(logspace) = maths.geometric_space(10.0, 1000.0, 0, True)
  logspace
  |> should.equal([])

  let assert Ok(logspace) = maths.geometric_space(10.0, 1000.0, 0, False)
  logspace
  |> should.equal([])

  // With zero steps, non-positive bounds are not validated.
  let assert Ok(logspace) = maths.geometric_space(0.0, 1000.0, 0, True)
  logspace
  |> should.equal([])

  // - Decreasing positive range
  let assert Ok(logspace) = maths.geometric_space(10.0, 0.001, 3, True)
  maths.all_close(logspace |> zip_equal_length([10.0, 0.1, 0.001]), 0.0, tol)
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // - Increasing positive range with fractional start
  let assert Ok(logspace) = maths.geometric_space(0.1, 1000.0, 3, True)
  maths.all_close(logspace |> zip_equal_length([0.1, 10.0, 1000.0]), 0.0, tol)
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // ----> Without endpoint included
  // - Positive start, stop
  let assert Ok(logspace) = maths.geometric_space(10.0, 1000.0, 3, False)
  // Without the endpoint, the ratio is (1000/10)^(1/3) = 10^(2/3)
  // The values should therefore be 10^1, 10^(5/3), and 10^(7/3)
  maths.all_close(
    logspace
      |> zip_equal_length([10.0, 46.41588833612779, 215.44346900318834]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Check that when start == stop and steps > 0, then
  // the value (start/stop) is just repeated, since the
  // step increment will be 0
  let assert Ok(logspace) = maths.geometric_space(5.0, 5.0, 5, True)
  maths.all_close(
    logspace
      |> zip_equal_length([5.0, 5.0, 5.0, 5.0, 5.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  let assert Ok(logspace) = maths.geometric_space(5.0, 5.0, 5, False)
  maths.all_close(
    logspace
      |> zip_equal_length([5.0, 5.0, 5.0, 5.0, 5.0]),
    0.0,
    tol,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Test invalid input: start and stop must both be greater than 0.0
  maths.geometric_space(0.0, 1000.0, 3, False)
  |> should.be_error()

  maths.geometric_space(-1000.0, 1000.0, 3, False)
  |> should.be_error()

  maths.geometric_space(10.0, 0.0, 3, False)
  |> should.be_error()

  maths.geometric_space(10.0, -1000.0, 3, False)
  |> should.be_error()

  // A negative number of points is invalid
  maths.geometric_space(10.0, 1000.0, -3, False)
  |> should.be_error()
}

pub fn step_range_signed_zero_increment_test() {
  // Neither sign of zero can advance a range, in either direction.
  [0.0, -0.0]
  |> list.each(fn(increment) {
    [#(0.0, 1.0), #(1.0, 0.0)]
    |> list.each(fn(bounds) {
      maths.step_range(bounds.0, bounds.1, increment)
      |> should.equal([])

      maths.yield_step_range(bounds.0, bounds.1, increment)
      |> yielder.to_list()
      |> should.equal([])
    })
  })
}

pub fn step_range_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Positive start, stop, step
  maths.step_range(1.0, 5.0, 1.0)
  |> should.equal([1.0, 2.0, 3.0, 4.0])

  maths.step_range(1.0, 5.0, 0.5)
  |> should.equal([1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5])

  maths.step_range(1.0, 2.0, 0.25)
  |> should.equal([1.0, 1.25, 1.5, 1.75])

  maths.step_range(0.0, 1.0, 0.6)
  |> should.equal([0.0, 0.6])

  let range = maths.step_range(0.0, 1.0, 0.3)
  maths.all_close(zip_equal_length(range, [0.0, 0.3, 0.6, 0.9]), 0.0, tol)
  |> list.all(fn(x) { x == True })
  |> should.be_true()
  range
  |> list.length()
  |> should.equal(4)

  // Reverse (switch start/stop largest/smallest value)
  maths.step_range(5.0, 1.0, 1.0)
  |> should.equal([])

  // Reverse negative step
  maths.step_range(5.0, 1.0, -1.0)
  |> should.equal([5.0, 4.0, 3.0, 2.0])

  // Positive start, negative stop, negative step
  maths.step_range(5.0, -1.0, -1.0)
  |> should.equal([5.0, 4.0, 3.0, 2.0, 1.0, 0.0])

  // Negative start and stop with a negative step cannot advance toward stop
  maths.step_range(-5.0, -1.0, -1.0)
  |> should.equal([])

  // Negative start, stop, positive step
  maths.step_range(-5.0, -1.0, 1.0)
  |> should.equal([-5.0, -4.0, -3.0, -2.0])

  // A zero step cannot advance, so it returns an empty range.
  maths.step_range(0.0, 1.0, 0.0)
  |> should.equal([])

  // Check that the range stops when the step is too small to change the value
  // Start = 2^53, where floats are spaced 2 apart, so adding 1 rounds to start
  maths.step_range(9_007_199_254_740_992.0, 9_007_199_254_741_000.0, 1.0)
  |> should.equal([9_007_199_254_740_992.0])
}

pub fn yield_step_range_test() {
  let assert Ok(tol) = float.power(10.0, -9.0)

  // Positive start, stop, step
  maths.yield_step_range(1.0, 5.0, 1.0)
  |> yielder.to_list()
  |> should.equal([1.0, 2.0, 3.0, 4.0])

  maths.yield_step_range(1.0, 5.0, 0.5)
  |> yielder.to_list()
  |> should.equal([1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5])

  maths.yield_step_range(1.0, 2.0, 0.25)
  |> yielder.to_list()
  |> should.equal([1.0, 1.25, 1.5, 1.75])

  maths.yield_step_range(0.0, 1.0, 0.6)
  |> yielder.to_list()
  |> should.equal([0.0, 0.6])

  let range =
    maths.yield_step_range(0.0, 1.0, 0.3)
    |> yielder.to_list()
  maths.all_close(zip_equal_length(range, [0.0, 0.3, 0.6, 0.9]), 0.0, tol)
  |> list.all(fn(x) { x == True })
  |> should.be_true()
  range
  |> list.length()
  |> should.equal(4)

  // Reverse (switch start/stop largest/smallest value)
  maths.yield_step_range(5.0, 1.0, 1.0)
  |> yielder.to_list()
  |> should.equal([])

  // Reverse negative step
  maths.yield_step_range(5.0, 1.0, -1.0)
  |> yielder.to_list()
  |> should.equal([5.0, 4.0, 3.0, 2.0])

  // Positive start, negative stop, negative step
  maths.yield_step_range(5.0, -1.0, -1.0)
  |> yielder.to_list()
  |> should.equal([5.0, 4.0, 3.0, 2.0, 1.0, 0.0])

  // Negative start and stop with a negative step cannot advance toward stop
  maths.yield_step_range(-5.0, -1.0, -1.0)
  |> yielder.to_list()
  |> should.equal([])

  // Negative start, stop, positive step
  maths.yield_step_range(-5.0, -1.0, 1.0)
  |> yielder.to_list()
  |> should.equal([-5.0, -4.0, -3.0, -2.0])

  // A zero step cannot advance, so it returns an empty yielder.
  maths.yield_step_range(0.0, 1.0, 0.0)
  |> yielder.to_list()
  |> should.equal([])

  // Check the same case for the lazy range
  // Start = 2^53 and stop = 2^53 + 8, but adding 1 still rounds to start
  maths.yield_step_range(9_007_199_254_740_992.0, 9_007_199_254_741_000.0, 1.0)
  |> yielder.to_list()
  |> should.equal([9_007_199_254_740_992.0])
}

pub fn yield_symmetric_space_test() {
  let assert Ok(tolerance) = float.power(10.0, -9.0)

  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  let assert Ok(sym_space) = maths.yield_symmetric_space(0.0, 5.0, 5)
  sym_space
  |> yielder.to_list()
  |> should.equal([-5.0, -2.5, 0.0, 2.5, 5.0])

  let assert Ok(sym_space) = maths.yield_symmetric_space(0.0, 5.0, 5)
  sym_space
  |> yielder.to_list()
  |> should.equal([-5.0, -2.5, 0.0, 2.5, 5.0])

  // Negative center
  let assert Ok(sym_space) = maths.yield_symmetric_space(-10.0, 5.0, 5)
  sym_space
  |> yielder.to_list()
  |> should.equal([-15.0, -12.5, -10.0, -7.5, -5.0])

  // Negative Radius (simply reverses the order of the values)
  let assert Ok(sym_space) = maths.yield_symmetric_space(0.0, -5.0, 5)
  sym_space
  |> yielder.to_list()
  |> should.equal([5.0, 2.5, 0.0, -2.5, -5.0])

  // Even number of points
  let assert Ok(sym_space) = maths.yield_symmetric_space(0.0, 2.0, 4)
  // Should be approximately equal to [-2, -2/3, 2/3, 2]
  maths.all_close(
    sym_space
      |> yielder.to_list()
      |> zip_equal_length([-2.0, -0.6666666666666667, 0.6666666666666665, 2.0]),
    0.0,
    tolerance,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Check that when radius == 0 and steps > 0, then
  // the center value is just repeated, since the
  // step increment will be 0
  let assert Ok(sym_space) = maths.yield_symmetric_space(10.0, 0.0, 4)
  sym_space
  |> yielder.to_list()
  |> should.equal([10.0, 10.0, 10.0, 10.0])

  let assert Ok(sym_space) = maths.yield_symmetric_space(0.0, 5.0, 0)
  sym_space
  |> yielder.to_list()
  |> should.equal([])

  // A negative number of points is invalid (-5)
  maths.yield_symmetric_space(0.0, 5.0, -5)
  |> should.be_error()
}

pub fn symmetric_space_test() {
  let assert Ok(tolerance) = float.power(10.0, -9.0)

  // Check that the function agrees, at some arbitrary input
  // points, with known function values
  let assert Ok(sym_space) = maths.symmetric_space(0.0, 5.0, 5)
  sym_space
  |> should.equal([-5.0, -2.5, 0.0, 2.5, 5.0])

  let assert Ok(sym_space) = maths.symmetric_space(0.0, 5.0, 5)
  sym_space
  |> should.equal([-5.0, -2.5, 0.0, 2.5, 5.0])

  // Negative center
  let assert Ok(sym_space) = maths.symmetric_space(-10.0, 5.0, 5)
  sym_space
  |> should.equal([-15.0, -12.5, -10.0, -7.5, -5.0])

  // Negative Radius (simply reverses the order of the values)
  let assert Ok(sym_space) = maths.symmetric_space(0.0, -5.0, 5)
  sym_space
  |> should.equal([5.0, 2.5, 0.0, -2.5, -5.0])

  // Even number of points
  let assert Ok(sym_space) = maths.symmetric_space(0.0, 2.0, 4)
  // Should be approximately equal to [-2, -2/3, 2/3, 2]
  maths.all_close(
    sym_space
      |> zip_equal_length([-2.0, -0.6666666666666667, 0.6666666666666665, 2.0]),
    0.0,
    tolerance,
  )
  |> list.all(fn(x) { x == True })
  |> should.be_true()

  // Check that when radius == 0 and steps > 0, then
  // the center value is just repeated, since the
  // step increment will be 0
  let assert Ok(sym_space) = maths.symmetric_space(10.0, 0.0, 4)
  sym_space
  |> should.equal([10.0, 10.0, 10.0, 10.0])

  let assert Ok(sym_space) = maths.symmetric_space(0.0, 5.0, 0)
  sym_space
  |> should.equal([])

  // A negative number of points is invalid (-5)
  maths.symmetric_space(0.0, 5.0, -5)
  |> should.be_error()
}
