defmodule Util.Input do
  @moduledoc "Helpers for loading puzzle/test input from files."

  @doc "Reads the whole file as a string."
  def read!(path) do
    File.read!(path)
  end

  @doc "Returns the file's lines, without trailing newlines or blank lines."
  def lines!(path) do
    path
    |> read!()
    |> String.split("\n", trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  @doc "Returns all whitespace-separated integers in the file as a list."
  def integers!(path) do
    path
    |> read!()
    |> String.split()
    |> Enum.map(&String.to_integer/1)
  end

  @doc "Streams integers line by line, for very large files."
  def stream_integers!(path) do
    path
    |> File.stream!()
    |> Stream.map(&String.trim/1)
    |> Stream.reject(&(&1 == ""))
    |> Stream.map(&String.to_integer/1)
  end

  @pattern ~r/\[([^\]]+)\]/
  @doc "Parses an input for Aoc Day 5."
  def buttons!(path) do
    line = read!(path)

    @pattern
    |> Regex.scan(line, capture: :all_but_first)
    |> Enum.map(fn [label] -> parse_button(label) end)
  end

  defp parse_button("bksp"), do: :bksp
  defp parse_button("oct"), do: :oct
  defp parse_button("*" <> n), do: {:mul, String.to_integer(n)}
  defp parse_button("/" <> n), do: {:div, String.to_integer(n)}
  defp parse_button(<<a, "->", b>>), do: {:replace, <<a>>, <<b>>}
  defp parse_button(digit), do: {:append, String.to_integer(digit)}

  @doc "Parses the input and creates an undirected graph `%{id => MapSet of neighbours}`."
  def graph!(path) do
    path
    |> lines!()
    |> Enum.flat_map(&edges/1)
    |> Enum.reduce(%{}, fn {a, b}, acc ->
      Map.update(acc, a, MapSet.new([b]), &MapSet.put(&1, b))
    end)
  end

  defp edges(line) do
    [id | neighbours] = line |> String.split(["-", ","]) |> Enum.map(&String.to_integer/1)
    Enum.flat_map(neighbours, &[{id, &1}, {&1, id}])
  end

  def instructions!(path) do
    path
    |> lines!()
    |> Enum.map(&instruction(&1))
  end

  defp instruction(line) do
    Enum.find_value(instruction_patterns(), :unknown, fn {pattern, handler} ->
      case Regex.run(pattern, line, capture: :all_but_first) do
        nil -> nil
        groups -> handler.(groups)
      end
    end)
  end

  defp instruction_patterns do
    [
      {~r/^(\w+) is at (\d+),(\d+)$/,
       fn [name, x, y] -> {:at, name, String.to_integer(x), String.to_integer(y)} end},
      {~r/^(\w+) is ([+|-]?\d+),([+|-]?\d+) from (\w+)$/,
       fn [dest, dx, dy, from] ->
         {:from, dest, from, String.to_integer(dx), String.to_integer(dy)}
       end},
      {~r/^(\w+) is between (\w+) and (\w+)$/, fn [middle, a, b] -> {:between, middle, a, b} end}
    ]
  end

  def password_params!(path) do
    path
    |> lines!()
    |> Map.new(&password_param(&1))
  end

  defp password_param("Seed: " <> seed), do: {:seed, seed}
  defp password_param("Password start: " <> offset), do: {:offset, String.to_integer(offset)}
  defp password_param("Password length: " <> length), do: {:length, String.to_integer(length)}

  @doc "Parses a character grid into a map `%{{row, col} => char}`."
  def grid!(path) do
    path
    |> lines!()
    |> to_grid()
  end

  @doc "Turns grid lines into a map `%{{row, col} => char}`."
  def to_grid(lines) do
    for {line, row} <- Enum.with_index(lines),
        {char, col} <- Enum.with_index(String.graphemes(line)),
        into: %{},
        do: {{row, col}, char}
  end

  def robot_groups!(path) do
    path
    |> read!()
    |> String.split("\n\n", trim: true)
    |> Enum.map(&parse_robot_group(&1))
  end

  def parse_robot_group(area) do
    area =
      area
      |> String.split("\n", trim: true)
      |> Enum.map(&String.graphemes/1)

    cells =
      for {line, row} <- Enum.with_index(area),
          {char, col} <- Enum.with_index(line),
          char in ["@", "S"],
          do: {char, {row, col}}

    robots = for {"@", pos} <- cells, do: pos
    shelters = for {"S", pos} <- cells, do: pos

    {{:robots, robots}, {:shelters, shelters}, {:area, area}}
  end

  @doc "Creates a standardized path to the (test) input file identified by day and part."
  def path(day, part, test_input \\ false) do
    prefix =
      case test_input do
        false -> "part"
        true -> "test"
      end

    file = "#{prefix}-#{part}.txt"
    day_dir = "day-" <> String.pad_leading(Integer.to_string(day), 2, "0")
    Path.join([:code.priv_dir(:advent_of_code_2026), "input", day_dir, file])
  end
end
