Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2026Day03 do
  use AoC

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.with_index()
    |> Enum.reduce(%{}, fn {row, y}, map ->
      row
      |> String.codepoints()
      |> Enum.with_index()
      |> Enum.reduce(map, fn
        # Only "#" cells matter. Map: y => list of x
        {"#", x}, map -> Map.update(map, y, [x], fn xs -> [x | xs] end)
        _, map -> map
      end)
    end)
  end

  def part1(map) do
    map
    |> Map.keys()
    |> Enum.map(fn y -> squares(map, y, Map.get(map, y), []) end)
    |> List.flatten()
    |> length()
  end

  defp squares(_map, _y, [], found), do: found

  defp squares(map, y, [x | row], found) do
    new_squares = find_squares(map, {y, x}, row)

    squares(map, y, row, [new_squares | found])
  end

  defp find_squares(map, {y1, x1}, row) do
    Enum.reduce(row, [], fn x2, squares ->
      y2 = y1 + (x2 - x1)

      if point?(map, {y2, x1}) and point?(map, {y2, x2}) do
        [{{y1, x1}, {y2, x2}} | squares]
      else
        squares
      end
    end)
  end

  # Naive approach (all rows in sequence) takes ~31ms.
  # Rows are independent, so running them in parallel takes ~8ms on Apple M4.
  def part2(map) do
    map
    |> Map.keys()
    |> Task.async_stream(&count_row_squares(map, &1))
    |> Enum.reduce(0, fn {:ok, n}, acc -> acc + n end)
  end

  defp count_row_squares(map, y) do
    map
    |> Map.get(y)
    |> Enum.map(fn x -> count_squares(map, {y, x}) end)
    |> Enum.sum()
  end

  # 1. {y1, x1} is the start of an edge; we look for its other end {y2, x2}.
  # 2. {y2, x2} must be on the same row or above (y2 <= y1).
  # 3. {y2, x2} must be to the right (x2 > x1).
  #
  # Of the four edges of a square exactly one satisfies 2 and 3, so each
  # square is counted once, and the edge is never zero-length.
  defp count_squares(map, {y1, x1}) do
    for {y2, xs} <- map, y2 <= y1, x2 <- xs, x2 > x1, reduce: 0 do
      count ->
        dy = y2 - y1
        dx = x2 - x1

        # Rotate the edge by 90 degrees to get the other two corners
        p3 = {y2 + dx, x2 - dy}
        p4 = {y1 + dx, x1 - dy}

        if point?(map, p3) and point?(map, p4), do: count + 1, else: count
    end
  end

  defp point?(map, {y, x}), do: Enum.member?(Map.get(map, y, []), x)
end
