defmodule Solution.Day07 do
  use Solution

  @moduledoc "Solution for the seventh day of Advent of Code 2026 @https://adventofcode.com/2026/day/7"

  def shovel_instruction(instructions) do
    instructions
    |> Enum.find(fn ins -> elem(ins, 1) == "SHOVEL" end)
  end
end
