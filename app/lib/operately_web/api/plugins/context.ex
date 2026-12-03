defmodule OperatelyWeb.Api.Plugins.Context do
  @moduledoc false

  alias Operately.Plugins
  alias Operately.Tasks.Task
  alias Operately.Projects.Project
  alias Operately.Projects.Permissions, as: ProjectPermissions
  alias Operately.Goals.Goal
  alias Operately.Goals.Permissions, as: GoalPermissions

  def parse_slot(slot) when is_binary(slot) do
    case String.split(slot, ":", parts: 2) do
      ["sidebar", resource] when resource in ["task", "project", "goal"] ->
        {:ok, {:sidebar, String.to_existing_atom(resource)}}

      ["tabs", "project"] ->
        {:ok, {:tabs, :project}}

      ["page", plugin_id] when plugin_id != "" ->
        {:ok, {:page, plugin_id}}

      ["account_menu"] ->
        {:ok, :account_menu}

      ["top_nav"] ->
        {:ok, :top_nav}

      ["demo_notices"] ->
        {:ok, :demo_notices}

      _ ->
        {:error, :bad_request}
    end
  rescue
    ArgumentError -> {:error, :bad_request}
  end

  def parse_slot(_), do: {:error, :bad_request}

  def slot_to_string({:sidebar, resource}), do: "sidebar:#{resource}"
  def slot_to_string({:tabs, resource}), do: "tabs:#{resource}"
  def slot_to_string({:page, plugin_id}), do: "page:#{plugin_id}"
  def slot_to_string(atom) when is_atom(atom), do: Atom.to_string(atom)

  def load_for_slot(person, company, slot, resource_id, company_read_only) do
    case slot do
      {:sidebar, :task} -> load_task(person, company, resource_id, company_read_only)
      {:sidebar, :project} -> load_project(person, company, resource_id, company_read_only)
      {:sidebar, :goal} -> load_goal(person, company, resource_id, company_read_only)
      {:tabs, :project} -> load_project(person, company, resource_id, company_read_only)
      {:page, _} -> load_company_context(person, company, company_read_only)
      :account_menu -> load_company_context(person, company, company_read_only)
      :top_nav -> load_company_context(person, company, company_read_only)
      :demo_notices -> load_company_context(person, company, company_read_only)
      _ -> {:error, :bad_request}
    end
  end

  def load_resource(person, company, resource_type, resource_id, company_read_only) do
    case resource_type do
      "task" -> load_task(person, company, resource_id, company_read_only)
      "project" -> load_project(person, company, resource_id, company_read_only)
      "goal" -> load_goal(person, company, resource_id, company_read_only)
      "company" -> load_company_context(person, company, company_read_only)
      _ -> {:error, :bad_request}
    end
  end

  defp load_task(person, company, resource_id, company_read_only) do
    with {:ok, id} <- require_id(resource_id),
         {:ok, task} <- Task.get(person, id: id, opts: [preload: [:project]]),
         {:ok, :allowed} <- ProjectPermissions.check(task.request_info.access_level, :can_view, company_read_only: company_read_only) do
      can_edit =
        match?({:ok, :allowed}, ProjectPermissions.check(task.request_info.access_level, :can_edit, company_read_only: company_read_only))

      {:ok,
       Plugins.build_context(%{
         company: company,
         company_id: company.id,
         person: person,
         resource_type: "task",
         resource: task,
         task: task,
         can_edit: can_edit,
         permissions: %{can_view: true, can_edit: can_edit}
       })}
    else
      {:error, :forbidden} -> {:error, :forbidden}
      {:error, _} -> {:error, :not_found}
    end
  end

  defp load_project(person, company, resource_id, company_read_only) do
    with {:ok, id} <- require_id(resource_id),
         {:ok, project} <- Project.get(person, id: id),
         {:ok, :allowed} <- ProjectPermissions.check(project.request_info.access_level, :can_view, company_read_only: company_read_only) do
      can_edit =
        match?({:ok, :allowed}, ProjectPermissions.check(project.request_info.access_level, :can_edit, company_read_only: company_read_only))

      {:ok,
       Plugins.build_context(%{
         company: company,
         company_id: company.id,
         person: person,
         resource_type: "project",
         resource: project,
         project: project,
         can_edit: can_edit,
         permissions: %{can_view: true, can_edit: can_edit}
       })}
    else
      {:error, :forbidden} -> {:error, :forbidden}
      {:error, _} -> {:error, :not_found}
    end
  end

  defp load_goal(person, company, resource_id, company_read_only) do
    with {:ok, id} <- require_id(resource_id),
         {:ok, goal} <- Goal.get(person, id: id),
         {:ok, :allowed} <- GoalPermissions.check(goal.request_info.access_level, :can_view, company_read_only: company_read_only) do
      can_edit =
        match?({:ok, :allowed}, GoalPermissions.check(goal.request_info.access_level, :can_edit, company_read_only: company_read_only))

      {:ok,
       Plugins.build_context(%{
         company: company,
         company_id: company.id,
         person: person,
         resource_type: "goal",
         resource: goal,
         goal: goal,
         can_edit: can_edit,
         permissions: %{can_view: true, can_edit: can_edit}
       })}
    else
      {:error, :forbidden} -> {:error, :forbidden}
      {:error, _} -> {:error, :not_found}
    end
  end

  defp load_company_context(person, company, _company_read_only) do
    {:ok,
     Plugins.build_context(%{
       company: company,
       company_id: company.id,
       person: person,
       resource_type: "company",
       resource: company,
       can_edit: false,
       permissions: %{can_view: true, can_edit: false}
     })}
  end

  defp require_id(nil), do: {:error, :bad_request}
  defp require_id(""), do: {:error, :bad_request}
  defp require_id(id) when is_binary(id), do: {:ok, id}
  defp require_id(_), do: {:error, :bad_request}
end
