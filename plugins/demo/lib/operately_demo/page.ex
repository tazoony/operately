defmodule OperatelyDemo.Page do
  use Gettext, backend: OperatelyWeb.Gettext

  alias Operately.Plugins
  alias Operately.Plugins.Blocks

  def content(blocks, ctx) do
    notices = Plugins.apply_filters(:demo_notices, [gettext("Framework")], ctx)
    events = Plugins.list_record_items(ctx.company_id, "demo", "company", ctx.company_id, "task_events")

    blocks ++
      [
        Blocks.section(
          id: "demo-page-notices",
          title: gettext("Filter notices"),
          items: Enum.map(notices, &Blocks.text/1)
        ),
        Blocks.section(
          id: "demo-page-events",
          title: gettext("Task created events"),
          empty: gettext("No task events captured yet."),
          items:
            Enum.map(events, fn event ->
              Blocks.text("#{event["task_name"]} (#{event["task_id"]})")
            end)
        )
      ]
  end
end
