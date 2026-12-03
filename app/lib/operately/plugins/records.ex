defmodule Operately.Plugins.Records do
  import Ecto.Query, warn: false

  alias Operately.Repo
  alias Operately.Plugins.Record

  def get(company_id, plugin_id, resource_type, resource_id, key) do
    Repo.get_by(Record,
      company_id: company_id,
      plugin_id: plugin_id,
      resource_type: to_string(resource_type),
      resource_id: resource_id,
      key: key
    )
  end

  def list(company_id, plugin_id, resource_type, resource_id) do
    from(r in Record,
      where:
        r.company_id == ^company_id and
          r.plugin_id == ^plugin_id and
          r.resource_type == ^to_string(resource_type) and
          r.resource_id == ^resource_id,
      order_by: [asc: r.inserted_at]
    )
    |> Repo.all()
  end

  def put(company_id, plugin_id, resource_type, resource_id, key, data) when is_map(data) do
    attrs = %{
      company_id: company_id,
      plugin_id: plugin_id,
      resource_type: to_string(resource_type),
      resource_id: resource_id,
      key: key,
      data: data
    }

    case get(company_id, plugin_id, resource_type, resource_id, key) do
      nil ->
        %Record{}
        |> Record.changeset(attrs)
        |> Repo.insert()

      record ->
        record
        |> Record.changeset(%{data: data})
        |> Repo.update()
    end
  end

  def append_list_item(company_id, plugin_id, resource_type, resource_id, key, item) when is_map(item) do
    case get(company_id, plugin_id, resource_type, resource_id, key) do
      nil ->
        put(company_id, plugin_id, resource_type, resource_id, key, %{"items" => [item]})

      %Record{data: data} = record ->
        items = Map.get(data || %{}, "items", [])
        new_data = Map.put(data || %{}, "items", items ++ [item])

        record
        |> Record.changeset(%{data: new_data})
        |> Repo.update()
    end
  end

  def list_items(company_id, plugin_id, resource_type, resource_id, key) do
    case get(company_id, plugin_id, resource_type, resource_id, key) do
      %Record{data: %{"items" => items}} when is_list(items) -> items
      _ -> []
    end
  end
end
