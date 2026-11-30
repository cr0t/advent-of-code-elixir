Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2021Day03 do
  use AoC

  def parse(input) do
    input
    |> String.splitter("\n", trim: true)
    |> Enum.map(&String.split(&1, "", trim: true))
  end

  def part1(matrix) do
    gamma_l =
      matrix
      |> Enum.zip_with(& &1)
      |> Enum.map(&Enum.frequencies/1)
      |> Enum.reduce([], fn
        %{"0" => zero, "1" => one}, acc when zero > one -> ["0" | acc]
        _, acc -> ["1" | acc]
      end)
      |> Enum.reverse()

    epsilon_l =
      gamma_l
      |> Enum.map(fn
        "0" -> "1"
        "1" -> "0"
      end)

    gamma = Enum.join(gamma_l) |> String.to_integer(2)
    epsilon = Enum.join(epsilon_l) |> String.to_integer(2)

    gamma * epsilon
  end

  def parse2(input) do
    input
    |> String.splitter("\n", trim: true)
    |> Enum.map(&(String.split(&1, "", trim: true) |> List.to_tuple()))
  end

  def part2(numbers) do
    oxy_rating(numbers) * co2_rating(numbers)
  end

  defp oxy_rating(numbers) do
    reduce_numbers(numbers, 0, fn zeros, ones ->
      if ones >= zeros, do: "1", else: "0"
    end)
  end

  defp co2_rating(numbers) do
    reduce_numbers(numbers, 0, fn zeros, ones ->
      if zeros <= ones, do: "0", else: "1"
    end)
  end

  defp reduce_numbers([number], _, _) do
    number
    |> Tuple.to_list()
    |> Enum.join()
    |> String.to_integer(2)
  end

  defp reduce_numbers(numbers, index, operation_fun) do
    zeros_count = Enum.count(numbers, &(elem(&1, index) == "0"))
    ones_count = length(numbers) - zeros_count

    keep_el = operation_fun.(zeros_count, ones_count)

    numbers = Enum.filter(numbers, &(elem(&1, index) == keep_el))

    reduce_numbers(numbers, index + 1, operation_fun)
  end
end
