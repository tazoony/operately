defmodule Operately.Plugins.DemoTest do
  use Operately.DataCase

  alias Operately.Plugins

  setup ctx do
    Factory.setup(ctx)
  end

  test "demo_notices filter appends Demo when enabled", ctx do
    assert {:ok, _} = Plugins.set_enabled(ctx.company.id, "demo", true)

    notices =
      Plugins.apply_filters(
        :demo_notices,
        ["Framework"],
        Plugins.build_context(%{company_id: ctx.company.id, company: ctx.company})
      )

    assert notices == ["Framework", "Demo"]
  end

  test "task_created action stores an event", ctx do
    assert {:ok, _} = Plugins.set_enabled(ctx.company.id, "demo", true)

    task = %{id: Ecto.UUID.generate(), name: "Created via demo"}

    :ok =
      Plugins.do_action(
        :task_created,
        Plugins.build_context(%{
          company_id: ctx.company.id,
          task: task,
          resource: task
        })
      )

    events = Plugins.list_record_items(ctx.company.id, "demo", "company", ctx.company.id, "task_events")
    assert Enum.any?(events, &(&1["task_id"] == task.id))
  end
end
