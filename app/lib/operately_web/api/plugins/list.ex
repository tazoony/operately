defmodule OperatelyWeb.Api.Plugins.List do
  use TurboConnect.Query
  use OperatelyWeb.Api.Helpers

  alias Operately.Plugins
  alias Operately.Companies.Permissions

  inputs do
  end

  outputs do
    field :plugins, list_of(:plugin_info), null: false
  end

  def call(conn, _inputs) do
    person = me(conn)
    company = company(conn)

    with {:ok, access_level} <- company_access_level(person, company),
         {:ok, :allowed} <- Permissions.check(access_level, :is_admin, company_read_only: company_read_only(conn)) do
      plugins =
        company.id
        |> Plugins.list_for_company()
        |> Enum.map(fn plugin ->
          %{
            id: plugin.id,
            name: plugin.name,
            enabled: plugin.enabled
          }
        end)

      {:ok, %{plugins: plugins}}
    else
      {:error, :forbidden} -> {:error, :forbidden}
      {:error, _} -> {:error, :forbidden}
    end
  end

  defp company_access_level(person, company) do
    case Operately.Companies.Company.get(person, id: company.id) do
      {:ok, loaded} -> {:ok, loaded.request_info.access_level}
      {:error, _} -> {:error, :forbidden}
    end
  end
end
