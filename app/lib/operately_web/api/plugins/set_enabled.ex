defmodule OperatelyWeb.Api.Plugins.SetEnabled do
  use TurboConnect.Mutation
  use OperatelyWeb.Api.Helpers

  alias Operately.Plugins
  alias Operately.Companies.Permissions

  inputs do
    field :plugin_id, :string, null: false
    field :enabled, :boolean, null: false
  end

  outputs do
    field :plugin, :plugin_info, null: false
  end

  def call(conn, inputs) do
    person = me(conn)
    company = company(conn)

    with {:ok, access_level} <- company_access_level(person, company),
         {:ok, :allowed} <- Permissions.check(access_level, :is_admin, company_read_only: company_read_only(conn)),
         {:ok, row} <- Plugins.set_enabled(company.id, inputs.plugin_id, inputs.enabled) do
      {:ok,
       %{
         plugin: %{
           id: row.plugin_id,
           name: Plugins.get_manifest(row.plugin_id).name,
           enabled: row.enabled
         }
       }}
    else
      {:error, :forbidden} -> {:error, :forbidden}
      {:error, :not_found} -> {:error, :not_found}
      {:error, _} -> {:error, :bad_request}
    end
  end

  defp company_access_level(person, company) do
    case Operately.Companies.Company.get(person, id: company.id) do
      {:ok, loaded} -> {:ok, loaded.request_info.access_level}
      {:error, _} -> {:error, :forbidden}
    end
  end
end
