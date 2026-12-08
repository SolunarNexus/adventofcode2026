defmodule Day06.Test do
  use ExUnit.Case
  import Solution.Day06
  alias Util.Input

  @moduletag :capture_log

  doctest Solution.Day06

  # The 3x3 example from the puzzle:
  #   4--9--2
  #   |  |  |
  #   1--6--5
  #   |  |  |
  #   3--8--7
  defp example, do: Input.graph!(Input.path(6, 1, true))

  defp graph_of(lines, dir) do
    path = Path.join(dir, "input.txt")
    File.write!(path, Enum.join(lines, "\n"))
    Input.graph!(path)
  end

  test "module exists" do
    assert is_list(Solution.Day06.module_info())
  end

  @tag :tmp_dir
  test "graph adds every connection in both directions", %{tmp_dir: dir} do
    g = graph_of(["5-7,6,2", "6-9"], dir)

    assert g[5] == MapSet.new([7, 6, 2])
    assert g[6] == MapSet.new([5, 9])
    assert g[7] == MapSet.new([5])
    assert g[9] == MapSet.new([6])
  end

  @tag :tmp_dir
  test "graph merges connections listed from both ends", %{tmp_dir: dir} do
    assert graph_of(["1-2", "2-1"], dir) == %{1 => MapSet.new([2]), 2 => MapSet.new([1])}
  end

  test "center of the 3x3 example" do
    assert example() |> center() == 6
  end

  test "distances from a corner of the 3x3 example" do
    assert example() |> distances(4) ==
             %{4 => 0, 9 => 1, 1 => 1, 2 => 2, 6 => 2, 3 => 2, 5 => 3, 8 => 3, 7 => 4}
  end

  test "grid_coords unfolds the example into a 3x3 grid" do
    g = example()
    coords = grid_coords(g)

    assert coords |> Map.values() |> MapSet.new() ==
             MapSet.new(for r <- 0..2, c <- 0..2, do: {r, c})

    for {id, neighbours} <- g, n <- neighbours do
      {r1, c1} = coords[id]
      {r2, c2} = coords[n]
      assert abs(r1 - r2) + abs(c1 - c2) == 1
    end

    assert coords[6] == {1, 1}
  end

  test "place lines the example up with the given anchors" do
    anchors = [{1, {11, 20}}, {2, {10, 22}}, {3, {12, 20}}]
    assert example() |> grid_coords() |> place(anchors, 7) == {12, 22}
  end

  test "place handles scaling, rotation and flipping" do
    coords = %{1 => {0, 0}, 2 => {0, 1}, 3 => {1, 0}, 4 => {2, 3}}
    anchors = [{1, {10, 10}}, {2, {10, 15}}, {3, {5, 10}}]
    assert place(coords, anchors, 4) == {0, 25}
  end
end
