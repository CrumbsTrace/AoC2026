defmodule Aoc2026.Day06 do
  @doc """
  iex> Aoc2026.Day06.run("inputs/day06.txt")
  {943, "43,58"}
  """
  def run(file) do
    graph = read_graph(file)

    {id, edges} =
      graph
      |> Enum.filter(fn {_, c} -> MapSet.size(c) == 2 end)
      |> Enum.at(0)

    first_row = get_first_grid_row(graph, [Enum.at(edges, 0), id])
    seen = :sets.from_list(first_row)
    grid = construct_grid(graph, [first_row], seen)

    size = length(grid)
    middle = div(size, 2)
    p1 = Enum.at(Enum.at(grid, middle), middle)

    {p2_x, p2_y} = p2_solve(grid)
    p2 = Integer.to_string(p2_x) <> "," <> Integer.to_string(p2_y)
    {p1, p2}
  end

  defp p2_solve(grid) do
    lookup = Helpers.get_coord_lookup(grid)

    # Expected positions
    {e_x1, e_y1} = {47, 30}
    {e_x2, e_y2} = {29, 59}
    {e_x3, e_y3} = {56, 35}

    # Our positions
    {x1, y1} = Map.get(lookup, 1)
    {x2, y2} = Map.get(lookup, 2)
    {x3, y3} = Map.get(lookup, 3)
    {x2026, y2026} = Map.get(lookup, 2026)

    expected = [
      {e_x2 - e_x1, e_y2 - e_y1},
      {e_x3 - e_x1, e_y3 - e_y1}
    ]

    actual = [
      {x2 - x1, y2 - y1},
      {x3 - x1, y3 - y1}
    ]

    transform =
      Enum.find(transforms_2d(), fn f ->
        Enum.map(actual, f) == expected
      end)

    {tx, ty} = transform.({x2026 - x1, y2026 - y1})

    {tx + e_x1, ty + e_y1}
  end

  defp transforms_2d do
    [
      fn {x, y} -> {x, y} end,
      fn {x, y} -> {-y, x} end,
      fn {x, y} -> {-x, -y} end,
      fn {x, y} -> {y, -x} end,
      fn {x, y} -> {-x, y} end,
      fn {x, y} -> {x, -y} end,
      fn {x, y} -> {y, x} end,
      fn {x, y} -> {-y, -x} end
    ]
  end

  defp construct_grid(graph, rows, seen) do
    new_row =
      rows
      |> Enum.at(0)
      |> Enum.flat_map(fn id -> Map.get(graph, id) end)
      |> Enum.filter(fn id -> not :sets.is_element(id, seen) end)

    if Enum.at(new_row, 0) == nil do
      rows
    else
      new_seen = Enum.reduce(new_row, seen, fn id, seen -> :sets.add_element(id, seen) end)
      construct_grid(graph, [new_row | rows], new_seen)
    end
  end

  defp get_first_grid_row(graph, row) do
    head = Enum.at(row, 0)

    next =
      graph
      |> Map.get(head)
      |> Enum.filter(fn id ->
        MapSet.size(Map.get(graph, id)) <= 3 and not Enum.member?(row, id)
      end)
      |> Enum.at(0)

    if MapSet.size(Map.get(graph, next)) == 2,
      do: [next | row],
      else: get_first_grid_row(graph, [next | row])
  end

  defp read_graph(file) do
    file
    |> Helpers.read_lines(:string)
    |> Enum.reduce(Map.new(), fn line, map ->
      [id1 | connections] = String.split(line, [",", "-"]) |> Enum.map(&String.to_integer/1)

      Enum.reduce(connections, map, fn id2, map ->
        map
        |> Map.update(id1, MapSet.new([id2]), &MapSet.put(&1, id2))
        |> Map.update(id2, MapSet.new([id1]), &MapSet.put(&1, id1))
      end)
    end)
  end
end
