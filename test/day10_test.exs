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

  @example_2 """
  #########################
  #@..#.#@....#@..#.#@....#
  #.###.#.#####.#.#.#####.#
  #.....#.#...#.#.#.#.#...#
  #####.#.#.###.###.#.#.###
  #....S#....S#....S#....S#
  #########################
  """

  @example_3 """
  #########################
  #@..#...#@....#.#@......#
  #.#.#.#.#.#####.#.#.#####
  #.#...#.#.#.....#.#.....#
  #.#######.#.###.#.#####.#
  #...#...#.#...#.#.#...#.#
  #.#.#.###.###.#.#.###.#.#
  #.#....S#.....#S#...#..S#
  #########################
  """

  @twins """
  #############
  #@...#@...#.#
  #.##S#.##S#S#
  #############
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

  test "should move into an open cell" do
    assert move({1, 2}, {0, 1}, area(@two_shelters)) == {1, 3}
  end

  test "should stay in place when a wall is in the way" do
    assert move({1, 2}, {-1, 0}, area(@two_shelters)) == {1, 2}
  end

  test "should leave a shelter when the next cell is open" do
    assert move({1, 1}, {0, 1}, area(@two_shelters)) == {1, 2}
  end

  test "should find the fewest broadcast instructions for the example regions" do
    assert broadcast_steps(Input.parse_robot_group(@example)) == 21
    assert broadcast_steps(Input.parse_robot_group(@example_2)) == 16
    assert broadcast_steps(Input.parse_robot_group(@example_3)) == 34
  end

  test "should match find_shelter for a single robot" do
    group = %{robots: [{1, 1}], area: area(@dead_end)}
    assert broadcast_steps(group) == find_shelter({1, 1}, group.area, MapSet.new())
  end

  test "should treat robots in identical compartments as one" do
    group = Input.parse_robot_group(@twins)
    assert broadcast_steps(group) == broadcast_steps(%{group | robots: [{1, 1}]})
  end

  test "should return nil when a robot can never be sheltered" do
    assert broadcast_steps(Input.parse_robot_group(@walled_in)) == nil
  end
end
