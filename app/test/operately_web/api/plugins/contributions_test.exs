defmodule OperatelyWeb.Api.Plugins.ContributionsTest do
  use OperatelyWeb.TurboCase

  alias Operately.Plugins

  describe "security" do
    test "requires authentication", ctx do
      assert {401, _} = query(ctx.conn, [:plugins, :contributions], %{slot: "top_nav"})
    end
  end

  describe "functionality" do
    setup ctx do
      ctx
      |> Factory.setup()
      |> Factory.add_company_member(:member)
      |> Factory.add_space(:space)
      |> Factory.add_project(:project, :space)
      |> Factory.add_project_milestone(:milestone, :project)
      |> Factory.add_project_task(:task, :milestone)
      |> Factory.log_in_person(:member)
    end

    test "returns empty contributions when plugin is disabled", ctx do
      assert {200, res} =
               query(ctx.conn, [:plugins, :contributions], %{
                 slot: "sidebar:task",
                 resource_id: Paths.task_id(ctx.task)
               })

      assert res.contributions == []
    end

    test "returns demo section when plugin is enabled", ctx do
      assert {:ok, _} = Plugins.set_enabled(ctx.company.id, "demo", true)

      assert {200, res} =
               query(ctx.conn, [:plugins, :contributions], %{
                 slot: "sidebar:task",
                 resource_id: Paths.task_id(ctx.task)
               })

      assert [%{type: "section", id: "demo", title: "Demo"}] = res.contributions
    end
  end
end
