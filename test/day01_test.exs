defmodule Day01.Test do
  use ExUnit.Case
  import Solution.Day01

  @example [57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]

  @moduletag :capture_log

  doctest Solution.Day01

  test "module exists" do
    assert is_list(Solution.Day01.module_info())
  end

  test "Find N most frequent elements" do
    assert same_elements?(find_first_n_occurring(@example, 3, :maximum), [57, 43, 76])
  end

  test "Find N least frequent elements" do
    assert same_elements?(find_first_n_occurring(@example, 3, :minimum), [45, 78, 55])
  end

  test "Empty input should result in empty result" do
    assert find_first_n_occurring([], 3, :maximum) == []
    assert find_first_n_occurring([], 3, :minimum) == []
  end

  test "Result list is shorter or equal size to N" do
    assert find_first_n_occurring([1, 2, 3], 2, :maximum) == [1, 2]
    assert find_first_n_occurring([1, 2, 3], 2, :minimum) == [1, 2]
  end

  test "Result should contain unique elements" do
    assert find_first_n_occurring([1, 1, 2, 2, 3, 4, 5], 3, :maximum) == [1, 2, 3]
    assert find_first_n_occurring([1, 2, 3, 3, 4, 4, 5, 5, 5], 3, :minimum) == [1, 2, 3]
  end

  defp same_elements?(a, b) do
    Enum.sort(a) == Enum.sort(b)
  end
end
