defmodule Solution.Day10 do
  use Solution

  @moduledoc "Solution for the tenth day of Advent of Code 2026 @https://adventofcode.com/2026/day/10"

  def part1(path) do
    path
    |> Util.Input.robot_groups!()
    |> Enum.map(&find_shelter_for_group(&1))
    |> Enum.map(&Enum.sum(&1))
    |> Enum.product()
  end

  def part2(path) do
    path
    |> Util.Input.robot_groups!()
    |> Enum.map(&broadcast_steps/1)
    |> Enum.product()
  end

  @directions [{-1, 0}, {1, 0}, {0, -1}, {0, 1}]

  @doc """
  Returns the fewest broadcast instructions after which every robot of the group
  stands on a shelter at the same time, or `nil` if that is impossible.
  """
  def broadcast_steps(%{robots: robots, area: area}) do
    distances = shelter_distances(area)
    start = Enum.uniq_by(robots, &relative_compartment(&1, distances))

    if Enum.all?(start, &Map.has_key?(distances, &1)) do
      h = estimate(start, distances)
      search(:gb_sets.singleton({h, 0, start}), %{start => 0}, moves(distances, area), distances)
    end
  end

  # For each instruction, a map from every open cell to where a robot there ends up.
  defp moves(distances, area) do
    for dir <- @directions do
      Map.new(distances, fn {pos, _} -> {pos, move(pos, dir, area)} end)
    end
  end

  @doc "Moves a robot one step in `direction`, or leaves it in place if a wall is in the way."
  def move({row, col} = pos, {dr, dc}, area) do
    next = {row + dr, col + dc}
    if area[next] in ["#", nil], do: pos, else: next
  end

  # A* over robot placements. The open set is ordered by `{steps + estimate, -steps}`, so ties
  # go to the placement that is further along; `best` holds the fewest steps found per placement.
  defp search(open, best, moves, distances) do
    if :gb_sets.is_empty(open), do: nil, else: expand_best(open, best, moves, distances)
  end

  defp expand_best(open, best, moves, distances) do
    {{f, neg_steps, state}, open} = :gb_sets.take_smallest(open)
    steps = -neg_steps

    cond do
      f == steps ->
        steps

      steps > best[state] ->
        search(open, best, moves, distances)

      true ->
        {open, best} =
          for table <- moves,
              next = Enum.map(state, &table[&1]),
              # Numbers sort before atoms, so an unseen placement always counts as improved.
              Map.get(best, next, :unseen) > steps + 1,
              reduce: {open, best} do
            {open, best} ->
              f = steps + 1 + estimate(next, distances)
              {:gb_sets.add({f, -(steps + 1), next}, open), Map.put(best, next, steps + 1)}
          end

        search(open, best, moves, distances)
    end
  end

  # An instruction brings each robot at most one step closer to its shelter, so the largest
  # remaining distance never overestimates. It is 0 exactly when every robot is sheltered.
  defp estimate(state, distances), do: state |> Enum.map(&distances[&1]) |> Enum.max()

  # Steps from every open cell to the nearest shelter of its compartment; compartments are
  # walled off from each other, so one search from all shelters at once covers them all.
  defp shelter_distances(area) do
    shelters = for {pos, "S"} <- area, do: pos
    distances_from(shelters, 0, Map.new(shelters, &{&1, 0}), area)
  end

  defp distances_from([], _step, distances, _area), do: distances

  defp distances_from(frontier, step, distances, area) do
    next =
      frontier
      |> Enum.flat_map(&open_neighbours(&1, area))
      |> Enum.reject(&Map.has_key?(distances, &1))
      |> Enum.uniq()

    distances_from(next, step + 1, Enum.reduce(next, distances, &Map.put(&2, &1, step + 1)), area)
  end

  # Robots whose compartments look the same from where they start always move alike. A
  # compartment is described by its cells' distances, keyed relative to the robot.
  defp relative_compartment({row, col} = start, distances) do
    start
    |> reachable(MapSet.new([start]), distances)
    |> MapSet.new(fn {r, c} = cell -> {{r - row, c - col}, distances[cell]} end)
  end

  defp reachable({row, col}, seen, distances) do
    [{row + 1, col}, {row, col + 1}, {row - 1, col}, {row, col - 1}]
    |> Enum.filter(&Map.has_key?(distances, &1))
    |> Enum.reduce(seen, fn cell, seen ->
      if MapSet.member?(seen, cell),
        do: seen,
        else: reachable(cell, MapSet.put(seen, cell), distances)
    end)
  end

  def find_shelter_for_group(%{:robots => robots, :area => area}) do
    robots
    |> Enum.map(&find_shelter(&1, area, MapSet.new()))
  end

  @doc "Returns the number of steps from `pos` to the closest shelter, or `nil` if none is reachable."
  def find_shelter(pos, area, seen) do
    if MapSet.member?(seen, pos),
      do: nil,
      else: visit(area[pos], pos, area, MapSet.put(seen, pos))
  end

  defp visit("S", _pos, _area, _seen), do: 0

  defp visit(cell, pos, area, seen) when cell in ["@", "."] do
    pos
    |> open_neighbours(area)
    |> Enum.map(&find_shelter(&1, area, seen))
    |> Enum.reject(&is_nil/1)
    |> Enum.min(fn -> nil end)
    |> then(&(&1 && &1 + 1))
  end

  defp visit(_wall, _pos, _area, _seen), do: nil

  defp open_neighbours({row, col}, area) do
    [{row + 1, col}, {row, col + 1}, {row - 1, col}, {row, col - 1}]
    |> Enum.reject(&(area[&1] in ["#", nil]))
  end
end
