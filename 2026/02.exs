Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2026Day02 do
  use AoC

  @indices %{"o" => 1, "y" => 2, "g" => 3, "b" => 4, "v" => 5, "r" => 6}

  def parse(input), do: String.codepoints(input)

  def part1(waypoints) do
    ["r" | waypoints]
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.sum_by(fn [a, b] -> distance(a, b) end)
  end

  def part2(waypoints) do
    waypoints
    |> Enum.sort_by(&indx/1, :desc)
    |> part1()
  end

  defp indx(color), do: @indices[color]

  defp distance(p, p), do: 6
  defp distance(a, b), do: Integer.mod(indx(b) - indx(a), 6)
end
