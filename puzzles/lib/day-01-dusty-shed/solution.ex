defmodule Puzzles.Solution.Day01 do
  alias Puzzles.Input
  use Puzzles.Solution

  @moduledoc "Solution for the first day of Advent of Code 2026 @https://adventofcode.com/2026/day/1"

  @impl true
  def part1(path, n \\ 3) do
    Input.integers!(path)
    |> find_first_n_occurring(n, :maximum)
    |> log("most #{n} occurring numbers")
    |> Enum.product()
  end

  @impl true
  def part2(path, n \\ 3) do
    Input.integers!(path)
    |> find_first_n_occurring(n, :minimum)
    |> log("least #{n} occurring numbers")
    |> Enum.product()
  end

  def find_n_most_occurring(numbers, n \\ 3) do
    numbers
    |> find_first_n_occurring(n, :maximum)
  end

  def find_n_least_occurring(numbers, n \\ 3) do
    numbers
    |> find_first_n_occurring(n, :minimum)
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
end
