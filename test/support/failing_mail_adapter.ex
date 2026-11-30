defmodule Treesongs.FailingMailAdapter do
  @moduledoc "A mail adapter whose deliveries always fail."
  use Swoosh.Adapter

  @impl true
  def deliver(_email, _config), do: {:error, :unreachable}
end
