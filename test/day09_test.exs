defmodule Day09.Test do
  use ExUnit.Case
  import Solution.Day09
  alias Util.Input

  @moduletag :capture_log

  doctest Solution.Day09

  @small_example ~w(...#.. ...... F...F. L..7.. ...... ...#..)
  @small_deduced ~w(F-7#F7 L..... F..JF. L..7.. F..... L-J#LJ)
  @large_example ~w(
    ..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    ..........
  )
  @large_deduced ~w(
    F7F-.....7
    |||F..|L..
    ..||FJL-..
    ...LJF-..J
    L..7#L..-7
    F..JF-.F7|
    |F7#L..|||
    |||F...JLJ
    ||||..---7
    LJLJL----J
  )

  test "module exists" do
    assert is_list(Solution.Day09.module_info())
  end

  test "should fit only F into top-left corner" do
    assert fitting_shapes(Input.to_grid(@small_example), {0, 0}) == ["F"]
  end

  test "should fit only - between F and 7" do
    grid = Input.to_grid(~w(F.7#))

    assert fitting_shapes(grid, {0, 1}) == ["-"]
  end

  test "should keep all fitting shapes when neighbours are damaged" do
    grid = Input.to_grid(~w(... ... ...))

    assert Enum.sort(fitting_shapes(grid, {1, 1})) == Enum.sort(~w(| - F 7 L J))
  end

  test "should deduce small example" do
    assert deduce_traces(Input.to_grid(@small_example)) == Input.to_grid(@small_deduced)
  end

  test "should deduce large example" do
    assert deduce_traces(Input.to_grid(@large_example)) == Input.to_grid(@large_deduced)
  end

  test "should compute print time of small example" do
    grid = Input.grid!(Input.path(9, 1, true))

    assert grid |> deduce_traces() |> print_time() == 290_521
  end

  test "should compute print time of large example" do
    assert @large_example |> Input.to_grid() |> deduce_traces() |> print_time() == 1_853_455
  end

  test "should compute print time of undamaged board" do
    assert print_time(Input.to_grid(~w(F-7 |#| L-J))) == 50_104
  end

  test "should weight position by row and column" do
    assert print_time(%{{25, 2} => "J"}) == 26_338
  end
end
