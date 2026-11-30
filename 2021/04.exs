Code.require_file("../lib/load.exs", __DIR__)

defmodule AoC2021Day04 do
  use AoC

  def parse(input) do
    [raw_numbers | raw_boards] = String.split(input, "\n\n", trim: true)

    {
      parse_numbers(raw_numbers),
      parse_boards(raw_boards)
    }
  end

  defp parse_numbers(raw_numbers) do
    raw_numbers
    |> String.split(",")
    |> Enum.map(&String.to_integer/1)
  end

  defp parse_boards(raw_boards) do
    Enum.map(raw_boards, fn board ->
      board
      |> String.split("\n", trim: true)
      |> Enum.map(fn row ->
        row
        |> String.split(~r/\s+/, trim: true)
        |> Enum.map(fn n -> {String.to_integer(n), nil} end)
      end)
    end)
  end

  def part1({numbers, boards}) do
    {win_number, win_board} =
      numbers
      |> Enum.reduce_while(boards, fn number, boards ->
        boards = play_round(boards, number)
        winner_board = find_winner(boards)

        if winner_board do
          {:halt, {number, winner_board}}
        else
          {:cont, boards}
        end
      end)

    win_number * sum_unmarked(win_board)
  end

  def part2({numbers, boards}) do
    {rounds_results, _} =
      Enum.reduce(numbers, {[], boards}, &find_winners/2)

    # we have to find the first non-empty winners list and the winning number
    # in the list of results
    {last_win_number, last_win_board} =
      rounds_results
      |> Enum.reduce_while({}, fn
        {_, []}, _ -> {:cont, {nil, nil}}
        {num, [board]}, _ -> {:halt, {num, board}}
      end)

    last_win_number * sum_unmarked(last_win_board)
  end

  defp find_winner(boards) do
    Enum.find(boards, fn board ->
      any_row_complete?(board) or any_column_complete?(board)
    end)
  end

  defp find_winners(number, {winners, boards}) do
    boards = play_round(boards, number)
    # there might be a few winners in a round (especially in later rounds)
    winner_boards = find_all_winners(boards)

    if winner_boards do
      winners = [{number, winner_boards} | winners]

      boards =
        Enum.reject(boards, fn board ->
          Enum.any?(winner_boards, &(&1 == board))
        end)

      {winners, boards}
    else
      {winners, boards}
    end
  end

  defp find_all_winners(boards) do
    Enum.filter(boards, fn board ->
      any_row_complete?(board) or any_column_complete?(board)
    end)
  end

  defp any_row_complete?(board) do
    Enum.any?(board, fn rows ->
      Enum.all?(rows, fn
        {_, :marked} -> true
        _ -> false
      end)
    end)
  end

  # we can transpose board's matrix and re-use any_row_complete?() check
  defp any_column_complete?(board),
    do: Enum.zip_with(board, & &1) |> any_row_complete?()

  defp play_round(boards, number),
    do: Enum.map(boards, &mark_board(&1, number))

  defp mark_board(board, number),
    do: Enum.map(board, &mark_row(&1, number))

  defp mark_row(row, number) do
    Enum.map(row, fn
      {^number, _} -> {number, :marked}
      any -> any
    end)
  end

  def sum_unmarked(board) do
    board
    |> Enum.map(fn rows ->
      Enum.map(rows, fn
        {_, :marked} -> 0
        {n, nil} -> n
      end)
    end)
    |> List.flatten()
    |> Enum.sum()
  end
end
