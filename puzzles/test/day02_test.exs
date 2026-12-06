defmodule Day02.Test do
  use ExUnit.Case
  alias Puzzles.Solution.Day02
  import Puzzles.Solution.Day02

  @moduletag :capture_log

  test "module exists" do
    assert is_list(Day02.module_info())
  end

  test "should follow to the closest accessible waypoint" do
    assert follow_program("b") == 4
    assert follow_program("r") == 6
    assert follow_program("o") == 1
  end

  test "should execute the whole program" do
    assert follow_program("roygbv") == 11
    assert follow_program("vbgyor") == 30
    assert follow_program("vvvvvv") == 35
  end

  test "should walk maximal distance with rearranged program" do
    assert follow_program(rearrange("vrvbvg")) == 33
    assert follow_program(rearrange("groovyyoyo")) == 55
    assert follow_program(rearrange("roygbvroygbvroygbv")) == 103
  end

  test "should rearrange program to give maximal distance" do
    maximized_program = rearrange("vbgyor")
    assert maximized_program == "rvbgyo"
    assert follow_program(maximized_program) == 31
  end

  test "already rearranged program should be unchanged" do
    assert rearrange("") == ""
    assert rearrange("rrr") == "rrr"
    assert follow_program("rrr") == 18
  end

  test "should raise error on non-existent waypoints" do
    assert_raise ArgumentError, fn -> rearrange("x") end
    assert_raise ArgumentError, fn -> follow_program("x") end
  end

  test "rearranged program should match the maximal possible distance" do
    :rand.seed(:exsss, {1, 2, 3})

    for _ <- 1..50 do
      len = :rand.uniform(7)
      program = for _ <- 1..len, into: "", do: <<Enum.random(~c"roygbv")>>

      best =
        program
        |> String.graphemes()
        |> permutations()
        |> Enum.map(&follow_program(Enum.join(&1)))
        |> Enum.max()

      assert follow_program(rearrange(program)) == best, "program: #{program}"
    end
  end

  defp permutations([]), do: [[]]

  defp permutations(list),
       do: for(x <- Enum.uniq(list), rest <- permutations(list -- [x]), do: [x | rest])
end
