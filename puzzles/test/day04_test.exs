defmodule Day04.Test do
  use ExUnit.Case
  alias Puzzles.Solution.Day04
  import Puzzles.Solution.Day04

  @moduletag :capture_log

  doctest Day04

  test "module exists" do
    assert is_list(Day04.module_info())
  end

  test "should find wildcard-only barcode as the cheapest" do
    assert min_period("??????") == 1
  end

  test "should find the correct period on non-wildcard barcode" do
    assert min_period("rgbrgbrgbr") == 3
    assert min_period("rgbvoy") == 6
    assert min_period("vovovovo") == 2
  end

  test "should find the correct period on barcode containing wildcards" do
    assert min_period("?rv") == 2
    assert min_period("o??v???y") == 5
    assert min_period("??bg?v??") == 4
    assert min_period("??b?????") == 1
    assert min_period("rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r") == 16
  end
end
