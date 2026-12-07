defmodule Puzzles.Solution.Day04 do
  use Puzzles.Solution
  alias Puzzles.Input

  @moduledoc "Solution for the fourth day of Advent of Code 2026 @https://adventofcode.com/2026/day/4"

  def part1(path) do
    path
    |> Input.lines!()
    |> Enum.map(&min_period/1)
    |> Enum.sum()
  end

  def part2(path) do
    path
    |> Input.lines!()
    |> Enum.join()
    |> min_period()
  end

  @doc """
  Returns the length of the shortest instruction list that prints `barcode`.

  The printer repeats the instructions, so that instruction `rem(i, p)` prints
  position `i`. A period `p` works when every residue class `i mod p` holds
  at most one unique known color. `?` matches any color.
  """
  def min_period(barcode) do
    chars = barcode |> String.to_charlist() |> Enum.with_index()
    Enum.find(1..max(length(chars), 1), &printable_with_period?(chars, &1))
  end

  defp printable_with_period?(chars, period) do
    chars
    |> Enum.group_by(fn {_, i} -> rem(i, period) end, fn {c, _} -> c end)
    |> Map.values()
    |> Enum.all?(fn group ->
      group |> Enum.reject(&(&1 == ??)) |> Enum.uniq() |> length() <= 1
    end)
  end
end
