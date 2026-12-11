defmodule Solution.Day07 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the seventh day of Advent of Code 2026 @https://adventofcode.com/2026/day/7"

  @shovel_point "SHOVEL"
  @barrel_of_quantum_uncertainty_point "X"

  def part1(path) do
    path
    |> Input.instructions!()
    |> solve_equations()
    |> Map.fetch!(@shovel_point)
  end

  def part2(path) do
    path
    |> Input.instructions!()
    |> solve_equations()
    |> Map.fetch!(@barrel_of_quantum_uncertainty_point)
  end

  @doc """
  Turns an instruction into a linear equation along one `axis` (0 for x, 1 for y): a map of point coefficients plus a
  `:constant`, all adding up to zero.

      iex> Solution.Day07.equation({:from, "B", "A", 3, -4}, 1)
      %{"B" => 1, "A" => -1, :constant => 4}
  """
  def equation({:at, point, x, y}, axis),
    do: linear([{point, 1}, {:constant, -elem({x, y}, axis)}])

  def equation({:from, dest, src, dx, dy}, axis),
    do: linear([{dest, 1}, {src, -1}, {:constant, -elem({dx, dy}, axis)}])

  def equation({:between, point, a, b}, _axis), do: linear([{point, 2}, {a, -1}, {b, -1}])

  @doc """
  Solves the instructions as linear equations, separately for each axis. Returns the coordinates of every point the
  equations determine; points they leave free are missing. Raises on contradicting instructions, or when solving would
  need a fraction.
  """
  def solve_equations(instructions) do
    [xs, ys] = for axis <- [0, 1], do: solve_axis(instructions, axis)
    Map.new(xs, fn {point, x} -> {point, {x, Map.fetch!(ys, point)}} end)
  end

  defp solve_axis(instructions, axis) do
    instructions
    |> Enum.reduce(%{}, &add_equation(equation(&1, axis), &2))
    |> determined_points()
  end

  # Pivots map a point to its equation scaled to coefficient 1 for that point, mentioning no other pivot.
  defp add_equation(equation, pivots) do
    equation =
      pivots
      |> Map.take(Map.keys(equation))
      |> Enum.reduce(equation, fn {point, pivot}, equation -> cancel(equation, point, pivot) end)

    points = Map.delete(equation, :constant)

    cond do
      points != %{} -> add_pivot(pivots, equation, Enum.min_by(points, fn {_, k} -> abs(k) end))
      equation == %{} -> pivots
      true -> raise ArgumentError, "contradicting instruction"
    end
  end

  defp add_pivot(pivots, equation, {point, k}) do
    pivot = Map.new(equation, fn {other, c} -> {other, div(c, k)} end)

    pivots
    |> Map.new(fn {other, other_pivot} -> {other, cancel(other_pivot, point, pivot)} end)
    |> Map.put(point, pivot)
  end

  # Removes `point` from `equation` by subtracting the point's pivot as many times as its coefficient.
  defp cancel(equation, point, pivot) do
    case equation do
      %{^point => k} -> add(equation, pivot, -k)
      _ -> equation
    end
  end

  defp determined_points(pivots) do
    for {point, pivot} <- pivots, Map.drop(pivot, [point, :constant]) == %{}, into: %{} do
      {point, -Map.get(pivot, :constant, 0)}
    end
  end

  defp linear(terms),
    do: Enum.reduce(terms, %{}, fn {point, k}, equation -> add(equation, %{point => k}, 1) end)

  # Adds `factor * more` to `equation`, dropping terms that become zero.
  defp add(equation, more, factor) do
    Enum.reduce(more, equation, fn {point, k}, equation ->
      sum = Map.get(equation, point, 0) + k * factor
      if sum == 0, do: Map.delete(equation, point), else: Map.put(equation, point, sum)
    end)
  end
end
