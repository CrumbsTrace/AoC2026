defmodule Aoc2026.Day01 do
  @doc """
    iex> Aoc2026.Day01.run("inputs/day01.txt")
    {114404778, 301848182}
  """
  def run(file) do
    ids_by_frequency =
      file
      |> Helpers.read_lines(:integer)
      |> Enum.frequencies()
      |> Enum.sort_by(&Pair.second/1)
      |> Enum.map(&Pair.first/1)

    p1 = solve(Enum.reverse(ids_by_frequency))
    p2 = solve(ids_by_frequency)
    {p1, p2}
  end

  defp solve(ids_by_frequency) do
    ids_by_frequency
    |> Enum.take(3)
    |> Enum.product()
  end
end
