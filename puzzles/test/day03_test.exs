defmodule Day03.Test do
  use ExUnit.Case
  alias Puzzles.Input
  alias Puzzles.Solution.Day03

  @moduletag :capture_log

  doctest Day03

  test "module exists" do
    assert is_list(Day03.module_info())
  end

  test "should find all forest squares" do
    for {forest, expected} <- Enum.zip(forests(1..10), [1, 1, 1, 1, 2, 2, 2, 2, 5, 30]) do
      actual = Day03.find_forest_squares(forest)

      assert_square_counts(forest, actual, expected)
    end
  end

  test "should find all forest squares including rotated ones" do
    for {forest, expected} <- Enum.zip(forests(11..15), [1, 1, 1, 6, 6]) do
      actual = Day03.find_forest_squares(forest, include_rotated: true)

      assert_square_counts(forest, actual, expected)
    end
  end

  defp forests(range) do
    range
    |> Enum.map(&Input.path(3, &1, true))
    |> Enum.map(&Input.lines!(&1))
  end

  defp assert_square_counts(forest, actual, expected),
    do:
      assert(actual == expected, """
      Wrong square count for input:
      #{forest |> Enum.join("\n")}
      expected: #{expected}
      got: #{actual}
      """)
end
