defmodule Helpers do
  def read_lines(file, :integer) do
    file
    |> read_lines(:string)
    |> Enum.map(&String.to_integer/1)
  end

  def read_lines(file, :string) do
    file
    |> File.read!()
    |> String.split("\n", trim: true)
  end

  def sign(c1, c1), do: 0
  def sign(c1, c2), do: if(c2 > c1, do: 1, else: -1)
end

defmodule Pair do
  def first({fst, _}), do: fst
  def second({_, snd}), do: snd
end
