defmodule Library.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    fact_path = Application.get_env(:library, :fact_path, "data/fact_db")

    children = [
      LibraryWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:library, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Library.PubSub},
      # Start a worker by calling: Library.Worker.start_link(arg)
      # {Library.Worker, arg},
      # Start to serve requests, typically the last entry
      # The event store: files, no database. Before the Endpoint, so nothing can
      # serve a request against a store that isn't up.
      {Fact.Supervisor, databases: [fact_path]},
      # For slice work that must not block the caller — an automation slice's
      # external calls run as tasks under here.
      {Task.Supervisor, name: Library.TaskSupervisor},
      {Library.Slices.SendReminder.Processor, Application.get_env(:library, :send_reminder, [])},
      LibraryWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Library.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @doc "The FACT database id, once the store can take an append."
  def fact_db, do: Datumo.Store.Fact.database_id!("fact_db")

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    LibraryWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
