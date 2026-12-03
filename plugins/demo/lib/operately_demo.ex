defmodule OperatelyDemo do
  use Operately.Plugin, id: "demo", name: "Demo"

  alias OperatelyDemo.{Commands, Events, Notices, Page, Sidebar, UiLinks}

  @impl true
  def register(hooks) do
    hooks
    |> add_filter({:sidebar, :task}, &Sidebar.sections/2)
    |> add_filter({:sidebar, :project}, &Sidebar.sections/2)
    |> add_filter({:sidebar, :goal}, &Sidebar.sections/2)
    |> add_filter(:account_menu, &UiLinks.account_menu/2)
    |> add_filter(:top_nav, &UiLinks.top_nav/2)
    |> add_filter({:tabs, :project}, &UiLinks.project_tabs/2)
    |> add_filter({:page, "demo"}, &Page.content/2)
    |> add_filter(:demo_notices, &Notices.append/2)
    |> add_action(:task_created, &Events.on_task_created/1)
    |> register_command("add_note", &Commands.AddNote.run/2, requires: :can_edit)
  end
end
