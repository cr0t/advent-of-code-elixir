Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2020Day07 do
  use AoC

  # striped beige bags contain 5 dull beige bags.
  # =>
  # ["striped beige bags contain 5 dull beige bags"]
  def parse(input) do
    input
    |> String.replace(".", "")
    |> String.split("\n", trim: true)
    |> understand_rules()
  end

  def part1(input) do
    input
    |> what_applies_for?("shiny gold")
    |> Enum.map(fn {bag_type, _} -> bag_type end)
    |> Enum.uniq()
    |> Enum.count()
  end

  def part2(input) do
    input
    |> what_fits_in?("shiny gold")
    |> List.flatten()
    |> Enum.count()
    # Don't forget to -1 as we do not count the main bag
    |> Kernel.-(1)
  end

  # ["striped beige bags contain 5 dull beige bags"]
  # =>
  # {"striped beige", [{5, "dull beige"}]}
  defp understand_rules(input) do
    Enum.map(input, fn rule ->
      [bag, contents] = String.split(rule, " bags contain ", trim: true)
      must_contain = convert_contents(contents)

      {bag, must_contain}
    end)
  end

  # "4 dark bronze bags, 3 posh tan bags"
  # =>
  # [{4, "dark bronze"}, {3, "posh tan"}]
  defp convert_contents(contents) do
    contents
    |> String.split(", ", trim: true)
    |> Enum.map(&String.replace(&1, ~r/ bags?/, ""))
    |> Enum.map(fn row ->
      case Regex.scan(~r/(\d+) ([\w\s]+)$/, row) do
        [[_, n, bag_type]] -> {String.to_integer(n), bag_type}
        [] -> nil
      end
    end)
    |> Enum.reject(&is_nil/1)
  end

  defp what_applies_for?([], _bag_type), do: []

  defp what_applies_for?(rules, bag_type) do
    to_check = Enum.filter(rules, &container_fits?(&1, bag_type))

    containers =
      Enum.map(to_check, fn {bag_to_check, _} ->
        what_applies_for?(rules, bag_to_check)
      end)

    List.flatten([containers | to_check])
  end

  defp container_fits?({_container, []}, _bag_type), do: false

  defp container_fits?({_container, rules}, bag_type) do
    Enum.any?(rules, fn
      {_n, ^bag_type} -> true
      _ -> false
    end)
  end

  defp what_fits_in?(rules, bag_type) do
    Enum.reduce(rules, [], fn
      {^bag_type, contents}, _acc ->
        must_contain =
          contents
          |> Enum.map(fn
            {n, bag} ->
              List.duplicate(what_fits_in?(rules, bag), n)

            _ ->
              []
          end)

        [bag_type | must_contain]

      _, acc ->
        acc
    end)
  end
end
