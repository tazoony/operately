defmodule OperatelyWeb.Api.Plugins.RunCommandTest do
  use OperatelyWeb.TurboCase

  alias Operately.Access.Binding
  alias Operately.Plugins

  setup ctx do
    ctx
    |> Factory.setup()
    |> Factory.add_company_member(:viewer)
    |> Factory.add_space(:space)
    |> Factory.add_project(:project, :space, company_access_level: Binding.view_access())
    |> Factory.add_project_milestone(:milestone, :project)
    |> Factory.add_project_task(:task, :milestone)
  end

  test "adds a note when the actor can edit", ctx do
    assert {:ok, _} = Plugins.set_enabled(ctx.company.id, "demo", true)
    ctx = Factory.log_in_person(ctx, :creator)

    assert {200, res} =
             mutation(ctx.conn, [:plugins, :run_command], %{
               plugin_id: "demo",
               command_id: "add_note",
               resource_type: "task",
               resource_id: Paths.task_id(ctx.task),
               params: Jason.encode!(%{"text" => "Hello note"})
             })

    assert [%{type: "section", items: [%{type: "text", content: "Hello note"}]}] = res.contributions
  end

  test "forbids viewers without edit access", ctx do
    assert {:ok, _} = Plugins.set_enabled(ctx.company.id, "demo", true)
    ctx = Factory.log_in_person(ctx, :viewer)

    assert {403, _} =
             mutation(ctx.conn, [:plugins, :run_command], %{
               plugin_id: "demo",
               command_id: "add_note",
               resource_type: "task",
               resource_id: Paths.task_id(ctx.task),
               params: Jason.encode!(%{"text" => "Nope"})
             })
  end
end
