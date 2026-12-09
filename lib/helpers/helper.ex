defmodule Helpers do
  def read_lines(file, :string) do
    file
    |> File.read!()
    |> String.split("\n", trim: true)
  end

  def read_lines(file, :integer) do
    file
    |> read_lines(:string)
    |> Enum.map(&String.to_integer/1)
  end

  def read_lines(file, :charlists) do
    file
    |> read_lines(:string)
    |> Enum.map(&to_charlist/1)
  end

  def read_chars(file) do
    file
    |> File.read!()
    |> String.trim()
    |> to_charlist()
  end

  def sign(c1, c1), do: 0
  def sign(c1, c2), do: if(c2 > c1, do: 1, else: -1)

  def get_coords(file, clause) do
    file
    |> read_lines(:charlists)
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} ->
      line
      |> Enum.with_index()
      |> Enum.filter(fn {c, _} -> clause.(c) end)
      |> Enum.map(fn {_, x} -> {x, y} end)
    end)
  end

  def get_coord_lookup(lines) do
    lines
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} ->
      line
      |> Enum.with_index()
      |> Enum.map(fn {v, x} -> {v, {x, y}} end)
    end)
    |> Map.new()
  end

  @spec get_grid(binary()) :: %{{integer(), integer()} => binary()}
  def get_grid(file) do
    file
    |> read_lines(:charlists)
    |> Enum.with_index()
    |> Enum.flat_map(fn {line, y} ->
      line
      |> Enum.with_index()
      |> Enum.map(fn {c, x} -> {{x, y}, c} end)
    end)
    |> Map.new()
  end
end

defmodule Pair do
  def first({fst, _}), do: fst
  def second({_, snd}), do: snd
end
