defmodule Day10.Test do
  use ExUnit.Case
  import Solution.Day10

  @moduletag :capture_log

  doctest Solution.Day10

  test "module exists" do
    assert is_list(Solution.Day10.module_info())
  end
end
