defmodule Day07.Test do
  use ExUnit.Case
  import Solution.Day07

  @moduletag :capture_log

  doctest Solution.Day07

  test "module exists" do
    assert is_list(Solution.Day07.module_info())
  end

  test "should find the instruction by key" do
    instr_at = {:at, "A", 1, 2}
    instr_from = {:from, "B", "C", 3, -4}
    instr_between = {:between, "C", "D", "E"}
    instructions = [instr_at, instr_from, instr_between]

    assert find_instruction(instructions, "A") == instr_at
    assert find_instruction(instructions, "B") == instr_from
    assert find_instruction(instructions, "C") == instr_between
  end

  test "should find the location with known coordinates" do
    instructions = [{:at, "A", 5, 6}]

    assert find_location(instructions, "A") == {5, 6}
  end

  test "should find the location relative to a known point" do
    instructions = [{:from, "A", "B", 3, -3}, {:at, "B", 1, 1}]

    assert find_location(instructions, "A") == {4, -2}
  end

  test "should find the location between the two known points" do
    instructions = [{:between, "A", "B", "C"}, {:at, "B", 10, 20}, {:at, "C", -10, -20}]

    assert find_location(instructions, "A") == {0, 0}
  end

  test "should find the non-trivial location" do
    instructions = [
      {:between, "SHOVEL", "F", "C"},
      {:at, "F", 9960, 13817},
      {:from, "C", "D", -91, 60},
      {:between, "D", "E", "B"},
      {:at, "E", 10379, 13888},
      {:from, "B", "A", 17, -161},
      {:at, "A", 10606, 13707},
      {:from, "G", "H", 0, 0}
    ]

    assert find_location(instructions, "SHOVEL") == {10185, 13797}
  end
end
