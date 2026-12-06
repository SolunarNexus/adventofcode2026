defmodule Puzzles.Solution.Day03 do
  use Puzzles.Solution
  alias Puzzles.Input

  @moduledoc "Solution for the third day of Advent of Code 2026 @https://adventofcode.com/2026/day/3"

  def part1(path) do
    path
    |> Input.lines!()
    |> find_forest_squares()
  end

  def part2(path) do
    path
    |> Input.lines!()
    |> find_forest_squares(include_rotated: true)
  end

   @doc """
  Counts the squares whose four corners are all trees (`#`).

  `forest` is a list of rows, as returned by `Puzzles.Input.lines!/1`.

  Every pair of trees is tried as one side of a square. The side is rotated
  by 90° to locate the two remaining corners. To count each square exactly
  once, only sides pointing right (`dx > 0`) and not upward (`dy >= 0`) are used.

  ## Options

    * `:include_rotated` - when `true`, also counts tilted squares, not just
      those aligned with the grid. Defaults to `false`.
  """
  def find_forest_squares(forest, opts \\ []) do
    include_rotated? = Keyword.get(opts, :include_rotated, false)
    trees = tree_positions(forest)

    Enum.count(
      for {x, y} <- trees,
          {a, b} <- trees,
          dx = a - x,
          dy = b - y,
          dx > 0 and (dy == 0 or (include_rotated? and dy > 0)),
          MapSet.member?(trees, {a - dy, b + dx}),
          MapSet.member?(trees, {x - dy, y + dx}),
          do: 1
    )
  end

  defp tree_positions(forest) do
    for {row, y} <- forest |> Enum.with_index(),
        {cell, x} <- row |> String.graphemes() |> Enum.with_index(),
        cell == "#",
        into: MapSet.new(),
        do: {x, y}
  end
end
