Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2026Day01 do
  use AoC

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
  end

  def part1(ids), do: solve_for(ids, :desc)

  def part2(ids), do: solve_for(ids, :asc)

  defp solve_for(ids, sorting_dir) do
    ids
    |> Enum.frequencies()
    |> Enum.sort_by(&elem(&1, 1), sorting_dir)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.product()
  end
end
