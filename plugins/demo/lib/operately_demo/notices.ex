defmodule OperatelyDemo.Notices do
  use Gettext, backend: OperatelyWeb.Gettext

  def append(notices, _ctx) when is_list(notices) do
    notices ++ [gettext("Demo")]
  end
end
