defmodule LibraryWeb.Router do
  use LibraryWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {LibraryWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", LibraryWeb do
    pipe_through :browser

    live_session :librarian, on_mount: LibraryWeb.Librarian do
      live "/", CatalogueLive
      live "/books/new", AddBookLive
      live "/books/correct-title", CorrectBookTitleLive
      live "/loans/new", LendBookLive
      live "/returns/new", ReturnBookLive
      live "/members/loans", MemberLoansLive
    end
  end

  # The model as JSON, checked as the screens are (`Datumo.Web`).
  scope "/" do
    pipe_through :api

    forward "/api", Datumo.Web,
      model: Library.Model,
      openapi: [security_schemes: %{"bearer" => %{"type" => "http", "scheme" => "bearer"}}],
      # The page to try the API (/api/docs), where the dev routes are.
      docs: Application.compile_env(:library, :dev_routes, false)
  end

  # Enable LiveDashboard in development
  if Application.compile_env(:library, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: LibraryWeb.Telemetry
    end
  end
end
