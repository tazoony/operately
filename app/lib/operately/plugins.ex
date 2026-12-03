defmodule Operately.Plugins do
  @moduledoc """
  Public entry points for the plugin framework.
  """

  alias Operately.Plugins.{CompanyPlugins, Hooks, Records, Registry}

  def list_manifests, do: Registry.list_manifests()
  def list_for_company(company_id), do: CompanyPlugins.list_for_company(company_id)
  def enabled?(company_id, plugin_id), do: CompanyPlugins.enabled?(company_id, plugin_id)
  def set_enabled(company_id, plugin_id, enabled), do: CompanyPlugins.set_enabled(company_id, plugin_id, enabled)

  def apply_filters(hook_name, initial, ctx, opts \\ []), do: Hooks.apply_filters(hook_name, initial, ctx, opts)
  def do_action(hook_name, ctx, opts \\ []), do: Hooks.do_action(hook_name, ctx, opts)

  def get_command(plugin_id, command_id), do: Registry.get_command(plugin_id, command_id)
  def get_manifest(plugin_id), do: Registry.get_manifest(plugin_id)

  def put_record(company_id, plugin_id, resource_type, resource_id, key, data),
    do: Records.put(company_id, plugin_id, resource_type, resource_id, key, data)

  def list_record_items(company_id, plugin_id, resource_type, resource_id, key),
    do: Records.list_items(company_id, plugin_id, resource_type, resource_id, key)

  def append_record_item(company_id, plugin_id, resource_type, resource_id, key, item),
    do: Records.append_list_item(company_id, plugin_id, resource_type, resource_id, key, item)

  def contributions(slot, ctx) do
    apply_filters(slot, [], ctx, validate: :contributions)
  end

  def build_context(attrs) when is_map(attrs) do
    Map.merge(
      %{
        company: nil,
        company_id: nil,
        person: nil,
        resource_type: nil,
        resource: nil,
        permissions: %{},
        can_edit: false
      },
      attrs
    )
  end
end
