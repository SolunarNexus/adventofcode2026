defmodule Solution.Day08 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the eighth day of Advent of Code 2026 @https://adventofcode.com/2026/day/8"

  def part1(path) do
    path
    |> Input.password_params!()
    |> generate_password()
  end

  @doc """
  Generates a password from given `seed` and `length`.
  """
  def generate_password(%{:seed => seed, :offset => offset, :length => length}) do
    expand_seed(seed, offset + length)
    |> String.slice(offset - 1, length)
  end

  @doc """
  Expands the `seed` until its length exceeds given `length`. In each step `n` characters
  from position at index `n` are reversed and appended to the current seed.
  """
  def expand_seed(seed, length, n \\ 1)
  def expand_seed("", _, _), do: ""

  def expand_seed(seed, length, n) do
    if String.length(seed) > length do
      seed
    else
      extension = String.slice(seed, n - 1, n) |> String.reverse()
      expand_seed(seed <> extension, length, n + 1)
    end
  end
end
