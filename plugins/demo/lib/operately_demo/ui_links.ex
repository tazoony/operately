defmodule OperatelyDemo.UiLinks do
  use Gettext, backend: OperatelyWeb.Gettext

  alias Operately.Plugins.Blocks
  alias OperatelyWeb.Paths

  def account_menu(items, ctx) do
    items ++ [Blocks.link(label: gettext("Demo plugin"), url: demo_url(ctx))]
  end

  def top_nav(items, ctx) do
    items ++ [Blocks.link(label: gettext("Demo"), url: demo_url(ctx))]
  end

  def project_tabs(items, ctx) do
    items ++ [Blocks.link(label: gettext("Demo"), url: demo_url(ctx))]
  end

  defp demo_url(%{company: company}) when not is_nil(company) do
    Paths.plugin_path(company, "demo")
  end

  defp demo_url(_ctx), do: "/plugins/demo"
end
