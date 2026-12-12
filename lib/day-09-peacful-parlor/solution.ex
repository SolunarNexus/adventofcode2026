defmodule Solution.Day09 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the ninth day of Advent of Code 2026 @https://adventofcode.com/2026/day/9"

  @shapes %{
    "|" => [:up, :down],
    "-" => [:left, :right],
    "F" => [:down, :right],
    "7" => [:down, :left],
    "L" => [:up, :right],
    "J" => [:up, :left]
  }

  @print_times %{"|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13}

  @directions [:up, :down, :left, :right]

  def part1(path) do
    path
    |> Input.grid!()
    |> deduce_traces()
    |> print_time()
  end

  @doc """
  Replaces every damaged trace (`.`) whose shape is forced by its known neighbours.

  Works through a list of damaged positions. Deducing a tile can only help its own
  damaged neighbours, so only those are queued again.
  """
  def deduce_traces(grid) do
    damaged = for {position, "."} <- grid, do: position
    deduce(grid, damaged)
  end

  defp deduce(grid, []), do: grid

  defp deduce(grid, [position | rest]) do
    with "." <- grid[position],
         [shape] <- fitting_shapes(grid, position) do
      grid
      |> Map.put(position, shape)
      |> deduce(damaged_neighbours(grid, position) ++ rest)
    else
      _ -> deduce(grid, rest)
    end
  end

  @doc """
  Returns the shapes that agree with every known neighbour of `position`. An edge or
  obstruction forbids a connection, a known trace forces one exactly when it connects
  back, and a damaged neighbour tells us nothing.
  """
  def fitting_shapes(grid, position) do
    for {shape, connections} <- @shapes,
        Enum.all?(@directions, &agrees?(grid, position, connections, &1)),
        do: shape
  end

  defp agrees?(grid, position, connections, direction) do
    case neighbour_link(grid, position, direction) do
      :unknown -> true
      links_back -> links_back == direction in connections
    end
  end

  # Whether the neighbour in `direction` connects back to `position`, or `:unknown` if damaged.
  defp neighbour_link(grid, position, direction) do
    case Map.get(grid, step(position, direction), "#") do
      "." -> :unknown
      "#" -> false
      shape -> opposite(direction) in @shapes[shape]
    end
  end

  defp damaged_neighbours(grid, position) do
    for direction <- @directions,
        neighbour = step(position, direction),
        grid[neighbour] == ".",
        do: neighbour
  end

  defp step({row, col}, :up), do: {row - 1, col}
  defp step({row, col}, :down), do: {row + 1, col}
  defp step({row, col}, :left), do: {row, col - 1}
  defp step({row, col}, :right), do: {row, col + 1}

  defp opposite(:up), do: :down
  defp opposite(:down), do: :up
  defp opposite(:left), do: :right
  defp opposite(:right), do: :left

  @doc """
  Sums the print time of all traces: each base time is multiplied by the position
  factor `1 + row + 1000 * col`. Obstructions and damaged tiles cost nothing.
  """
  def print_time(grid) do
    grid
    |> Enum.map(fn {position, tile} ->
      Map.get(@print_times, tile, 0) * position_factor(position)
    end)
    |> Enum.sum()
  end

  defp position_factor({row, col}), do: 1 + row + 1000 * col
end
