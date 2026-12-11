defmodule Day07.Test do
  use ExUnit.Case
  import Solution.Day07

  @moduletag :capture_log

  doctest Solution.Day07

  test "module exists" do
    assert is_list(Solution.Day07.module_info())
  end

  test "should turn instructions into linear equations" do
    assert equation({:at, "A", 1, 2}, 0) == %{"A" => 1, :constant => -1}
    assert equation({:at, "A", 1, 2}, 1) == %{"A" => 1, :constant => -2}
    assert equation({:from, "B", "A", 3, -4}, 0) == %{"B" => 1, "A" => -1, :constant => -3}
    assert equation({:between, "C", "A", "B"}, 0) == %{"C" => 2, "A" => -1, "B" => -1}
    assert equation({:between, "C", "A", "A"}, 1) == %{"C" => 2, "A" => -2}
  end

  test "should find the location with known coordinates" do
    points = solve_equations([{:at, "A", 5, 6}])

    assert points == %{"A" => {5, 6}}
  end

  test "should find the location relative to a known point" do
    points = solve_equations([{:from, "A", "B", 3, -3}, {:at, "B", 1, 1}])

    assert points == %{"A" => {4, -2}, "B" => {1, 1}}
  end

  test "should find the location between the two known points" do
    points =
      solve_equations([
        {:between, "A", "B", "C"},
        {:at, "B", 10, 20},
        {:at, "C", -10, -20}
      ])

    assert points == %{"A" => {0, 0}, "B" => {10, 20}, "C" => {-10, -20}}
  end

  test "should find the location with a shared dependency" do
    points =
      solve_equations([
        {:between, "A", "B", "C"},
        {:from, "B", "D", 4, 0},
        {:from, "C", "D", 0, 8},
        {:at, "D", 10, 10}
      ])

    assert points == %{"A" => {12, 14}, "B" => {14, 10}, "C" => {10, 18}, "D" => {10, 10}}
  end

  test "should find the non-trivial location" do
    points =
      solve_equations([
        {:between, "SHOVEL", "F", "C"},
        {:at, "F", 9960, 13_817},
        {:from, "C", "D", -91, 60},
        {:between, "D", "E", "B"},
        {:at, "E", 10_379, 13_888},
        {:from, "B", "A", 17, -161},
        {:at, "A", 10_606, 13_707},
        {:from, "G", "H", 0, 0}
      ])

    assert points["SHOVEL"] == {10_185, 13_797}
    refute Map.has_key?(points, "G")
  end

  test "should solve the equations of simple instructions" do
    points =
      solve_equations([
        {:between, "C", "A", "B"},
        {:from, "B", "A", 4, -6},
        {:at, "A", 10, 20}
      ])

    assert points == %{"A" => {10, 20}, "B" => {14, 14}, "C" => {12, 17}}
  end

  test "should solve a relative location backwards" do
    points =
      solve_equations([
        {:from, "A", "B", 3, -3},
        {:at, "A", 4, -2}
      ])

    assert points == %{"A" => {4, -2}, "B" => {1, 1}}
  end

  test "should equate the middles of the same unknown points" do
    points =
      solve_equations([
        {:between, "M", "A", "B"},
        {:between, "N", "A", "B"},
        {:at, "M", 5, 7}
      ])

    assert points == %{"M" => {5, 7}, "N" => {5, 7}}
  end

  test "should leave out points the equations do not determine" do
    points = solve_equations([{:from, "A", "B", 1, 1}, {:at, "C", 0, 0}])

    assert points == %{"C" => {0, 0}}
  end

  test "should raise on contradicting instructions" do
    assert_raise ArgumentError, fn ->
      solve_equations([{:at, "A", 0, 0}, {:from, "B", "A", 1, 1}, {:at, "B", 5, 5}])
    end
  end

  test "should determine X through points the instructions leave free" do
    # Input lines 13, 129, 249, 359, 370, 414, 507 and 517; RPNVCP stands in for its own deeper chain. GQ, RWFWJK and QM
    # stay free, yet RPNVCP and WHMBV are middles of the same points and QGKM = WHMBV - (103, 37).
    points =
      solve_equations([
        {:from, "GQJ", "GQ", 103, 37},
        {:between, "WHMBV", "RWFWJK", "GQJ"},
        {:between, "QGKM", "JWJGRS", "GQ"},
        {:from, "JWJGRS", "RWFWJK", -103, -37},
        {:between, "RPNVCP", "WNCJT", "FQMT"},
        {:from, "GQJ", "QM", -50, 312},
        {:between, "WHMBV", "WNCJT", "FQMT"},
        {:from, "X", "QGKM", -206, -57},
        {:at, "RPNVCP", 11_092, 16_443}
      ])

    assert points["WHMBV"] == {11_092, 16_443}
    assert points["QGKM"] == {10_989, 16_406}
    assert points["X"] == {10_783, 16_349}
    refute Map.has_key?(points, "GQ")
  end
end
