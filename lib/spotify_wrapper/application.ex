defmodule SpotifyWrapper.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      SpotifyWrapperWeb.Telemetry,
      SpotifyWrapper.Repo,
      {DNSCluster, query: Application.get_env(:spotify_wrapper, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: SpotifyWrapper.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: SpotifyWrapper.Finch},
      # Start a worker by calling: SpotifyWrapper.Worker.start_link(arg)
      # {SpotifyWrapper.Worker, arg},
      # Start to serve requests, typically the last entry
      SpotifyWrapperWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: SpotifyWrapper.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    SpotifyWrapperWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
