defmodule Puzzles.Solution.Day01 do
  alias Input

  def find_n_most_occurring(n \\ 3, path \\ Input.path(1, 1))

  def find_n_most_occurring(n, path) when is_integer(n) do
    Input.integers!(path)
    |> find_n_most_occurring(n)
  end

  def find_n_most_occurring(numbers, n) when is_list(numbers) do
    numbers
    |> top_counts(n)
    |> Enum.map(&elem(&1, 0))
  end

  defp top_counts(numbers, n) do
    numbers
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_num, count} -> count end, :desc)
    |> Enum.take(n)
  end
end
