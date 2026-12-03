defmodule Aoc2026.Day03 do
  @doc """
  iex> Aoc2026.Day03.run("inputs/day03.txt")
  {322, 1281}
  """
  def run(file) do
    trees = Helpers.get_coords(file, fn c -> c == ?# end)
    p1 = solve(trees, false)
    p2 = solve(trees, true)
    {p1, p2}
  end

  defp solve(trees, rotate) do
    {min_x, max_x} = Enum.min_max(Enum.map(trees, &Pair.first/1))
    {min_y, max_y} = Enum.min_max(Enum.map(trees, &Pair.second/1))

    # forgive me list comprehension gods
    for x <- min_x..max_x,
        y <- min_y..max_y,
        size <- Range.new(1, max(max_x - x, max_y - y), 1),
        offset <- Range.new(0, max_offset(size, rotate), 1),
        MapSet.member?(trees, {x + offset, y}),
        MapSet.member?(trees, {x, y + size - offset}),
        MapSet.member?(trees, {x + size, y + offset}),
        MapSet.member?(trees, {x + size - offset, y + size}),
        reduce: 0 do
      acc -> 1 + acc
    end
  end

  defp max_offset(_, false), do: 0
  defp max_offset(size, true), do: size - 1
end
