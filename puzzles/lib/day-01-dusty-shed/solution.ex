defmodule Puzzles.Solution.Day01 do
  alias Input

  def find_n_most_occurring(path \\ Input.path(1, 1), n \\ 3)

  def find_n_most_occurring(path, n) when is_binary(path) and is_integer(n) do
    Input.integers!(path)
    |> find_n_most_occurring(n)
  end

  def find_n_most_occurring(numbers, n) do
    numbers
    |> top_counts(n)
    |> Enum.map(&elem(&1, 0))
  end

  def find_n_least_occurring(path \\ Input.path(1, 1), n \\ 3)

  def find_n_least_occurring(path, n) when is_binary(path) and is_integer(n) do
    Input.integers!(path)
    |> find_n_least_occurring(n)
  end

  def find_n_least_occurring(numbers, n) do
    numbers
    |> least_counts(n)
    |> Enum.map(&elem(&1, 0))
  end

  defp top_counts(numbers, n) do
    numbers
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_num, count} -> count end, :desc)
    |> Enum.take(n)
  end

  defp least_counts(numbers, n) do
    numbers
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_num, count} -> count end, :asc)
    |> Enum.take(n)
  end
end
