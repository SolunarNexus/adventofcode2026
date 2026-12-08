defmodule Day05.Test do
  use ExUnit.Case
  import Solution.Day05
  alias Util.Input

  @moduletag :capture_log

  doctest Solution.Day05

  test "module exists" do
    assert is_list(Solution.Day05.module_info())
  end

  test "append digit, replacing a lone zero" do
    assert press({:append, 3}, 0) == 3
    assert press({:append, 3}, 3) == 33
  end

  test "multiply" do
    assert press({:mul, 11}, 123) == 1353
    assert press({:mul, 7}, 0) == 0
  end

  test "integer divide rounds down" do
    assert press({:div, 7}, 118) == 16
    assert press({:div, 7}, 16) == 2
  end

  test "replace digit" do
    assert press({:replace, "1", "8"}, 101) == 808
    assert press({:replace, "0", "8"}, 0) == 8
    assert press({:replace, "1", "0"}, 10) == 0
  end

  test "octal conversion" do
    assert press(:oct, 123) == 173
    assert press(:oct, 173) == 255
  end

  test "backspace" do
    assert press(:bksp, 26) == 2
    assert press(:bksp, 2) == 0
    assert press(:bksp, 0) == 0
  end

  test "zero presses reach only 0" do
    assert reachable([{:append, 9}], 0) |> Enum.sum() == 0
  end

  test "all distinct numbers are reached" do
    assert part1(Input.path(5, 1, true)) == 4268
  end
end
