defmodule AoC do
  @moduledoc false

  defmacro __using__(_opts) do
    quote do
      # We can define such a module later and use in our solutions:
      # import AoC.Helpers
      @after_compile AoC
    end
  end

  # Runs the solution right after it compiles, but only when the file is the
  # script given to `elixir` because editors also compile solutions, but they
  # must not run them.
  def __after_compile__(env, _bytecode) do
    if main_script?(env.file), do: AoC.Runner.run(env.module, env.file)
  end

  # `elixir 2015/01.exs` -> plain arguments contain "2015/01.exs"
  defp main_script?(file) do
    :init.get_plain_arguments()
    |> Enum.map(&Path.expand(to_string(&1)))
    |> Enum.member?(Path.expand(file))
  end
end
