defmodule Aoc2026.Day09 do
  @doc """
  iex> Aoc2026.Day09.run("inputs/day09.txt")
  {7948364570, 0}
  """
  def run(file) do
    grid = Helpers.get_grid(file)
    max_x = Enum.max_by(Map.keys(grid), &Pair.first/1) |> Pair.first()
    max_y = Enum.max_by(Map.keys(grid), &Pair.second/1) |> Pair.second()
    grid = repair(grid, max_x, max_y)
    # draw(grid, max_x, max_y)
    p1 = get_time(grid)
    {p1, 0}
  end

  defp repair(grid, max_x, max_y) do
    new_grid =
      for x <- 0..max_x, y <- 0..max_y, into: Map.new() do
        c = Map.get(grid, {x, y})

        if c == ?. do
          up_c = Map.get(grid, {x, y - 1}, ?#)
          down_c = Map.get(grid, {x, y + 1}, ?#)
          left_c = Map.get(grid, {x - 1, y}, ?#)
          right_c = Map.get(grid, {x + 1, y}, ?#)

          up = up_c in [?|, ?7, ?F]
          down = down_c in [?|, ?L, ?J]
          left = left_c in [?-, ?F, ?L]
          right = right_c in [?-, ?7, ?J]

          new_c = new_trace(c, up, down, left, right)
          new_c = if new_c == c do
            up = up or up_c == ?.
            down = down or down_c == ?.
            left = left or left_c == ?.
            right= right or right_c == ?.
            new_trace(c, up, down, left, right)
          else
            new_c
          end

          {{x, y}, new_c}
        else
          {{x, y}, c}
        end
      end

    if grid != new_grid,
      do: repair(new_grid, max_x, max_y),
      else: new_grid
  end

  defp new_trace(c, up, down, left, right) do
    case {up, down, left, right} do
      {true, true, false, false} -> ?|
      {true, false, true, false} -> ?J
      {true, false, false, true} -> ?L
      {false, true, true, false} -> ?7
      {false, true, false, true} -> ?F
      {false, false, true, true} -> ?-
      _ -> c
    end
  end

  defp get_time(grid) do
    Enum.sum_by(grid, fn {{x, y}, c} ->
      factor = x * 1000 + y + 1
      case c do
        ?| -> 2 * factor
        ?- -> 3 * factor
        ?F -> 5 * factor
        ?7 -> 7 * factor
        ?L -> 11 * factor
        ?J -> 13 * factor
        _ -> 0
      end
    end)
  end

  defp draw(grid, max_x, max_y) do
    IO.inspect("")
    for y <- 0..max_y do
      IO.inspect(for x <- 0..max_x do
        Map.get(grid, {x, y})
      end)
    end
  end
end
