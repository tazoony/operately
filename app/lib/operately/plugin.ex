defmodule Operately.Plugin do
  @moduledoc """
  Behaviour and helpers for Operately plugins.

  A plugin module uses this macro, implements `register/1`, and declares its
  filter hooks, action hooks, and commands.
  """

  @type hook_bag :: %{
          plugin_id: String.t(),
          filters: [{term(), function()}],
          actions: [{atom(), function()}],
          commands: [{String.t(), map()}]
        }

  @callback register(hook_bag()) :: hook_bag()
  @callback manifest() :: map()

  defmacro __using__(opts) do
    id = Keyword.fetch!(opts, :id)
    name = Keyword.get(opts, :name, id)
    connection = Keyword.get(opts, :connection, nil)

    quote do
      @behaviour Operately.Plugin

      @plugin_id unquote(id)
      @plugin_name unquote(name)
      @plugin_connection unquote(connection)

      def id, do: @plugin_id
      def name, do: @plugin_name

      @impl true
      def manifest do
        %{
          id: @plugin_id,
          name: @plugin_name,
          connection: @plugin_connection,
          module: __MODULE__
        }
      end

      def add_filter(hooks, hook_name, fun) when is_function(fun, 2) do
        Map.update!(hooks, :filters, &[{hook_name, fun} | &1])
      end

      def add_action(hooks, hook_name, fun) when is_atom(hook_name) and is_function(fun, 1) do
        Map.update!(hooks, :actions, &[{hook_name, fun} | &1])
      end

      def register_command(hooks, command_id, fun, opts \\ []) when is_binary(command_id) and is_function(fun, 2) do
        entry = %{
          id: command_id,
          fun: fun,
          requires: Keyword.get(opts, :requires)
        }

        Map.update!(hooks, :commands, &[{command_id, entry} | &1])
      end

      defoverridable manifest: 0
    end
  end

  def empty_bag(plugin_id) when is_binary(plugin_id) do
    %{plugin_id: plugin_id, filters: [], actions: [], commands: []}
  end
end
