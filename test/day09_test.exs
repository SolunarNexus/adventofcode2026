defmodule Day09.Test do
  use ExUnit.Case
  import Solution.Day09

  @moduletag :capture_log

  doctest Solution.Day09

  test "module exists" do
    assert is_list(Solution.Day09.module_info())
  end
end
