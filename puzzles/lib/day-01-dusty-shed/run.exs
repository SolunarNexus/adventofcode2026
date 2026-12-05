alias Puzzles.Solution.Day01

IO.puts("Test run:")
Input.path(1, 1, true)
|> Input.integers!()
|> Day01.find_n_most_occurring()
|> IO.inspect(charlists: :as_lists, label: "Top N most frequent IDs")
|> Enum.product()
|> IO.inspect(label: "The product")

Day01.find_n_least_occurring(Input.path(1, 1, true))
|> IO.inspect(charlists: :as_lists, label: "Top N least frequent IDs")
|> Enum.product()
|> IO.inspect(label: "The product")

IO.puts("\nSolution run:")
Day01.part1()
|> IO.inspect(label: "Part 1")

Day01.find_n_least_occurring()
|> IO.inspect(charlists: :as_lists, label: "Top N least frequent IDs")
|> Enum.product()
|> IO.inspect(label: "The product (part 2 solution)")
