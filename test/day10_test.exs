defmodule Day10.Test do
  use ExUnit.Case
  import Solution.Day10
  alias Util.Input

  @moduletag :capture_log

  doctest Solution.Day10

  @two_shelters """
  #######
  #S.@..#
  #####S#
  #######
  """

  @dead_end """
  #######
  #@...##
  #.#####
  #....S#
  #######
  """

  @loop """
  ######
  #.@..#
  #.##.#
  #....#
  ####S#
  ######
  """

  @walled_in """
  #####
  #@#S#
  #####
  """

  @example """
  ###################
  #@#...#@....#@....#
  #.#.#.#.###.#.#####
  #...#.#.#.#.#.#...#
  #.#####.#.#.#.#.#.#
  #....S#...#S#...#S#
  ###################
  """

  defp area(text), do: Input.parse_robot_group(text).area

  test "module exists" do
    assert is_list(Solution.Day10.module_info())
  end

  test "should exit with 0 when starting on a shelter" do
    assert find_shelter({1, 1}, area(@two_shelters), MapSet.new()) == 0
  end

  test "picks the closer of multiple shelters" do
    assert find_shelter({1, 3}, area(@two_shelters), MapSet.new()) == 2
  end

  test "should ignore dead end" do
    assert find_shelter({1, 1}, area(@dead_end), MapSet.new()) == 6
  end

  test "should find the shortest way around loop" do
    assert find_shelter({1, 2}, area(@loop), MapSet.new()) == 5
  end

  test "should exit with nil when no shelter is reachable" do
    assert find_shelter({1, 1}, area(@walled_in), MapSet.new()) == nil
  end

  test "should exit with nil when starting on a wall" do
    assert find_shelter({0, 0}, area(@two_shelters), MapSet.new()) == nil
  end

  test "should exit with is nil when start was already seen" do
    assert find_shelter({1, 2}, area(@two_shelters), MapSet.new([{1, 2}])) == nil
  end

  test "should not walk through seen cells" do
    assert find_shelter({1, 3}, area(@two_shelters), MapSet.new([{1, 2}])) == 3
    assert find_shelter({1, 4}, area(@two_shelters), MapSet.new([{1, 5}])) == 3
  end

  test "should return each robot's distance" do
    group = %{robots: [{1, 13}, {1, 1}, {1, 7}], area: area(@example)}
    assert find_shelter_for_group(group) == [12, 8, 8]
  end

  test "should return nil for robot that cannot reach shelter" do
    group = %{robots: [{1, 1}], area: area(@walled_in)}
    assert find_shelter_for_group(group) == [nil]
  end

  test "should return an empty list for group without robots" do
    assert find_shelter_for_group(%{robots: [], area: area(@walled_in)}) == []
  end

  test "works on a parsed group" do
    group = Input.parse_robot_group(@example)
    assert Enum.sort(find_shelter_for_group(group)) == [8, 8, 12]
  end
end
