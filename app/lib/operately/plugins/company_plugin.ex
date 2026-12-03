defmodule Operately.Plugins.CompanyPlugin do
  use Operately.Schema

  alias Operately.Companies.Company

  schema "company_plugins" do
    belongs_to :company, Company

    field :plugin_id, :string
    field :enabled, :boolean, default: false
    field :settings, :map, default: %{}

    timestamps()
  end

  def changeset(company_plugin, attrs) do
    company_plugin
    |> cast(attrs, [:company_id, :plugin_id, :enabled, :settings])
    |> validate_required([:company_id, :plugin_id])
    |> unique_constraint([:company_id, :plugin_id])
  end
end
