defmodule Puzzles.Runner do
  alias Puzzles.Input

  @moduledoc "Runs the solution for specific day."

  def run(day, parts \\ [1, 2])

  def run(day, part) when is_integer(part) do
    run(day, [part])
  end

  def run(day, parts) do
    module = module_for(day)
    IO.puts("== Day #{day} (#{inspect(module)}) ==")
    Enum.each(parts, &run_part(module, day, &1))
  end

  defp module_for(day) do
    module = Module.concat(Puzzles.Solution, "Day" <> String.pad_leading("#{day}", 2, "0"))

    case Code.ensure_loaded(module) do
      {:module, ^module} -> module
      {:error, _} -> raise ArgumentError, "no solution module #{inspect(module)} for day #{day}"
    end
  end

  defp run_part(module, day, part) do
    fun = :"part#{part}"

    if function_exported?(module, fun, 1) do
      IO.puts("Part #{part}:")
      {micros, result} = :timer.tc(fn -> apply(module, fun, [get_path(day, part)]) end)
      IO.puts("  => #{inspect(result, charlists: :as_lists)}  (#{micros / 1000} ms)")
    else
      IO.puts("Part #{part}: not implemented")
    end
  end

  defp get_path(day, part) do
    path = Input.path(day, part)
    # part 2 often reuses the part 1 input
    if File.exists?(path), do: path, else: Input.path(day, 1)
  end
end
