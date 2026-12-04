defmodule Puzzles.Day01.Solution do
  alias Input

  def part1 do
    Input.path(1, 1)
    |> Input.integers!()
    |> top_counts()
    |> Enum.map(&elem(&1, 0))
  end

  defp top_counts(numbers, n \\ 3) do
    numbers
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_num, count} -> count end, :desc)
    |> Enum.take(n)
  end
end
