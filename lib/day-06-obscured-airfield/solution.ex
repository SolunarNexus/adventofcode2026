defmodule Solution.Day06 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the sixth day of Advent of Code 2026 @https://adventofcode.com/2026/day/6"
  @anchors [{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}]
  @target 2026

  def part1(path) do
    path
    |> Input.graph!()
    |> center()
  end

  def part2(path) do
    {x, y} =
      path
      |> Input.graph!()
      |> grid_coords()
      |> place(@anchors, @target)

    "#{x},#{y}"
  end

  @doc """
  Returns the light in the middle of a square grid with an odd side length.

  Lights on the edge of the grid have fewer than 4 neighbours. Starting from them,
  the grid is peeled one ring at a time towards the middle. The last ring is the centre.
  """
  def center(graph) do
    border =
      for {id, neighbours} <- graph, MapSet.size(neighbours) < 4, into: MapSet.new(), do: id

    peel(graph, border, border)
  end

  defp peel(graph, seen, ring) do
    next =
      for id <- ring,
          n <- graph[id],
          not MapSet.member?(seen, n),
          into: MapSet.new(),
          do: n

    if Enum.empty?(next) do
      [centre] = Enum.to_list(ring)
      centre
    else
      peel(graph, MapSet.union(seen, next), next)
    end
  end

  @doc """
  Returns the BFS distance from `source` to every light, as `%{id => distance}`.
  """
  def distances(graph, source), do: bfs(graph, %{source => 0}, [source], 1)

  defp bfs(_graph, dist, [], _d), do: dist

  defp bfs(graph, dist, ring, d) do
    next = for id <- ring, n <- graph[id], not Map.has_key?(dist, n), uniq: true, do: n
    bfs(graph, Map.merge(dist, Map.new(next, &{&1, d})), next, d + 1)
  end

  @doc """
  Unfolds the grid: returns `%{id => {row, col}}`, up to rotation and flipping.

  Corner `a` is put at `{0, 0}`, and the nearest other corner `b` at `{0, w}`.
  A light at `{r, c}` is `r + c` steps from `a` and `r + w - c` steps from `b`,
  so its distances to both corners give back its row and column.
  """
  def grid_coords(graph) do
    corners = for {id, neighbours} <- graph, MapSet.size(neighbours) == 2, do: id
    a = Enum.min(corners)
    from_a = distances(graph, a)
    b = corners |> List.delete(a) |> Enum.min_by(&from_a[&1])
    w = from_a[b]
    from_b = distances(graph, b)

    Map.new(from_a, fn {id, da} ->
      db = from_b[id]
      {id, {div(da + db - w, 2), div(da - db + w, 2)}}
    end)
  end

  @doc """
  Returns the real coordinates of light `target`, after the grid is placed so
  that the three `anchors` (`{id, {x, y}}`) are at their given coordinates.

  The target's grid offset from the first anchor is written as `a * v + b * u`,
  where `v` and `u` are the grid offsets to the other two anchors. The same
  `a` and `b` applied to the real offsets give the target's real coordinates,
  whatever the rotation, flip, scale and shift are.
  """
  def place(coords, [{id1, p1}, {id2, p2}, {id3, p3}], target) do
    g1 = coords[id1]
    {vx, vy} = sub(coords[id2], g1)
    {ux, uy} = sub(coords[id3], g1)
    {tx, ty} = sub(coords[target], g1)
    {wx, wy} = sub(p2, p1)
    {zx, zy} = sub(p3, p1)

    # Cramer's rule, keeping `a = an / det` and `b = bn / det` exact.
    det = vx * uy - ux * vy
    an = tx * uy - ux * ty
    bn = vx * ty - tx * vy
    {x1, y1} = p1

    {x1 + exact_div(an * wx + bn * zx, det), y1 + exact_div(an * wy + bn * zy, det)}
  end

  defp sub({a, b}, {c, d}), do: {a - c, b - d}

  defp exact_div(n, d) when rem(n, d) == 0, do: div(n, d)
end
