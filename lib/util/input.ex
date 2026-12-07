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
