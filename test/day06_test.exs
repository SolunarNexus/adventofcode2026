defmodule Day06.Test do
  use ExUnit.Case
  import Solution.Day06

  @moduletag :capture_log

  doctest Solution.Day06

  @example ["7-8", "6-9,8", "1-4,6", "5-7,6,2", "9-2,4", "3-1", "8-3"]

  test "module exists" do
    assert is_list(Solution.Day06.module_info())
  end

  test "graph adds every connection in both directions" do
    g = graph(["5-7,6,2", "6-9"])

    assert g[5] == MapSet.new([7, 6, 2])
    assert g[6] == MapSet.new([5, 9])
    assert g[7] == MapSet.new([5])
    assert g[9] == MapSet.new([6])
  end

  test "graph merges connections listed from both ends" do
    assert graph(["1-2", "2-1"]) == %{1 => MapSet.new([2]), 2 => MapSet.new([1])}
  end

  test "center of the 3x3 example" do
    assert @example |> graph() |> center() == 6
  end

end
