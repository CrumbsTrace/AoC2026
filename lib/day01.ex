defmodule Aoc2026.Day01 do
  import Aoc2026.Helpers

  @doc """
    iex> Aoc2026.Day01.run("inputs/day01.txt")
    {114404778, 301848182}
  """
  def run(file) do
    ids_by_frequency =
      parse_number_input(file)
      |> Enum.frequencies()
      |> Enum.sort_by(fn {_, frequency} -> -frequency end)
      |> Enum.map(fn {id, _} -> id end)

    p1 = get_answer(ids_by_frequency)
    p2 = get_answer(Enum.reverse(ids_by_frequency))
    {p1, p2}
  end

  def get_answer(values), do: Enum.take(values, 3) |> Enum.product()
end
