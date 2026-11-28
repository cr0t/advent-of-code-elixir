Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2020Day06 do
  use AoC

  def parse(input),
    do: String.split(input, "\n\n", trim: true)

  def part1(input),
    do: Enum.map(input, &seek_and_count_individuals/1) |> Enum.sum()

  defp seek_and_count_individuals(group) do
    group
    |> String.replace("\n", "")
    |> String.split("", trim: true)
    |> Enum.uniq()
    |> Enum.count()
  end

  def part2(input),
    do: Enum.map(input, &seek_and_count_common_answers/1) |> Enum.sum()

  defp seek_and_count_common_answers(group) do
    group
    |> String.split("\n", trim: true)
    |> Enum.map(&String.split(&1, "", trim: true))
    |> Enum.map(&MapSet.new/1)
    |> Enum.reduce(&MapSet.intersection/2)
    |> MapSet.to_list()
    |> Enum.uniq()
    |> Enum.count()
  end
end
