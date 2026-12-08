defmodule Solution.Day05 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the fifth day of Advent of Code 2026 @https://adventofcode.com/2026/day/5"
  @pattern ~r/\[([^\]]+)\]/

  def part1(path) do
    path
    |> Input.read!()
    |> buttons()
    |> reachable_within()
    |> Enum.sum()
  end

  def part2(path) do
    path
    |> Input.read!()
    |> buttons
    |> reachable_all()
    |> Enum.sum()
  end

  defp buttons(line) do
    @pattern
    |> Regex.scan(line, capture: :all_but_first)
    |> Enum.map(fn [label] -> parse_button(label) end)
  end

  defp parse_button("bksp"), do: :bksp
  defp parse_button("oct"), do: :oct
  defp parse_button("*" <> n), do: {:mul, String.to_integer(n)}
  defp parse_button("/" <> n), do: {:div, String.to_integer(n)}
  defp parse_button(<<a, "->", b>>), do: {:replace, <<a>>, <<b>>}
  defp parse_button(digit), do: {:append, String.to_integer(digit)}

  @doc """
  Returns every distinct value of button combinations reachable from `0` withhin at most `presses` presses.

  Expands the set of values one press at a time. Different sequences that reach
  the same value merge, and a value already seen is not expanded again.
  """
  def reachable_within(
        buttons,
        presses \\ 3,
        seen \\ MapSet.new([0]),
        frontier \\ MapSet.new([0])
      ) do
    Enum.reduce_while(1..presses//1, {seen, frontier}, fn _, {seen, frontier} ->
      expansion = {_, frontier} = expand(buttons, seen, frontier)

      if MapSet.size(frontier) == 0,
        do: {:halt, expansion},
        else: {:cont, expansion}
    end)
    |> elem(0)
  end

  def reachable_all(buttons, seen \\ MapSet.new([0]), frontier \\ MapSet.new([0])) do
    if Enum.empty?(frontier) do
      seen
    else
      {seen, frontier} = expand(buttons, seen, frontier)
      reachable_all(buttons, seen, frontier)
    end
  end

  def expand(buttons, seen, frontier) do
    next =
      for(
        v <- frontier,
        b <- buttons,
        into: MapSet.new(),
        do: press(b, v)
      )
      |> Enum.filter(&(Integer.digits(&1) |> length() <= 4))
      |> MapSet.new()

    new = MapSet.difference(next, seen)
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
