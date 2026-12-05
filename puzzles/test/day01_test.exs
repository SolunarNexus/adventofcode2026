defmodule Day01.Test do
  use ExUnit.Case
  alias Puzzles.Solution.Day01

  @example [57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]

  test "part 1 - clear N most frequent elements" do
    assert Day01.find_n_most_occuring(@example) == [57, 43, 76]
  end

  test "part 1 - empty list" do
    assert Day01.find_n_most_occuring([]) == []
  end

  test "part 1 - shorter input than expected number of output elements" do
    assert Day01.find_n_most_occuring([2, 6]) == [2, 6]
  end
end
