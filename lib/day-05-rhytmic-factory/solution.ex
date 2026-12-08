defmodule Solution.Day05 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the fifth day of Advent of Code 2026 @https://adventofcode.com/2026/day/5"
  @start MapSet.new([0])
  @max_display 9999

  def part1(path), do: solve(path, &reachable_within/1)

  def part2(path), do: solve(path, &reachable_all/1)

  defp solve(path, reach) do
    path
    |> Input.buttons!()
    |> reach.()
    |> Enum.sum()
  end

  @doc """
  Returns every distinct value reachable from `0` within at most `presses` presses.

  Expands the set of values one press at a time. Different sequences that reach
  the same value merge, and a value already seen is not expanded again.
  """
  def reachable_within(buttons, presses \\ 3), do: expand(buttons, presses, @start, @start)

  @doc """
  Returns every distinct value reachable from `0` with any number of presses. Numbers with more than 4 digits are
    discarded. A button press that would otherwise violate this rule would result in a no-op.
  """
  def reachable_all(buttons), do: expand(buttons, :infinity, @start, @start)

  defp expand(_buttons, presses, seen, _frontier) when is_integer(presses) and presses <= 0,
    do: seen

  defp expand(buttons, presses, seen, frontier) do
    if Enum.empty?(frontier) do
      seen
    else
      {seen, frontier} = expand(buttons, seen, frontier)
      expand(buttons, decrement(presses), seen, frontier)
    end
  end

  defp decrement(:infinity), do: :infinity
  defp decrement(n), do: n - 1

  defp expand(buttons, seen, frontier) do
    new =
      for v <- frontier,
          b <- buttons,
          next = press(b, v),
          next <= @max_display,
          not MapSet.member?(seen, next),
          into: MapSet.new(),
          do: next

    {MapSet.union(seen, new), new}
  end

  @doc """
  Applies one button press to the displayed value.
  """
  def press({:append, a}, v), do: v * 10 + a
  def press({:mul, a}, v), do: v * a
  def press({:div, a}, v), do: div(v, a)
  def press(:bksp, v), do: div(v, 10)
  def press(:oct, v), do: v |> Integer.to_string(8) |> String.to_integer()

  def press({:replace, a, b}, v),
    do: v |> Integer.to_string() |> String.replace(a, b) |> String.to_integer()
end
