defmodule Solution.Day07 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the seventh day of Advent of Code 2026 @https://adventofcode.com/2026/day/7"

  def part1(path) do
    path
    |> Input.instructions!()
    |> find_location("SHOVEL")
  end

  def find_location(instructions, key) do
    instr = find_instruction(instructions, key)
    seen = find_location(instructions, Map.new(), instr)
    Map.get(seen, key)
  end

  def find_location(instructions, seen, key) do
    case key do
      {:at, key, x, y} ->
        Map.put(seen, key, {x, y})

      {:from, dest, from, dx, dy} ->
        seen = find_location(instructions, seen, find_instruction(instructions, from))
        {f_x, f_y} = Map.get(seen, from)
        Map.put(seen, dest, {f_x + dx, f_y + dy})

      {:between, point, a, b} ->
        seen = find_location(instructions, seen, find_instruction(instructions, a))
        seen = find_location(instructions, seen, find_instruction(instructions, b))
        {start_x, start_y} = Map.get(seen, a)
        {end_x, end_y} = Map.get(seen, b)
        Map.put(seen, point, {div(start_x + end_x, 2), div(start_y + end_y, 2)})
    end
  end

  def find_instruction(instructions, key) do
    instructions
    |> Enum.find(fn ins -> elem(ins, 1) == key end)
  end
end
