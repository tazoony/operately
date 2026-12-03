defmodule Operately.Plugins.CompanyPlugins do
  import Ecto.Query, warn: false

  alias Operately.Repo
  alias Operately.Plugins.{CompanyPlugin, Registry}

  def list_for_company(company_id) do
    manifests = Registry.list_manifests()
    rows = Repo.all(from(cp in CompanyPlugin, where: cp.company_id == ^company_id))
    by_id = Map.new(rows, &{&1.plugin_id, &1})

    Enum.map(manifests, fn manifest ->
      row = Map.get(by_id, manifest.id)

      %{
        id: manifest.id,
        name: manifest.name,
        connection: manifest.connection,
        enabled: row && row.enabled || false,
        settings: (row && row.settings) || %{}
      }
    end)
  end

  def enabled?(company_id, plugin_id) when is_binary(company_id) and is_binary(plugin_id) do
    case Repo.get_by(CompanyPlugin, company_id: company_id, plugin_id: plugin_id) do
      %CompanyPlugin{enabled: true} -> true
      _ -> false
    end
  end

  def set_enabled(company_id, plugin_id, enabled) when is_boolean(enabled) do
    case Registry.get_manifest(plugin_id) do
      nil ->
        {:error, :not_found}

      _manifest ->
        upsert(company_id, plugin_id, enabled)
    end
  end

  defp upsert(company_id, plugin_id, enabled) do
    case Repo.get_by(CompanyPlugin, company_id: company_id, plugin_id: plugin_id) do
      nil ->
        %CompanyPlugin{}
        |> CompanyPlugin.changeset(%{company_id: company_id, plugin_id: plugin_id, enabled: enabled})
        |> Repo.insert()

      row ->
        row
        |> CompanyPlugin.changeset(%{enabled: enabled})
        |> Repo.update()
    end
  end
end
