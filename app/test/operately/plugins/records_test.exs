defmodule Operately.Plugins.RecordsTest do
  use Operately.DataCase

  alias Operately.Plugins

  setup ctx do
    Factory.setup(ctx)
  end

  test "records are scoped by company and plugin", ctx do
    company_id = ctx.company.id
    resource_id = Ecto.UUID.generate()

    assert {:ok, _} =
             Plugins.put_record(company_id, "demo", "task", resource_id, "notes", %{"items" => [%{"text" => "one"}]})

    assert Plugins.list_record_items(company_id, "demo", "task", resource_id, "notes") == [%{"text" => "one"}]
    assert Plugins.list_record_items(company_id, "other", "task", resource_id, "notes") == []
    assert Plugins.list_record_items(Ecto.UUID.generate(), "demo", "task", resource_id, "notes") == []
  end

  test "append_record_item grows the list", ctx do
    company_id = ctx.company.id
    resource_id = Ecto.UUID.generate()

    assert {:ok, _} = Plugins.append_record_item(company_id, "demo", "task", resource_id, "notes", %{"text" => "a"})
    assert {:ok, _} = Plugins.append_record_item(company_id, "demo", "task", resource_id, "notes", %{"text" => "b"})

    assert Plugins.list_record_items(company_id, "demo", "task", resource_id, "notes") == [
             %{"text" => "a"},
             %{"text" => "b"}
           ]
  end
end
