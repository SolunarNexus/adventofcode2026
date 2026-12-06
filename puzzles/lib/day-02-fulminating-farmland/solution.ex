defmodule Puzzles.Solution.Day02 do
  use Puzzles.Solution
  alias Puzzles.Input

  @moduledoc "Solution for the second day of Advent of Code 2026 @https://adventofcode.com/2026/day/2"

  @waypoints {?r, ?o, ?y, ?g, ?b, ?v}
  @waypoint_list Tuple.to_list(@waypoints)

  def part1(path) do
    Input.read!(path)
    |> follow_program()
  end

  def part2(path) do
    Input.read!(path)
    |> rearrange()
    |> log("rearranged program")
    |> follow_program()
  end

  @doc """
  Follows waypoints according to given program. Waypoints are a repeating pattern of colors `r` (red), `o` (orange),
    `y` (yellow), `g` (green), `b` (blue), and `v` (violet). Program is a string consisting of these characters.
  On each step the closest waypoint is followed and its distance recorded. Upon completion, a total distance traveled
    is returned.
  """
  def follow_program(program, position \\ 0)
  def follow_program("", position), do: position

  def follow_program(<<color :: utf8, rest :: binary>>, position),
      do: follow_program(rest, walk_to_waypoint(color, position + 1))

  defp walk_to_waypoint(color, _) when color not in @waypoint_list,
       do: raise(ArgumentError, message: "Invalid waypoint provided: #{<<color :: utf8>>}")

  defp walk_to_waypoint(color, position)
       when elem(@waypoints, rem(position, tuple_size(@waypoints))) == color,
       do: position

  defp walk_to_waypoint(color, position), do: walk_to_waypoint(color, position + 1)

  @doc """
  Rearranges the given program so that it gives the maximum possible distance when following waypoints.
  """
  def rearrange(program) do
    program
    |> String.to_charlist()
    |> Enum.sort_by(&waypoint_rank/1, :desc)
    |> List.to_string()
  end

  defp waypoint_rank(?r), do: tuple_size(@waypoints)

  defp waypoint_rank(color),
       do:
         Enum.find_index(@waypoint_list, &(&1 == color)) ||
           raise(ArgumentError, message: "Invalid waypoint provided: #{<<color :: utf8>>}")
end
