defmodule Aoc2026.Day08 do
  @doc """
  iex> Aoc2026.Day08.run("inputs/day08.txt")
  {"pbbkcsppkvwspbtv", "kpsctvwsckbtvwps"}
  """
  def run(file) do
    [seed, start, length] = Helpers.read_lines(file, :string)
    seed = binary_slice(seed, 6..(String.length(seed) - 1))
    start = String.to_integer(binary_slice(start, 16..(String.length(start) - 1)))
    length = String.to_integer(binary_slice(length, 17..(String.length(length) - 1)))

    p1 = solve(seed, start, length)
    p2 = solve(seed, start + 100_000_000_000_000, length)
    {p1, p2}
  end

  defp solve(seed, i, length) do
    seed_length = String.length(seed)
    Enum.map_join(i..(i + length - 1), fn index ->
      index = find_index(seed_length, index)
      String.at(seed, index - 1)
    end)
  end

  defp find_index(seed_length, index) do
    if index <= seed_length do
      index
    else
      cycle = ceil((:math.sqrt(8 * (index - seed_length) + 1) - 1) / 2)
      characters_appended = div(cycle * (cycle + 1), 2) 
      # Account for reversal for which character would've actually been appended
      new_index = cycle + seed_length + characters_appended - index
      find_index(seed_length, new_index)
    end
  end
end
