defmodule Aoc2026.Day04 do
  @doc """
  iex> Aoc2026.Day04.run("inputs/day04.txt")
  {8029, 1605}
  """
  def run(file) do
    input = Helpers.read_lines(file, :charlists)

    p1 = Enum.reduce(input, 0, fn line, acc -> acc + shortest_pattern(line) end)
    p2 = shortest_pattern(List.flatten(input))
    {p1, p2}
  end

  defp shortest_pattern(chars) do
    Enum.find(1..length(chars), fn n -> matching(Enum.take(chars, n), Enum.drop(chars, n), n) end)
  end

  defp matching(_, [], _), do: true

  defp matching(pattern, chars, n) do
    {new_pattern, matches} = check(pattern, Enum.take(chars, n), pattern, 0)
    matches and matching(new_pattern, Enum.drop(chars, n), n)
  end

  defp check(_, [], full_pattern, _), do: {full_pattern, true}
  defp check(pattern, chunk, full_pattern, i) do
    l = List.first!(pattern)
    r = List.first!(chunk)

    matches = (l == r or l == ?? or r == ??)
    if matches do
      if l == ?? and r != ?? do
        new_pattern = List.replace_at(full_pattern, i, r)
        check(Enum.drop(pattern, 1), Enum.drop(chunk, 1), new_pattern, i + 1)
      else
        check(Enum.drop(pattern, 1), Enum.drop(chunk, 1), full_pattern, i + 1)
      end
    else
      {full_pattern, false}
    end
  end
end
