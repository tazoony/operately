defmodule Operately.Plugins.Record do
  use Operately.Schema

  alias Operately.Companies.Company

  schema "plugin_records" do
    belongs_to :company, Company

    field :plugin_id, :string
    field :resource_type, :string
    field :resource_id, :binary_id
    field :key, :string
    field :data, :map, default: %{}

    timestamps()
  end

  def changeset(record, attrs) do
    record
    |> cast(attrs, [:company_id, :plugin_id, :resource_type, :resource_id, :key, :data])
    |> validate_required([:company_id, :plugin_id, :resource_type, :resource_id, :key])
    |> unique_constraint([:company_id, :plugin_id, :resource_type, :resource_id, :key])
  end
end
