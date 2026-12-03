defmodule OperatelyDemo.Events do
  alias Operately.Plugins

  def on_task_created(ctx) do
    task = Map.get(ctx, :task) || Map.get(ctx, :resource)

    item = %{
      "task_id" => task && Map.get(task, :id),
      "task_name" => task && Map.get(task, :name),
      "at" => DateTime.utc_now() |> DateTime.to_iso8601()
    }

    Plugins.append_record_item(ctx.company_id, "demo", "company", ctx.company_id, "task_events", item)
  end
end
