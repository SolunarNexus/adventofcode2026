defmodule Solution.Day09 do
  use Solution
  alias Util.Input

  @moduledoc "Solution for the ninth day of Advent of Code 2026 @https://adventofcode.com/2026/day/9"

  @shapes %{
    "|" => [:up, :down],
    "-" => [:left, :right],
    "F" => [:down, :right],
    "7" => [:down, :left],
    "L" => [:up, :right],
    "J" => [:up, :left]
  }

  @print_times %{"|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13}

  @directions [:up, :down, :left, :right]

  @shape_by_connections Map.new(@shapes, fn {shape, connections} -> {connections, shape} end)

  def part1(path) do
    path
    |> Input.grid!()
    |> deduce_traces()
    |> print_time()
  end

  def part2(path) do
    path
    |> Input.grid!()
    |> repair_loop()
    |> print_time()
  end

  @doc """
  Replaces every damaged trace (`.`) whose shape is forced by its known neighbours.

  Works through a list of damaged positions. Deducing a tile can only help its own
  damaged neighbours, so only those are queued again.
  """
  def deduce_traces(grid) do
    damaged = for {position, "."} <- grid, do: position
    deduce(grid, damaged)
  end

  defp deduce(grid, []), do: grid

  defp deduce(grid, [position | rest]) do
    with "." <- grid[position],
         [shape] <- fitting_shapes(grid, position) do
      grid
      |> Map.put(position, shape)
      |> deduce(damaged_neighbours(grid, position) ++ rest)
    else
      _ -> deduce(grid, rest)
    end
  end

  @doc """
  Returns the shapes that agree with every known neighbour of `position`. An edge or
  obstruction forbids a connection, a known trace forces one exactly when it connects
  back, and a damaged neighbour tells us nothing.
  """
  def fitting_shapes(grid, position) do
    for {shape, connections} <- @shapes,
        Enum.all?(@directions, &agrees?(grid, position, connections, &1)),
        do: shape
  end

  defp agrees?(grid, position, connections, direction) do
    case neighbour_link(grid, position, direction) do
      :unknown -> true
      links_back -> links_back == direction in connections
    end
  end

  # Whether the neighbour in `direction` connects back to `position`, or `:unknown` if damaged.
  defp neighbour_link(grid, position, direction) do
    case Map.get(grid, step(position, direction), "#") do
      "." -> :unknown
      "#" -> false
      shape -> opposite(direction) in @shapes[shape]
    end
  end

  defp damaged_neighbours(grid, position) do
    for direction <- @directions,
        neighbour = step(position, direction),
        grid[neighbour] == ".",
        do: neighbour
  end

  defp step({row, col}, :up), do: {row - 1, col}
  defp step({row, col}, :down), do: {row + 1, col}
  defp step({row, col}, :left), do: {row, col - 1}
  defp step({row, col}, :right), do: {row, col + 1}

  defp opposite(:up), do: :down
  defp opposite(:down), do: :up
  defp opposite(:left), do: :right
  defp opposite(:right), do: :left

  @doc """
  Repairs every damaged trace so that all traces form a single closed loop.

  Rather than whole tiles, it decides the links between neighbouring tiles: linked,
  cut, or still undecided. Two rules repeat until nothing changes:

    * every tile has exactly two links
    * a link must not close a loop before the loop covers every tile

  Path fragments are tracked by their `ends` (`endpoint => other endpoint`), so the
  second rule is a single lookup.
  """
  def repair_loop(grid) do
    tiles = for {position, tile} <- grid, tile != "#", do: position
    empty_loop = %{links: %{}, ends: %{}, linked: 0, size: length(tiles)}

    loop =
      grid
      |> known_links()
      |> Enum.reduce(empty_loop, fn {a, b, linked?}, loop ->
        loop |> decide(a, b, linked?) |> elem(0)
      end)
      |> close_loop(grid, tiles)

    Map.new(grid, fn
      {position, "#"} -> {position, "#"}
      {position, _} -> {position, @shape_by_connections[linked_sides(loop, grid, position)]}
    end)
  end

  # Links (and cuts) given by the undamaged traces.
  defp known_links(grid) do
    for {position, tile} <- grid,
        Map.has_key?(@shapes, tile),
        {direction, neighbour} <- open_sides(grid, position),
        do: {position, neighbour, direction in @shapes[tile]}
  end

  defp close_loop(loop, _grid, []), do: loop

  defp close_loop(loop, grid, [tile | rest]) do
    {loop, touched} = settle(loop, grid, tile)
    close_loop(loop, grid, touched ++ rest)
  end

  # Applies both rules to one tile, returning the tiles whose situation changed.
  defp settle(loop, grid, tile) do
    neighbours = for {_direction, neighbour} <- open_sides(grid, tile), do: neighbour
    linked = Enum.count(neighbours, &(link_state(loop, tile, &1) == true))

    {closing, undecided} =
      neighbours
      |> Enum.filter(&(link_state(loop, tile, &1) == nil))
      |> Enum.split_with(&closes_early?(loop, tile, &1))

    decisions =
      cond do
        linked == 2 -> cut(closing ++ undecided)
        linked + length(undecided) == 2 -> cut(closing) ++ join(undecided)
        true -> cut(closing)
      end

    Enum.reduce(decisions, {loop, []}, fn {neighbour, linked?}, {loop, touched} ->
      {loop, changed} = decide(loop, tile, neighbour, linked?)
      {loop, changed ++ touched}
    end)
  end

  defp cut(neighbours), do: Enum.map(neighbours, &{&1, false})
  defp join(neighbours), do: Enum.map(neighbours, &{&1, true})

  defp closes_early?(loop, tile, neighbour),
    do: loop.ends[tile] == neighbour and loop.linked + 1 < loop.size

  # Records the link between `a` and `b` unless already decided; returns the touched tiles.
  defp decide(loop, a, b, linked?) do
    key = link_key(a, b)

    cond do
      Map.has_key?(loop.links, key) -> {loop, []}
      linked? -> connect(loop, a, b)
      true -> {put_in(loop.links[key], false), [a, b]}
    end
  end

  # Joins the fragments ending in `a` and `b`; their far ends become each other's ends.
  defp connect(loop, a, b) do
    far_a = Map.get(loop.ends, a, a)
    far_b = Map.get(loop.ends, b, b)

    ends =
      loop.ends
      |> Map.drop([a, b])
      |> Map.merge(%{far_a => far_b, far_b => far_a})

    loop = %{
      loop
      | links: Map.put(loop.links, link_key(a, b), true),
        ends: ends,
        linked: loop.linked + 1
    }

    {loop, [a, b, far_a, far_b]}
  end

  defp link_state(loop, a, b), do: loop.links[link_key(a, b)]

  defp link_key(a, b), do: {min(a, b), max(a, b)}

  defp linked_sides(loop, grid, position) do
    for {direction, neighbour} <- open_sides(grid, position),
        link_state(loop, position, neighbour),
        do: direction
  end

  # Neighbouring positions inside the grid that are not obstructions, in `@directions` order.
  defp open_sides(grid, position) do
    for direction <- @directions,
        neighbour = step(position, direction),
        Map.get(grid, neighbour, "#") != "#",
        do: {direction, neighbour}
  end

  @doc """
  Sums the print time of all traces: each base time is multiplied by the position
  factor `1 + row + 1000 * col`. Obstructions and damaged tiles cost nothing.
  """
  def print_time(grid) do
    grid
    |> Enum.map(fn {position, tile} ->
      Map.get(@print_times, tile, 0) * position_factor(position)
    end)
    |> Enum.sum()
  end

  defp position_factor({row, col}), do: 1 + row + 1000 * col
end
