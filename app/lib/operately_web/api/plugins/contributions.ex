defmodule OperatelyWeb.Api.Plugins.Contributions do
  use TurboConnect.Query
  use OperatelyWeb.Api.Helpers

  alias Operately.Plugins
  alias OperatelyWeb.Api.Plugins.Context

  inputs do
    field :slot, :string, null: false
    field? :resource_id, :id, null: true
  end

  outputs do
    field :contributions, :json, null: false
  end

  def call(conn, inputs) do
    person = me(conn)
    company = company(conn)

    with {:ok, slot} <- Context.parse_slot(inputs.slot),
         {:ok, ctx} <- Context.load_for_slot(person, company, slot, inputs[:resource_id], company_read_only(conn)) do
      contributions = Plugins.contributions(slot, ctx)
      {:ok, %{contributions: contributions}}
    else
      {:error, :forbidden} -> {:error, :forbidden}
      {:error, :not_found} -> {:error, :not_found}
      {:error, :bad_request} -> {:error, :bad_request}
      {:error, _} -> {:error, :bad_request}
    end
  end
end
