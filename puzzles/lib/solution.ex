defmodule Puzzles.Solution do
  @moduledoc "Contract every day solution module follows."

  @callback part1(path :: term()) :: term()
  @callback part2(path :: term()) :: term()

  @optional_callbacks part1: 1, part2: 1

  defmacro __using__(_opts) do
    quote do
      @behaviour Puzzles.Solution
      import Puzzles.Solution, only: [log: 2]
    end
  end

  @doc "Prints an intermediate result list and returns it unchanged."
  def log(value, label) do
    IO.puts("  #{label}: #{inspect(value, charlists: :as_lists, limit: 20)}")
    value
  end
end
