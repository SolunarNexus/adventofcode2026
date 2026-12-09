defmodule Day07.Test do
  use ExUnit.Case
  import Solution.Day07

  @moduletag :capture_log

  doctest Solution.Day07

  test "module exists" do
    assert is_list(Solution.Day07.module_info())
  end
end
