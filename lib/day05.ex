defmodule Aoc2026.Day05 do
  @doc """
  iex> Aoc2026.Day05.run("inputs/day05.txt")
  {24359, 37891524}
  """
  def run(file) do
    options = Helpers.read_lines(file, :string) |> Enum.at(0) |> String.split(" ")
    solutions_p1 = solve(options, 0, :sets.new(), 3)
    p1 = get_answer(solutions_p1)
    solutions_p2 = solve(options, 0, :sets.new(), -1)
    p2 = get_answer(solutions_p2)
    {p1, p2}
  end

  defp get_answer(solutions) do
    solutions
      |> :sets.to_list()
      |> Enum.map(&Pair.first/1)
      |> Enum.uniq()
      |> Enum.sum()
  end

  defp solve(_, _, seen, 0), do: seen

  defp solve(options, value, initial_seen, cycles_left) do
    Enum.reduce(options, initial_seen, fn option, seen ->
      new_value = press(option, value)

      if :sets.is_element({new_value, max(cycles_left, 0)}, seen) or div(new_value, 10000) > 0,
        do: seen,
        else:
          solve(
            options,
            new_value,
            :sets.add_element({new_value, max(cycles_left, 0)}, seen),
            cycles_left - 1
          )
    end)
  end

  defp press(button, value) do
    case button do
      <<"[*", a, "]">> ->
        value * (a - ?0)

      <<"[/", a, "]">> ->
        div(value, a - ?0)

      <<"[", a, "->", b, "]">> ->
        String.to_integer(String.replace(Integer.to_string(value), <<a>>, <<b>>))

      "[oct]" ->
        Integer.undigits(Integer.digits(value, 8), 10)

      "[bksp]" ->
        div(value, 10)

      <<"[", a, "]">> ->
        value * 10 + (a - ?0)
    end
  end
end
