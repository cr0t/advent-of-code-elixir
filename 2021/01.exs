Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2021Day01 do
  use AoC

  def parse(input) do
    input
    |> String.splitter("\n", trim: true)
    |> Stream.map(&String.to_integer/1)
  end

  def part1(input) do
    input
    |> Stream.chunk_every(2, 1, :discard)
    |> Enum.count(fn [left, right] -> right > left end)
  end

  def part2(input) do
    input
    |> Stream.chunk_every(3, 1, :discard)
    |> Stream.map(&Enum.sum/1)
    |> Stream.chunk_every(2, 1, :discard)
    |> Enum.count(fn [left, right] -> right > left end)
  end
end
