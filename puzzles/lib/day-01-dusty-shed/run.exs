alias Puzzles.Solution.Day01

Day01.find_n_most_occurring()
|> IO.inspect(charlists: :as_lists, label: "Top N most frequent IDs")
|> Enum.product()
|> IO.inspect(label: "The product")