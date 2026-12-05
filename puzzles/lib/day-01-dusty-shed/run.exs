alias Puzzles.Solution.Day01

IO.puts("Test run:")
Input.path(1, 1, true)
|> Input.integers!()
|> Day01.find_n_most_occurring()
|> IO.inspect(charlists: :as_lists, label: "\tTop N most frequent IDs")
|> Enum.product()
|> IO.inspect(label: "\tThe product")

Input.path(1, 1, true)
|> Input.integers!()
|> Day01.find_n_least_occurring()
|> IO.inspect(charlists: :as_lists, label: "\tTop N least frequent IDs")
|> Enum.product()
|> IO.inspect(label: "\tThe product")

IO.puts("\nSolution run:")
Day01.part1()
|> IO.inspect(label: "\tPart 1")
Day01.part2()
|> IO.inspect(label: "\tPart 2")