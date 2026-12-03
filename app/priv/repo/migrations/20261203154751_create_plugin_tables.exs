defmodule Operately.Repo.Migrations.CreatePluginTables do
  use Ecto.Migration

  def change do
    create table(:company_plugins, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :company_id, references(:companies, type: :binary_id, on_delete: :delete_all), null: false
      add :plugin_id, :string, null: false
      add :enabled, :boolean, null: false, default: false
      add :settings, :map, null: false, default: %{}

      timestamps()
    end

    create unique_index(:company_plugins, [:company_id, :plugin_id])
    create index(:company_plugins, [:company_id])

    create table(:plugin_records, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :company_id, references(:companies, type: :binary_id, on_delete: :delete_all), null: false
      add :plugin_id, :string, null: false
      add :resource_type, :string, null: false
      add :resource_id, :binary_id, null: false
      add :key, :string, null: false
      add :data, :map, null: false, default: %{}

      timestamps()
    end

    create unique_index(:plugin_records, [:company_id, :plugin_id, :resource_type, :resource_id, :key],
             name: :plugin_records_company_plugin_resource_key_index
           )

    create index(:plugin_records, [:company_id, :plugin_id])
    create index(:plugin_records, [:resource_type, :resource_id])
  end
end
