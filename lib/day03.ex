defmodule Aoc2026.Day03 do
  @doc """
  iex> Aoc2026.Day03.run("inputs/day03.txt")
  {322, 1281}
  """
  def run(file) do
    trees = Helpers.get_coords(file, fn c -> c == ?# end)
    tree_table = :ets.new(:trees, [:set, :protected]) 
    :ets.insert(tree_table, Enum.map(trees, &({&1, true})))
    p1 = solve(trees, tree_table, false)
    p2 = solve(trees, tree_table, true)
    {p1, p2}
  end

  defp solve(trees, tree_table, rotate) do
    max_y = Enum.max_by(trees, &Pair.second/1)
    # List comprehension gods please don't strike me down
    for {x1, y1} <- trees,
        {x2, y2} <- trees,
        x2 >= x1,
        y2 > y1,
        rotate or x2 == x1,
        x1 - (y2 - y1) >= 0,
        y1 + (x2 - x1) <= max_y,
        :ets.member(tree_table, {x1 - (y2 - y1), y1 + (x2 - x1)}),
        :ets.member(tree_table, {x2 - (y2 - y1), y2 + (x2 - x1)}),
        reduce: 0 do
      acc -> 1 + acc
    end
  end
end
