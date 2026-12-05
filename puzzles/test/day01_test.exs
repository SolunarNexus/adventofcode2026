defmodule Day01.Test do
  use ExUnit.Case
  alias Puzzles.Solution.Day01

  @example [57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]

  test "Find N most frequent elements" do
    assert same_elements?(Day01.find_n_most_occurring(@example), [57, 43, 76])
  end

  test "Find N least frequent elements" do
    assert same_elements?(Day01.find_n_least_occurring(@example), [45, 78, 55])
  end

  test "Empty input should result in empty result" do
    assert Day01.find_n_most_occurring([]) == []
    assert Day01.find_n_least_occurring([]) == []
  end

  test "Result list is shorter or equal size to N" do
    assert Day01.find_n_most_occurring([1, 2, 3], 2) == [1, 2]
    assert Day01.find_n_least_occurring([1, 2, 3], 2) == [1, 2]
  end

  test "Result should contain unique elements" do
    assert Day01.find_n_most_occurring([1, 1, 2, 2, 3, 4, 5]) == [1, 2, 3]
    assert Day01.find_n_least_occurring([1, 2, 3, 3, 4, 4, 5, 5, 5]) == [1, 2, 3]
  end

  defp same_elements?(a, b) do
    Enum.sort(a) == Enum.sort(b)
  end
end
