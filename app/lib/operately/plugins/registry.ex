defmodule Operately.Plugins.Registry do
  @moduledoc """
  Holds the registered plugin manifests and hook tables in memory.
  """

  use GenServer

  alias Operately.Plugin

  def start_link(_opts \\ []) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def reload do
    GenServer.call(__MODULE__, :reload)
  end

  def list_manifests do
    GenServer.call(__MODULE__, :list_manifests)
  end

  def get_manifest(plugin_id) when is_binary(plugin_id) do
    GenServer.call(__MODULE__, {:get_manifest, plugin_id})
  end

  def filters_for(hook_name) do
    GenServer.call(__MODULE__, {:filters_for, hook_name})
  end

  def actions_for(hook_name) when is_atom(hook_name) do
    GenServer.call(__MODULE__, {:actions_for, hook_name})
  end

  def get_command(plugin_id, command_id) when is_binary(plugin_id) and is_binary(command_id) do
    GenServer.call(__MODULE__, {:get_command, plugin_id, command_id})
  end

  @impl GenServer
  def init(_opts) do
    {:ok, build_state()}
  end

  @impl GenServer
  def handle_call(:reload, _from, _state) do
    state = build_state()
    {:reply, :ok, state}
  end

  def handle_call(:list_manifests, _from, state) do
    {:reply, state.manifests, state}
  end

  def handle_call({:get_manifest, plugin_id}, _from, state) do
    {:reply, Map.get(state.manifest_by_id, plugin_id), state}
  end

  def handle_call({:filters_for, hook_name}, _from, state) do
    {:reply, Map.get(state.filters, hook_name, []), state}
  end

  def handle_call({:actions_for, hook_name}, _from, state) do
    {:reply, Map.get(state.actions, hook_name, []), state}
  end

  def handle_call({:get_command, plugin_id, command_id}, _from, state) do
    commands = Map.get(state.commands, plugin_id, %{})
    {:reply, Map.get(commands, command_id), state}
  end

  defp build_state do
    modules = Application.get_env(:operately, :plugins, [])

    bags =
      Enum.map(modules, fn module ->
        Code.ensure_loaded!(module)
        bag = Plugin.empty_bag(module.id())
        registered = module.register(bag)

        {module.manifest(), %{registered | filters: Enum.reverse(registered.filters), actions: Enum.reverse(registered.actions), commands: Enum.reverse(registered.commands)}}
      end)

    manifests = Enum.map(bags, fn {manifest, _} -> manifest end)
    manifest_by_id = Map.new(manifests, &{&1.id, &1})

    filters =
      bags
      |> Enum.flat_map(fn {manifest, bag} ->
        Enum.map(bag.filters, fn {hook_name, fun} -> {hook_name, %{plugin_id: manifest.id, fun: fun}} end)
      end)
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))

    actions =
      bags
      |> Enum.flat_map(fn {manifest, bag} ->
        Enum.map(bag.actions, fn {hook_name, fun} -> {hook_name, %{plugin_id: manifest.id, fun: fun}} end)
      end)
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))

    commands =
      Map.new(bags, fn {manifest, bag} ->
        {manifest.id, Map.new(bag.commands)}
      end)

    %{
      manifests: manifests,
      manifest_by_id: manifest_by_id,
      filters: filters,
      actions: actions,
      commands: commands
    }
  end
end
