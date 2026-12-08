defmodule Aoc2026.Day07 do
  @doc """
  iex> Aoc2026.Day07.run("inputs/day07.txt")
  {{11342.0,15364.0}, 0}
  """
  def run(file) do
    instructions =
      file
      |> Helpers.read_lines(:string)
      |> Enum.map(fn line ->
        String.split(line, [" ", ",", "+", "is", "from", "and"], trim: true)
      end)
      |> Enum.flat_map(&expand_instructions/1)
      |> consolidate()

    known =
      instructions
      |> Enum.filter(fn v -> Enum.at(v, 1) == "at" end)
      |> Map.new(fn [key, _, x, y] -> {key, {String.to_integer(x), String.to_integer(y)}} end)

    unknown =
      instructions
      |> Enum.filter(fn v -> Enum.at(v, 1) != "at" end)
      |> Enum.map(fn [key | rest] -> {key, rest} end)

    known = solve(known, unknown)
    p1 = Map.get(known, "SHOVEL")
    # p2 = Map.get(known, "X")
    {p1, 0}
  end

  defp solve(known, unknown) when map_size(unknown) == 0, do: known

  defp solve(known, unknown) do
    new_solved =
      Enum.reduce(unknown, [], fn {key, instr}, new ->
        case instr do
          ["between", a, b] ->
            p_a = Map.get(known, a)
            p_b = Map.get(known, b)

            if p_a == nil or p_b == nil do
              new
            else
              x = (elem(p_a, 0) + elem(p_b, 0)) / 2
              y = (elem(p_a, 1) + elem(p_b, 1)) / 2
              [{key, {x, y}} | new]
            end
          ["2a-b", a, b] ->
            p_a = Map.get(known, a)
            p_b = Map.get(known, b)
            if p_a == nil or p_b == nil do
              new
            else
              x = elem(p_a, 0) * 2 - elem(p_b, 0)
              y = elem(p_a, 1) * 2 - elem(p_b, 1)
              [{key, {x, y}} | new]
            end
          [o_x, o_y, a] ->
            p_a = Map.get(known, a)

            if p_a == nil do
              new
            else
              x = elem(p_a, 0) + String.to_integer(o_x)
              y = elem(p_a, 1) + String.to_integer(o_y)
              [{key, {x, y}} | new]
            end
        end
      end)

    if new_solved == [] do
      # IO.inspect({"Solved amount: ", map_size(known)})
      # IO.inspect({"Unsolved amount: ", Enum.map(unknown, fn {key, _} -> key end) |> Enum.uniq() |> length() })
      known
    else
      known = Map.merge(known, Map.new(new_solved))
      unknown = Enum.filter(unknown, fn {key, _} -> Enum.all?(new_solved, &(key != elem(&1, 0))) end)
      solve(known, unknown)
    end
  end

  defp expand_instructions(instr) do
    case instr do
      [_, "at", _, _] -> [instr]
      [a, "between", b, c] ->
        o1 = [b, "2a-b", a, c]
        o2 = [c, "2a-b", a, b]
        [instr, o1, o2]
      [a, o_x, o_y, b] ->
        x = Integer.to_string(String.to_integer(o_x) * -1)
        y = Integer.to_string(String.to_integer(o_y) * -1)
        [instr, [b, x, y, a]]
    end
  end

  defp consolidate(instructions) do
    multiples =
      instructions
      |> Enum.group_by(fn [_ | t] ->
        case t do
          ["between", a, b] when a > b -> ["between", b, a]
          _ -> t
        end
        t end)
      |> Map.values()
      |> Enum.filter(fn instrs -> length(instrs) > 1 end)
      |> Enum.map(fn instrs -> Enum.map(instrs, &(Enum.at(&1, 0))) end)

    if multiples != [] do
      instructions = Enum.reduce(multiples, instructions, fn [h | t], instructions ->
        Enum.map(instructions, fn instr ->
          Enum.map(instr, fn section ->
            if Enum.any?(t, fn v -> v == section end), do: h, else: section
          end)
        end)
      end)
      consolidate(Enum.uniq(instructions))
    else
      instructions
    end
  end
end
