defmodule Day07.Test do
  use ExUnit.Case
  import Solution.Day07

  @moduletag :capture_log

  doctest Solution.Day07

  test "module exists" do
    assert is_list(Solution.Day07.module_info())
  end

  test "should find the instruction by key" do
    assert cache_instructions([{:at, "A", 1, 2}]) == %{"A" => {:at, "A", 1, 2}}
    assert cache_instructions([{:from, "B", "C", 3, -4}]) == %{"B" => {:from, "B", "C", 3, -4}}
    assert cache_instructions([{:between, "C", "D", "E"}]) == %{"C" => {:between, "C", "D", "E"}}
  end

  test "should find the location with known coordinates" do
    instructions = %{"A" => {:at, "A", 5, 6}}

    assert find_location(instructions, "A") == {5, 6}
  end

  test "should find the location relative to a known point" do
    instructions = %{"A" => {:from, "A", "B", 3, -3}, "B" => {:at, "B", 1, 1}}

    assert find_location(instructions, "A") == {4, -2}
  end

  test "should find the location between the two known points" do
    instructions = %{
      "A" => {:between, "A", "B", "C"},
      "B" => {:at, "B", 10, 20},
      "C" => {:at, "C", -10, -20}
    }

    assert find_location(instructions, "A") == {0, 0}
  end

  test "should find the location with a shared dependency" do
    instructions = %{
      "A" => {:between, "A", "B", "C"},
      "B" => {:from, "B", "D", 4, 0},
      "C" => {:from, "C", "D", 0, 8},
      "D" => {:at, "D", 10, 10}
    }

    assert find_location(instructions, "A") == {12, 14}
  end

  test "should find the non-trivial location" do
    instructions = %{
      "SHOVEL" => {:between, "SHOVEL", "F", "C"},
      "F" => {:at, "F", 9960, 13_817},
      "C" => {:from, "C", "D", -91, 60},
      "D" => {:between, "D", "E", "B"},
      "E" => {:at, "E", 10_379, 13_888},
      "B" => {:from, "B", "A", 17, -161},
      "A" => {:at, "A", 10_606, 13_707},
      "G" => {:from, "G", "H", 0, 0}
    }

    assert find_location(instructions, "SHOVEL") == {10_185, 13_797}
  end
end
