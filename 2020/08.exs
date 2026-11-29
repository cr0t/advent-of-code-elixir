Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2020Day08 do
  use AoC

  # acc +8
  # acc -37
  # jmp +328
  # =>
  # [{"acc", 8}, {"acc", -37}, {"jmp", 328}]
  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn instruction_line ->
      [operation, argument] = String.split(instruction_line)
      {argument, ""} = Integer.parse(argument)

      {operation, argument}
    end)
  end

  def part1(input) do
    input
    |> run()
    |> elem(1)
  end

  def part2(input) do
    input
    |> generate_program_variants()
    |> Enum.find(fn program ->
      # run each variant of the program until we find the one that passes
      {result, _acc} = run(program)
      result == :passed
    end)
    |> run()
    |> elem(1)
  end

  defp run(program, accumulator \\ 0, op_idx \\ 0, stacktrace \\ []) do
    cond do
      op_idx == length(program) ->
        # everything is fine - last instruction got executed!
        {:passed, accumulator}

      Enum.member?(stacktrace, op_idx) ->
        # loop detected if any previous executed instruction is in stack
        {:looped, accumulator}

      true ->
        case Enum.at(program, op_idx) do
          {"nop", _} ->
            run(program, accumulator, op_idx + 1, [op_idx | stacktrace])

          {"acc", arg} ->
            run(program, accumulator + arg, op_idx + 1, [op_idx | stacktrace])

          {"jmp", arg} ->
            run(program, accumulator, op_idx + arg, [op_idx | stacktrace])
        end
    end
  end

  defp generate_program_variants(program) do
    variants =
      program
      |> Enum.with_index()
      |> Enum.reduce([], fn
        {{"nop", n}, op_idx}, acc ->
          new_variant = List.replace_at(program, op_idx, {"jmp", n})
          [new_variant | acc]

        {{"jmp", n}, op_idx}, acc ->
          new_variant = List.replace_at(program, op_idx, {"nop", n})
          [new_variant | acc]

        _, acc ->
          acc
      end)

    [program | variants]
  end
end
