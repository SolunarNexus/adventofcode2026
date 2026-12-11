defmodule Day08.Test do
  use ExUnit.Case
  import Solution.Day08

  @moduletag :capture_log

  doctest Solution.Day08

  test "module exists" do
    assert is_list(Solution.Day08.module_info())
  end
end
