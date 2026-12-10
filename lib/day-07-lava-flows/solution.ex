defmodule Solution.Day07 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the seventh day of Advent of Code 2026 @https://adventofcode.com/2026/day/7"

  def part1(path) do
    path
    |> Input.instructions!()
    |> cache_instructions()
    |> find_location("SHOVEL")
  end

  def cache_instructions(instructions) do
    Map.new(instructions, &{elem(&1, 1), &1})
  end

  @doc "Resolves the coordinates of the point `key` following its instructions."
  def find_location(instructions, key) do
    seen = follow_instruction(instructions, %{}, Map.fetch!(instructions, key))
    Map.fetch!(seen, key)
  end

  @doc """
  Follows a given `instruction` and expands succeeding instructions if the point was not seen yet. Every encountered
  point is cached. Resolves the point defined by `instruction` and returns the cache.
  """
  def follow_instruction(instructions, seen, instruction) do
    if Map.has_key?(seen, elem(instruction, 1)) do
      seen
    else
      expand_instruction(instructions, seen, instruction)
    end
  end

  def expand_instruction(_, seen, {:at, key, x, y}), do: Map.put(seen, key, {x, y})

  def expand_instruction(instructions, seen, {:from, dest, src, dx, dy}) do
    if Map.has_key?(seen, dest) do
      seen
    else
      seen = expand_instruction(instructions, seen, Map.fetch!(instructions, src))
      {f_x, f_y} = Map.fetch!(seen, src)
      Map.put(seen, dest, {f_x + dx, f_y + dy})
    end
  end

  def expand_instruction(instructions, seen, {:between, point, a, b}) do
    if Map.has_key?(seen, point) do
      seen
    else
      seen = expand_instruction(instructions, seen, Map.fetch!(instructions, a))
      seen = expand_instruction(instructions, seen, Map.fetch!(instructions, b))
      {start_x, start_y} = Map.fetch!(seen, a)
      {end_x, end_y} = Map.fetch!(seen, b)
      Map.put(seen, point, {div(start_x + end_x, 2), div(start_y + end_y, 2)})
    end
  end

  #  def find_location(instructions, seen, instruction) do
  #    if Map.has_key?(seen, elem(instruction, 1)) do
  #      seen
  #    else
  #      case instruction do
  #        {:at, key, x, y} ->
  #          find_location(seen, key, x, y)
  #
  #        {:from, dest, from, dx, dy} ->
  #          seen = find_location(instructions, seen, Map.fetch!(instructions, key))
  #          {f_x, f_y} = Map.fetch!(seen, from)
  #          Map.put(seen, dest, {f_x + dx, f_y + dy})
  #
  #        {:between, point, a, b} ->
  #          seen = find_location(instructions, seen, Map.fetch!(instructions, key))
  #          seen = find_location(instructions, seen, Map.fetch!(instructions, key))
  #          {start_x, start_y} = Map.fetch!(seen, a)
  #          {end_x, end_y} = Map.fetch!(seen, b)
  #          Map.put(seen, point, {div(start_x + end_x, 2), div(start_y + end_y, 2)})
  #      end
  #    end
  #  end
end
