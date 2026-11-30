Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2021Day02 do
  use AoC

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      [command, value] = String.split(line)
      {command, String.to_integer(value)}
    end)
  end

  def part1(input) do
    {depth, horizontal} =
      Enum.reduce(input, {0, 0}, fn
        {"forward", v}, {depth, horizontal} -> {depth, horizontal + v}
        {"down", v}, {depth, horizontal} -> {depth + v, horizontal}
        {"up", v}, {depth, horizontal} -> {depth - v, horizontal}
      end)

    depth * horizontal
  end

  def part2(input) do
    {depth, horizontal, _aim} =
      Enum.reduce(input, {0, 0, 0}, fn
        {"down", v}, {d, h, a} -> {d, h, a + v}
        {"up", v}, {d, h, a} -> {d, h, a - v}
        {"forward", v}, {d, h, a} -> {d + v * a, h + v, a}
      end)

    depth * horizontal
  end
end
