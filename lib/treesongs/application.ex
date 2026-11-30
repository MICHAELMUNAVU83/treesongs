defmodule Treesongs.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      TreesongsWeb.Telemetry,
      Treesongs.Repo,
      {DNSCluster, query: Application.get_env(:treesongs, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Treesongs.PubSub},
      {Treesongs.Sales.Throttle, name: Treesongs.Sales.Throttle},
      # Start to serve requests, typically the last entry
      TreesongsWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Treesongs.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    TreesongsWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
