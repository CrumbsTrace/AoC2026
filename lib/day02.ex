defmodule Aoc2026.Day02 do
  @doc """
  iex> Aoc2026.Day02.run("inputs/day02.txt")
  {3969, 6463}
  """
  def run(file) do
    input = Helpers.read_chars(file) |> Enum.map(&map_to_number/1)
    p1 = sum_distance(input) |> Pair.second()
    p2 = sum_distance(Enum.sort_by(input, &(-distance(&1, 0)))) |> Pair.second()
    {p1, p2}
  end

  defp sum_distance(input) do
    Enum.reduce(input, {0, 0}, fn current, {prev, acc} ->
      {current, acc + distance(current, prev)}
    end)
  end

  defp distance(current, prev) do
    diff = current - prev

    cond do
      diff > 0 -> diff
      true -> diff + 6
    end
  end

  defp map_to_number(char) do
    case char do
      ?r -> 0
      ?o -> 1
      ?y -> 2
      ?g -> 3
      ?b -> 4
      ?v -> 5
    end
  end
end
