defmodule OperatelyDemo.Commands.AddNote do
  alias Operately.Plugins
  alias OperatelyDemo.Sidebar

  def run(params, ctx) do
    text = Map.get(params, "text") || Map.get(params, :text)

    cond do
      not is_binary(text) or String.trim(text) == "" ->
        {:error, :invalid_params}

      true ->
        item = %{
          "text" => String.trim(text),
          "at" => DateTime.utc_now() |> DateTime.to_iso8601()
        }

        case Plugins.append_record_item(ctx.company_id, "demo", ctx.resource_type, ctx.resource.id, "notes", item) do
          {:ok, _} ->
            {:ok, %{contributions: Sidebar.sections([], ctx)}}

          {:error, reason} ->
            {:error, reason}
        end
    end
  end
end
