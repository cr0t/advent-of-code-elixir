Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2020Day05 do
  use AoC

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn code ->
      [[_, row, col]] = Regex.scan(~r/^([FB]{7})([LR]{3})$/, code)
      [row: row, col: col]
    end)
  end

  defp preprocess(input) do
    Enum.map(input, fn boarding_pass ->
      find_row(boarding_pass) * 8 + find_col(boarding_pass)
    end)
  end

  def part1(input) do
    input
    |> preprocess()
    |> Enum.max()
  end

  def part2(input) do
    input
    |> preprocess()
    |> Enum.sort()
    |> Enum.reduce(fn
      x, acc when x - acc == 1 -> x
      _x, acc -> acc
    end)
    |> Kernel.+(1)
  end

  defp find_row(row: row, col: _) do
    row
    |> String.split("", trim: true)
    |> find_row(0, 127)
  end

  defp find_row([], low, high), do: div(low + high, 2)
  defp find_row(["F" | tail], low, high), do: find_row(tail, low, div(low + high, 2))
  defp find_row(["B" | tail], low, high), do: find_row(tail, div(low + high, 2) + 1, high)

  defp find_col(row: _, col: col) do
    col
    |> String.split("", trim: true)
    |> find_col(0, 7)
  end

  defp find_col([], low, high), do: div(low + high, 2)
  defp find_col(["L" | tail], low, high), do: find_col(tail, low, div(low + high, 2))
  defp find_col(["R" | tail], low, high), do: find_col(tail, div(low + high, 2) + 1, high)
end
