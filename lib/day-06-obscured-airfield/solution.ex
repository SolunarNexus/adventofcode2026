defmodule Solution.Day06 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the sixth day of Advent of Code 2026 @https://adventofcode.com/2026/day/6"

  def part1(path) do
    path
    |> Input.lines!()
    |> graph()
    |> center()
  end

  @doc """
  Builds an undirected graph `%{id => MapSet of neighbours}` from manual lines like `"5-7,6,2"`. A connection
  listed from only one end is still added in both directions.
  """
  def graph(lines) do
    lines
    |> Enum.flat_map(&edges/1)
    |> Enum.reduce(%{}, fn {a, b}, acc ->
      Map.update(acc, a, MapSet.new([b]), &MapSet.put(&1, b))
    end)
  end

  defp edges(line) do
    [id | neighbours] = line |> String.split(["-", ","]) |> Enum.map(&String.to_integer/1)
    Enum.flat_map(neighbours, &[{id, &1}, {&1, id}])
  end

  @doc """
  Returns the light in the middle of a square grid with an odd side length.

  Lights on the edge of the grid have fewer than 4 neighbours. Starting from them,
  the grid is peeled one ring at a time towards the middle. The last ring is the centre.
  """
  def center(graph) do
    border =
      for {id, neighbours} <- graph, MapSet.size(neighbours) < 4, into: MapSet.new(), do: id

    peel(graph, border, border)
  end

  defp peel(graph, seen, ring) do
    next =
      for id <- ring,
          n <- graph[id],
          not MapSet.member?(seen, n),
          into: MapSet.new(),
          do: n

    if Enum.empty?(next) do
      [centre] = Enum.to_list(ring)
      centre
    else
      peel(graph, MapSet.union(seen, next), next)
    end
  end
end
