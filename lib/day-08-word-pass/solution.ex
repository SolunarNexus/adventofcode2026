defmodule Solution.Day08 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the eighth day of Advent of Code 2026 @https://adventofcode.com/2026/day/8"

  def part1(path) do
    path
    |> Input.password_params!()
    |> generate_password()
  end

  def part2(path) do
    path
    |> Input.password_params!()
    |> Map.update(:offset, :unknown, &(&1 + 100_000_000_000_000))
    |> generate_password()
  end

  @doc """
  Generates a password from given `seed` and `length`.
  """
  def generate_password(%{:seed => seed, :offset => offset, :length => length}) do
    for position <- (offset - 1)..(offset + length - 2)//1, into: "" do
      seed_char_at(seed, position)
    end
  end

  @doc """
  Returns the character at 0-based `position` of the expanded `seed` without building
  the expansion. The `n`-th appended chunk is reversed `seed[n - 1 .. 2n - 2]`, so a
  position inside it maps back to an earlier position until it lands in the seed.
  """
  def seed_char_at(seed, position)
  def seed_char_at("", _), do: ""

  def seed_char_at(seed, position) when position < byte_size(seed),
    do: binary_part(seed, position, 1)

  def seed_char_at(<<_>> = seed, _), do: seed

  def seed_char_at(seed, position) do
    chunk_offset = position - byte_size(seed)
    n = chunk_number(chunk_offset)
    index_in_chunk = chunk_offset - triangle(n - 1)

    seed_char_at(seed, 2 * n - 2 - index_in_chunk)
  end

  # Smallest `n` whose chunk ends after `chunk_offset`, i.e. triangle(n) > chunk_offset.
  defp chunk_number(chunk_offset) do
    estimate = trunc((:math.sqrt(8 * chunk_offset + 1) - 1) / 2)
    adjust_chunk_number(estimate, chunk_offset)
  end

  defp adjust_chunk_number(n, chunk_offset) do
    cond do
      triangle(n) <= chunk_offset -> adjust_chunk_number(n + 1, chunk_offset)
      triangle(n - 1) > chunk_offset -> adjust_chunk_number(n - 1, chunk_offset)
      true -> n
    end
  end

  defp triangle(n), do: div(n * (n + 1), 2)
end
