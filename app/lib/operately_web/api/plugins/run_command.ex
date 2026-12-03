defmodule OperatelyWeb.Api.Plugins.RunCommand do
  use TurboConnect.Mutation
  use OperatelyWeb.Api.Helpers

  alias Operately.Plugins
  alias OperatelyWeb.Api.Plugins.Context

  inputs do
    field :plugin_id, :string, null: false
    field :command_id, :string, null: false
    field :resource_type, :string, null: false
    field :resource_id, :id, null: false
    field? :params, :json, null: true
  end

  outputs do
    field? :contributions, :json, null: true
  end

  def call(conn, inputs) do
    person = me(conn)
    company = company(conn)
    params = inputs[:params] || %{}

    with :ok <- require_enabled(company.id, inputs.plugin_id),
         {:ok, command} <- fetch_command(inputs.plugin_id, inputs.command_id),
         {:ok, ctx} <- Context.load_resource(person, company, inputs.resource_type, inputs.resource_id, company_read_only(conn)),
         :ok <- authorize_command(command, ctx) do
      case command.fun.(params, ctx) do
        {:ok, %{contributions: contributions}} ->
          {:ok, %{contributions: contributions}}

        {:ok, _} ->
          {:ok, %{contributions: []}}

        {:error, :forbidden} ->
          {:error, :forbidden}

        {:error, :invalid_params} ->
          {:error, :bad_request}

        {:error, _} ->
          {:error, :bad_request}
      end
    else
      {:error, :forbidden} -> {:error, :forbidden}
      {:error, :not_found} -> {:error, :not_found}
      {:error, :bad_request} -> {:error, :bad_request}
    end
  end

  defp require_enabled(company_id, plugin_id) do
    if Plugins.enabled?(company_id, plugin_id), do: :ok, else: {:error, :not_found}
  end

  defp fetch_command(plugin_id, command_id) do
    case Plugins.get_command(plugin_id, command_id) do
      nil -> {:error, :not_found}
      command -> {:ok, command}
    end
  end

  defp authorize_command(%{requires: :can_edit}, %{can_edit: true}), do: :ok
  defp authorize_command(%{requires: :can_edit}, _), do: {:error, :forbidden}
  defp authorize_command(%{requires: nil}, _), do: :ok
  defp authorize_command(_, _), do: :ok
end
