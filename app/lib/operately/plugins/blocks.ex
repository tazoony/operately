defmodule Operately.Plugins.Blocks do
  @moduledoc """
  Closed set of UI blocks that plugins may return from filter hooks.
  """

  @valid_tones ~w(neutral info success warning critical)a

  def section(opts) when is_list(opts) do
    id = Keyword.fetch!(opts, :id)
    title = Keyword.fetch!(opts, :title)

    %{
      type: "section",
      id: to_string(id),
      title: title,
      empty: Keyword.get(opts, :empty),
      error: Keyword.get(opts, :error),
      items: Keyword.get(opts, :items, []) || [],
      commands: Keyword.get(opts, :commands, []) || []
    }
  end

  def text(content) when is_binary(content) do
    %{type: "text", content: content}
  end

  def link(opts) when is_list(opts) do
    %{
      type: "link",
      label: Keyword.fetch!(opts, :label),
      url: Keyword.fetch!(opts, :url),
      badge: Keyword.get(opts, :badge)
    }
  end

  def badge(label, opts \\ []) when is_binary(label) do
    tone = Keyword.get(opts, :tone, :neutral)

    if tone not in @valid_tones do
      raise ArgumentError, "invalid badge tone: #{inspect(tone)}"
    end

    %{type: "badge", label: label, tone: Atom.to_string(tone)}
  end

  def command(id, label, opts \\ []) when is_binary(id) and is_binary(label) do
    form =
      case Keyword.get(opts, :form, []) do
        fields when is_list(fields) -> fields
        _ -> []
      end

    %{
      type: "command",
      id: id,
      label: label,
      form: form
    }
  end

  def text_field(name, label, opts \\ []) when is_binary(name) and is_binary(label) do
    %{
      type: "text_field",
      name: name,
      label: label,
      placeholder: Keyword.get(opts, :placeholder),
      required: Keyword.get(opts, :required, true)
    }
  end

  @doc """
  Validates a list of top-level contribution blocks. Returns `{:ok, blocks}` or `{:error, reason}`.
  """
  def validate_contributions(blocks) when is_list(blocks) do
    Enum.reduce_while(blocks, {:ok, []}, fn block, {:ok, acc} ->
      case validate_block(block) do
        {:ok, valid} -> {:cont, {:ok, acc ++ [valid]}}
        {:error, reason} -> {:halt, {:error, reason}}
      end
    end)
  end

  def validate_contributions(_), do: {:error, :not_a_list}

  def validate_block(%{type: "section"} = block) do
    with :ok <- require_keys(block, [:id, :title]),
         {:ok, items} <- validate_items(Map.get(block, :items, [])),
         {:ok, commands} <- validate_commands(Map.get(block, :commands, [])) do
      {:ok, %{block | items: items, commands: commands}}
    end
  end

  def validate_block(%{type: "link"} = block) do
    with :ok <- require_keys(block, [:label, :url]),
         {:ok, badge} <- validate_optional_badge(Map.get(block, :badge)) do
      {:ok, %{block | badge: badge}}
    end
  end

  def validate_block(%{type: "text", content: content}) when is_binary(content) do
    {:ok, %{type: "text", content: content}}
  end

  def validate_block(%{type: "badge"} = block) do
    with :ok <- require_keys(block, [:label, :tone]) do
      tone = block.tone

      if tone in Enum.map(@valid_tones, &Atom.to_string/1) do
        {:ok, block}
      else
        {:error, {:invalid_tone, tone}}
      end
    end
  end

  def validate_block(%{type: "command"} = block) do
    with :ok <- require_keys(block, [:id, :label]),
         {:ok, form} <- validate_form(Map.get(block, :form, [])) do
      {:ok, %{block | form: form}}
    end
  end

  def validate_block(other), do: {:error, {:unknown_block, other}}

  defp validate_items(items) when is_list(items) do
    Enum.reduce_while(items, {:ok, []}, fn item, {:ok, acc} ->
      case validate_block(item) do
        {:ok, valid} -> {:cont, {:ok, acc ++ [valid]}}
        {:error, reason} -> {:halt, {:error, reason}}
      end
    end)
  end

  defp validate_items(_), do: {:error, :invalid_items}

  defp validate_commands(commands) when is_list(commands) do
    Enum.reduce_while(commands, {:ok, []}, fn command, {:ok, acc} ->
      case validate_block(command) do
        {:ok, %{type: "command"} = valid} -> {:cont, {:ok, acc ++ [valid]}}
        {:ok, _} -> {:halt, {:error, :command_expected}}
        {:error, reason} -> {:halt, {:error, reason}}
      end
    end)
  end

  defp validate_commands(_), do: {:error, :invalid_commands}

  defp validate_form(fields) when is_list(fields) do
    Enum.reduce_while(fields, {:ok, []}, fn field, {:ok, acc} ->
      case field do
        %{type: "text_field", name: name, label: label} = f when is_binary(name) and is_binary(label) ->
          {:cont, {:ok, acc ++ [f]}}

        _ ->
          {:halt, {:error, {:invalid_form_field, field}}}
      end
    end)
  end

  defp validate_form(_), do: {:error, :invalid_form}

  defp validate_optional_badge(nil), do: {:ok, nil}

  defp validate_optional_badge(badge) do
    validate_block(badge)
  end

  defp require_keys(map, keys) do
    missing = Enum.reject(keys, &Map.has_key?(map, &1))

    if missing == [] do
      :ok
    else
      {:error, {:missing_keys, missing}}
    end
  end
end
