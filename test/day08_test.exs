defmodule Day08.Test do
  use ExUnit.Case
  import Solution.Day08

  @moduletag :capture_log

  doctest Solution.Day08

  test "module exists" do
    assert is_list(Solution.Day08.module_info())
  end

  test "should generate correct password" do
    params = %{:seed => "abcde", :offset => 60, :length => 8}

    assert generate_password(params) == "dceacbed"
  end

  test "should return seed unchanged when it is longer than length" do
    assert expand_seed("abcde", 4) == "abcde"
    assert expand_seed("a", 0) == "a"
  end

  test "should append first character on first step" do
    assert expand_seed("abcde", 5) == "abcdea"
  end

  test "should append reversed slices of growing size" do
    seed = "abcde"
    expansions = ["a", "acb", "acbedc", "acbedccaed", "acbedccaedebcaecdebca"]
    lengths = [5, 6, 8, 12, 20]

    for {expansion, length} <- Enum.zip(expansions, lengths) do
      result = expand_seed(seed, length)

      assert result == seed <> expansion
      assert String.starts_with?(result, seed)
      assert String.length(result) > length
    end
  end

  test "should expand single character seed" do
    assert expand_seed("a", 1) == "aa"
    assert expand_seed("a", 5) == "aaaaaa"
  end

  test "should expand two character seed" do
    assert expand_seed("ab", 5) == "abaabbaa"
  end

  test "should expand empty string into an empty string" do
    assert expand_seed("", 3) == ""
  end
end
