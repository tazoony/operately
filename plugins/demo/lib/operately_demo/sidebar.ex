defmodule OperatelyDemo.Sidebar do
  use Gettext, backend: OperatelyWeb.Gettext

  alias Operately.Plugins
  alias Operately.Plugins.Blocks

  def sections(sections, ctx) do
    notes = notes_for(ctx)

    section =
      Blocks.section(
        id: "demo",
        title: gettext("Demo"),
        empty: gettext("No demo notes yet."),
        items: Enum.map(notes, fn note -> Blocks.text(note["text"] || "") end),
        commands: [
          Blocks.command("add_note", gettext("Add a note"),
            form: [Blocks.text_field("text", gettext("Note"), placeholder: gettext("Write a short note"))]
          )
        ]
      )

    sections ++ [section]
  end

  defp notes_for(%{company_id: company_id, resource_type: resource_type, resource: %{id: resource_id}}) do
    Plugins.list_record_items(company_id, "demo", resource_type, resource_id, "notes")
  end

  defp notes_for(_), do: []
end
