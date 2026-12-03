defmodule OperatelyWeb.Api.Plugins.SetEnabledTest do
  use OperatelyWeb.TurboCase

  alias Operately.Plugins

  setup ctx do
    ctx
    |> Factory.setup()
    |> Factory.add_company_member(:member)
    |> Factory.add_company_admin(:admin)
    |> Factory.add_space(:space)
    |> Factory.add_project(:project, :space)
    |> Factory.add_project_milestone(:milestone, :project)
    |> Factory.add_project_task(:task, :milestone)
  end

  test "non-admins are forbidden", ctx do
    ctx = Factory.log_in_person(ctx, :member)

    assert {403, _} =
             mutation(ctx.conn, [:plugins, :set_enabled], %{
               plugin_id: "demo",
               enabled: true
             })
  end

  test "admin can enable and then see contributions", ctx do
    ctx = Factory.log_in_person(ctx, :admin)

    assert {200, res} =
             mutation(ctx.conn, [:plugins, :set_enabled], %{
               plugin_id: "demo",
               enabled: true
             })

    assert res.plugin.enabled == true
    assert Plugins.enabled?(ctx.company.id, "demo")

    assert {200, contrib} =
             query(ctx.conn, [:plugins, :contributions], %{
               slot: "sidebar:task",
               resource_id: Paths.task_id(ctx.task)
             })

    assert [%{id: "demo"}] = contrib.contributions
  end
end
