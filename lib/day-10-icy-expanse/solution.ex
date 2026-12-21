defmodule Solution.Day10 do
  use Solution

  @moduledoc "Solution for the tenth day of Advent of Code 2026 @https://adventofcode.com/2026/day/10"

  def part1(path) do
    path
    |> Util.Input.robot_groups!()
    |> Enum.map(&find_shelter_for_group(&1))
    |> Enum.map(&Enum.sum(&1))
    |> Enum.product()
  end

  def find_shelter_for_group(%{:robots => robots, :area => area}) do
    robots
    |> Enum.map(&find_shelter(&1, area, MapSet.new()))

  end

  @doc "Returns the number of steps from `pos` to the closest shelter, or `nil` if none is reachable."
  def find_shelter(pos, area, seen) do
    if MapSet.member?(seen, pos),
      do: nil,
      else: visit(area[pos], pos, area, MapSet.put(seen, pos))
  end

  defp visit("S", _pos, _area, _seen), do: 0

  defp visit(cell, pos, area, seen) when cell in ["@", "."] do
    pos
    |> open_neighbours(area)
    |> Enum.map(&find_shelter(&1, area, seen))
    |> Enum.reject(&is_nil/1)
    |> Enum.min(fn -> nil end)
    |> then(&(&1 && &1 + 1))
  end

  defp visit(_wall, _pos, _area, _seen), do: nil

  defp open_neighbours({row, col}, area) do
    [{row + 1, col}, {row, col + 1}, {row - 1, col}, {row, col - 1}]
    |> Enum.reject(&(area[&1] in ["#", nil]))
  end
end
