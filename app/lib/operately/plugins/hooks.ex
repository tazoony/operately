defmodule Operately.Plugins.Hooks do
  @moduledoc """
  Runs filter and action hooks for plugins enabled on a company.
  """

  require Logger

  alias Operately.Plugins.{Blocks, CompanyPlugins, Registry}

  @default_timeout_ms 2_000

  def apply_filters(hook_name, initial, ctx, opts \\ []) do
    timeout = Keyword.get(opts, :timeout_ms, @default_timeout_ms)
    validate = Keyword.get(opts, :validate, :none)
    company_id = company_id(ctx)

    Registry.filters_for(hook_name)
    |> Enum.filter(&enabled?(company_id, &1.plugin_id))
    |> Enum.reduce(initial, fn entry, acc ->
      run_filter(entry, acc, ctx, timeout, validate)
    end)
  end

  def do_action(hook_name, ctx, opts \\ []) when is_atom(hook_name) do
    timeout = Keyword.get(opts, :timeout_ms, @default_timeout_ms)
    company_id = company_id(ctx)

    Registry.actions_for(hook_name)
    |> Enum.filter(&enabled?(company_id, &1.plugin_id))
    |> Enum.each(fn entry ->
      run_action(entry, ctx, timeout)
    end)

    :ok
  end

  defp run_filter(entry, acc, ctx, timeout, validate) do
    task =
      Task.async(fn ->
        entry.fun.(acc, ctx)
      end)

    case Task.yield(task, timeout) || Task.shutdown(task, :brutal_kill) do
      {:ok, result} ->
        case maybe_validate(result, validate) do
          {:ok, valid} ->
            valid

          {:error, reason} ->
            Logger.warning("plugin #{entry.plugin_id} returned invalid blocks for filter: #{inspect(reason)}")
            acc
        end

      nil ->
        Logger.warning("plugin #{entry.plugin_id} filter timed out after #{timeout}ms")
        acc

      {:exit, reason} ->
        Logger.warning("plugin #{entry.plugin_id} filter crashed: #{inspect(reason)}")
        acc
    end
  rescue
    error ->
      Logger.warning("plugin #{entry.plugin_id} filter raised: #{Exception.message(error)}")
      acc
  end

  defp run_action(entry, ctx, timeout) do
    task =
      Task.async(fn ->
        entry.fun.(ctx)
      end)

    case Task.yield(task, timeout) || Task.shutdown(task, :brutal_kill) do
      {:ok, _} ->
        :ok

      nil ->
        Logger.warning("plugin #{entry.plugin_id} action timed out after #{timeout}ms")
        :ok

      {:exit, reason} ->
        Logger.warning("plugin #{entry.plugin_id} action crashed: #{inspect(reason)}")
        :ok
    end
  rescue
    error ->
      Logger.warning("plugin #{entry.plugin_id} action raised: #{Exception.message(error)}")
      :ok
  end

  defp maybe_validate(result, :contributions), do: Blocks.validate_contributions(result)
  defp maybe_validate(result, :none), do: {:ok, result}
  defp maybe_validate(result, fun) when is_function(fun, 1), do: fun.(result)

  defp enabled?(nil, _plugin_id), do: false
  defp enabled?(company_id, plugin_id), do: CompanyPlugins.enabled?(company_id, plugin_id)

  defp company_id(%{company: %{id: id}}), do: id
  defp company_id(%{company_id: id}) when not is_nil(id), do: id
  defp company_id(_), do: nil
end
