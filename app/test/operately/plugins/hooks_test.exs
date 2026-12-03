defmodule Operately.Plugins.HooksTest do
  use Operately.DataCase

  alias Operately.Plugins
  alias Operately.Plugins.Blocks

  setup ctx do
    Factory.setup(ctx)
  end

  test "applies filters from enabled plugins only", ctx do
    company_id = ctx.company.id
    base_ctx = Plugins.build_context(%{company_id: company_id, company: ctx.company})

    assert Plugins.apply_filters(:demo_notices, ["Framework"], base_ctx) == ["Framework"]

    assert {:ok, _} = Plugins.set_enabled(company_id, "demo", true)
    assert Plugins.apply_filters(:demo_notices, ["Framework"], base_ctx) == ["Framework", "Demo"]
  end

  test "rejects invalid contribution blocks", _ctx do
    assert {:error, _} = Blocks.validate_contributions([%{type: "nope"}])
  end

  test "action hooks run for enabled plugins", ctx do
    assert {:ok, _} = Plugins.set_enabled(ctx.company.id, "demo", true)

    task = %{id: Ecto.UUID.generate(), name: "Hook task"}

    :ok =
      Plugins.do_action(
        :task_created,
        Plugins.build_context(%{
          company_id: ctx.company.id,
          task: task,
          resource: task,
          resource_type: "task"
        })
      )

    events = Plugins.list_record_items(ctx.company.id, "demo", "company", ctx.company.id, "task_events")
    assert Enum.any?(events, &(&1["task_name"] == "Hook task"))
  end
end
