defmodule Aoc2026.Day09 do
  @doc """
  iex> Aoc2026.Day09.run("inputs/day09.txt")
  {7948364570, 8651487363}
  """
  def run(file) do
    grid = Helpers.get_grid(file)

    grid = repair(grid)
    p1 = get_time(grid)

    unknown_count =
      for {_, ?.} <- grid, reduce: 0 do
        acc -> acc + 1
      end

    grid = finish(grid, 0, unknown_count)
    p2 = get_time(grid)
    # draw(grid)

    {p1, p2}
  end

  defp finish(grid, depth, unknown_count, next \\ nil) do
    next =
      if next == nil do
        # Resolve from top left
        option =
          Enum.find(Enum.sort_by(grid, fn {{x, y}, _} -> x + y end), fn {{x, y}, c} ->
            if c != ?. do
              nil
            else
              up_c = Map.get(grid, {x, y - 1}, ?#)
              down_c = Map.get(grid, {x, y + 1}, ?#)
              left_c = Map.get(grid, {x - 1, y}, ?#)
              right_c = Map.get(grid, {x + 1, y}, ?#)

              up_req = up_c in [?|, ?7, ?F]
              down_req = down_c in [?|, ?L, ?J]
              left_req = left_c in [?-, ?F, ?L]
              right_req = right_c in [?-, ?7, ?J]

              up_req or down_req or left_req or right_req
            end
          end)

        if option != nil,
          do: Pair.first(option),
          else: nil
      else
        next
      end

    if next == nil do
      grid
    else
      {x, y} = next
      # if rem(depth, 63) == 0, do: IO.inspect(depth)

      Enum.find_value([?|, ?-, ?F, ?7, ?L, ?J], fn trace ->
        if valid?(trace, grid, next) do
          candidate = Map.put(grid, {x, y}, trace)

          open_neighbors = open_neighbors(candidate, {x, y})
          # Verify we're not closing off an area without enough connections 
          if Enum.all?(open_neighbors, fn p -> is_resolvable?(candidate, p) end) do
            neighbors = connected_neighbors(candidate, {x, y}, true, true)

            # IO.inspect({neighbors, [trace], Enum.map(neighbors, fn p -> Map.get(candidate, p) end), {[up_c], [down_c], [left_c], [right_c]}})

            case neighbors do
              [] ->
                continue = unknown_count != depth + 1

                if continue do
                  next = follow(candidate, {x, y}, nil, {x, y}, true)

                  # Loop detection
                  if next == {x, y},
                    do: nil,
                    else: finish(candidate, depth + 1, unknown_count, nil)
                else
                  candidate
                end

              [option] ->
                finish(candidate, depth + 1, unknown_count, option)

              _ ->
                raise "shit"
            end
          else
            nil
          end
        else
          nil
        end
      end)
    end
  end

  defp valid?(c, grid, {x, y}) do
    up_c = Map.get(grid, {x, y - 1}, ?#)
    down_c = Map.get(grid, {x, y + 1}, ?#)
    left_c = Map.get(grid, {x - 1, y}, ?#)
    right_c = Map.get(grid, {x + 1, y}, ?#)

    up_req = up_c in [?|, ?7, ?F]
    down_req = down_c in [?|, ?L, ?J]
    left_req = left_c in [?-, ?F, ?L]
    right_req = right_c in [?-, ?7, ?J]

    up = up_req or up_c == ?.
    down = down_req or down_c == ?.
    left = left_req or left_c == ?.
    right = right_req or right_c == ?.

    case c do
      ?| -> up and down and not left_req and not right_req
      ?J -> left and up and not right_req and not down_req
      ?L -> right and up and not left_req and not down_req
      ?7 -> left and down and not right_req and not up_req
      ?F -> right and down and not left_req and not up_req
      ?- -> left and right and not up_req and not down_req
    end
  end

  def is_resolvable?(grid, start) do
    connection_count = flood_fill(grid, [start], MapSet.new(), 0)
    connection_count >= 2 and rem(connection_count, 2) == 0
  end

  defp flood_fill(_grid, [], _visited, count), do: count

  defp flood_fill(grid, [point | rest], visited, count) do
    if MapSet.member?(visited, point) do
      flood_fill(grid, rest, visited, count)
    else
      visited = MapSet.put(visited, point)

      {x, y} = point

      neighbors = [
        {x + 1, y},
        {x - 1, y},
        {x, y + 1},
        {x, y - 1}
      ]

      open_neighbors =
        Enum.filter(neighbors, fn neighbor ->
          Map.get(grid, neighbor) == ?.
        end)

      filled_neighbors =
        Enum.filter(neighbors, fn neighbor ->
          Map.get(grid, neighbor) not in [?., ?#]
        end)

      count =
        count +
          Enum.count(filled_neighbors, fn n ->
            point in connected_neighbors(grid, n, true, true)
          end)

      flood_fill(grid, open_neighbors ++ rest, visited, count)
    end
  end

  defp open_neighbors(grid, {x, y}) do
    neighbors = [
      {x + 1, y},
      {x - 1, y},
      {x, y + 1},
      {x, y - 1}
    ]

    Enum.filter(neighbors, fn neighbor ->
      Map.get(grid, neighbor) == ?.
    end)
  end

  defp follow(grid, start, previous, current, just_started) do
    if not just_started and current == start do
      current
    else
      next =
        connected_neighbors(grid, current, true)
        |> Enum.reject(&(&1 == previous))
        |> Enum.sort()

      case next do
        [] ->
          raise "followed too close to the sun"

        next ->
          pos = Enum.find(next, fn pos -> Map.get(grid, pos) == ?. end)
          pos = if pos == nil, do: hd(next), else: pos

          if Map.get(grid, pos) == ?.,
            do: pos,
            else: follow(grid, start, current, pos, false)
      end
    end
  end

  defp connected_neighbors(
         grid,
         {x, y},
         find_unknown,
         only_unknown \\ false,
         override_value \\ nil
       ) do
    c = if override_value != nil, do: override_value, else: Map.get(grid, {x, y})

    connections =
      case c do
        ?| -> [{x, y - 1}, {x, y + 1}]
        ?- -> [{x - 1, y}, {x + 1, y}]
        ?L -> [{x, y - 1}, {x + 1, y}]
        ?J -> [{x, y - 1}, {x - 1, y}]
        ?7 -> [{x, y + 1}, {x - 1, y}]
        ?F -> [{x, y + 1}, {x + 1, y}]
        _ -> []
      end

    Enum.filter(connections, fn pos ->
      if find_unknown do
        if only_unknown,
          do: Map.get(grid, pos) == ?.,
          else: Map.get(grid, pos) in [?|, ?-, ?F, ?7, ?L, ?J, ?.]
      else
        Map.get(grid, pos) in [?|, ?-, ?F, ?7, ?L, ?J]
      end
    end)
  end

  defp repair(grid, unknowns \\ nil) do
    unknowns =
      if unknowns == nil do
        for {pos, ?.} <- grid, do: pos
      else
        unknowns
      end

    {grid, changed, impossible} =
      Enum.reduce_while(unknowns, {grid, false, false}, fn {x, y} = pos, {grid, changed, _} ->
        up_c = Map.get(grid, {x, y - 1}, ?#)
        down_c = Map.get(grid, {x, y + 1}, ?#)
        left_c = Map.get(grid, {x - 1, y}, ?#)
        right_c = Map.get(grid, {x + 1, y}, ?#)

        up = up_c in [?|, ?7, ?F]
        down = down_c in [?|, ?L, ?J]
        left = left_c in [?-, ?F, ?L]
        right = right_c in [?-, ?7, ?J]

        c = ?.
        new_c = new_trace(c, up, down, left, right)

        new_c =
          if new_c == c do
            up = up or up_c == ?.
            down = down or down_c == ?.
            left = left or left_c == ?.
            right = right or right_c == ?.

            n = 0
            n = if up, do: n + 1, else: n
            n = if down, do: n + 1, else: n
            n = if left, do: n + 1, else: n
            n = if right, do: n + 1, else: n

            if n <= 1,
              do: nil,
              else: new_trace(c, up, down, left, right)
          else
            new_c
          end

        cond do
          new_c == nil ->
            IO.inspect("halting")
            {:halt, {grid, changed, true}}

          new_c == c ->
            {:cont, {grid, changed, false}}

          true ->
            {:cont, {Map.put(grid, pos, new_c), true, false}}
        end
      end)

    cond do
      impossible -> nil
      changed -> repair(grid)
      true -> grid
    end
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

  # defp draw(grid) do
  #   max_x = Enum.max_by(Map.keys(grid), &Pair.first/1) |> Pair.first()
  #   max_y = Enum.max_by(Map.keys(grid), &Pair.second/1) |> Pair.second()
  #   IO.inspect("")

  #   for y <- 0..max_y do
  #     IO.inspect(
  #       for x <- 0..max_x do
  #         Map.get(grid, {x, y})
  #       end
  #     )
  #   end
  # end
end
