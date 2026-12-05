alias Puzzles.Solution.Day01

IO.puts("Test run:")
Day01.find_n_most_occurring(Input.path(1, 1, true))
|> IO.inspect(charlists: :as_lists, label: "Top N most frequent IDs")
|> Enum.product()
|> IO.inspect(label: "The product (part 1 solution)")

IO.puts("\nSolution run:")
Day01.find_n_most_occurring()
|> IO.inspect(charlists: :as_lists, label: "Top N most frequent IDs")
|> Enum.product()
|> IO.inspect(label: "The product (part 1 solution)")