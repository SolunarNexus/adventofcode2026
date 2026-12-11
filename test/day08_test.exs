defmodule Day08.Test do
  use ExUnit.Case
  import Solution.Day08

  @moduletag :capture_log

  doctest Solution.Day08

  # First 71 characters of the expanded "abcde" seed
  @expanded_abcde "abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc"

  # Builds the first `count` characters of the expanded `seed`
  defp expand(seed, count) do
    for position <- 0..(count - 1)//1, into: "", do: seed_char_at(seed, position)
  end

  test "module exists" do
    assert is_list(Solution.Day08.module_info())
  end

  test "should generate correct password" do
    params = %{:seed => "abcde", :offset => 60, :length => 8}

    assert generate_password(params) == "dceacbed"
  end

  test "should generate password at huge offset" do
    params = %{:seed => "bvdhtkmq", :offset => 100_000_000_001_351, :length => 16}

    assert generate_password(params) == "qtktvdbqmkhtvdbq"
  end

  test "should return seed characters for positions inside the seed" do
    for {char, position} <- Enum.with_index(String.graphemes("abcde")) do
      assert seed_char_at("abcde", position) == char
    end
  end

  test "should append first character on first step" do
    assert seed_char_at("abcde", 5) == "a"
  end

  test "should append reversed slices of growing size" do
    seed = "abcde"
    expansions = ["a", "acb", "acbedc", "acbedccaed", "acbedccaedebcaecdebca"]

    for expansion <- expansions do
      expected = seed <> expansion

      assert expand(seed, String.length(expected)) == expected
    end
  end

  test "should match known expansion at every position" do
    assert expand("abcde", String.length(@expanded_abcde)) == @expanded_abcde
  end

  test "should expand single character seed" do
    assert expand("a", 6) == "aaaaaa"
    assert seed_char_at("a", 100_000_000_000_000) == "a"
  end

  test "should expand two character seed" do
    assert expand("ab", 8) == "abaabbaa"
  end

  test "should return empty string for empty seed" do
    assert seed_char_at("", 3) == ""
    assert seed_char_at("", 10) == ""
  end

  test "should resolve huge positions quickly" do
    char = seed_char_at("abcde", 100_000_000_000_000)

    assert String.contains?("abcde", char)
    assert String.length(char) == 1
  end
end
