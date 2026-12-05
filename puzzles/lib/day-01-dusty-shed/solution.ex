defmodule Puzzles.Solution.Day01 do
  alias Input

  def part1(path \\ Input.path(1, 1), n \\ 3) do
    Input.integers!(path)
    |> find_first_n_occurring(n, :maximum)
    |> Enum.product()
  end

  def find_n_most_occurring(numbers, n \\ 3) do
    numbers
    |> find_first_n_occurring(n, :maximum)
  end

  def find_n_least_occurring(path \\ Input.path(1, 1), n \\ 3)

  def find_n_least_occurring(path, n) when is_binary(path) and is_integer(n) do
    Input.integers!(path)
    |> find_first_n_occurring(n, :minimum)
  end

  def find_n_least_occurring(numbers, n) do
    numbers
    |> least_counts(n)
    |> Enum.map(&elem(&1, 0))
  end

  defp find_first_n_occurring(numbers, n, occurrence) do
    numbers
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_num, count} -> count end, sort_order(occurrence))
    |> Enum.take(n)
    |> Enum.map(&elem(&1, 0))
  end

  defp sort_order(:minimum), do: :asc
  defp sort_order(:maximum), do: :desc

  defp least_counts(numbers, n) do
    numbers
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_num, count} -> count end, :asc)
    |> Enum.take(n)
  end
end
