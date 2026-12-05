defmodule Mix.Tasks.Solve do
  use Mix.Task

  @moduledoc "Runs a puzzle solution: mix solve DAY [PART]"

  @impl Mix.Task
  def run(args) do
    Mix.Task.run("app.start")

    case Enum.map(args, &String.to_integer/1) do
      [day] -> Puzzles.Runner.run(day)
      [day, part] -> Puzzles.Runner.run(day, part)
      _ -> Mix.shell().error("Usage: mix solve DAY [PART]")
    end
  end
end
