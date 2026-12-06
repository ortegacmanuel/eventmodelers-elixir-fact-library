defmodule LibraryWeb.Librarian do
  @moduledoc """
  Who the screens act as. The library has no sign-in yet, so whoever opens a
  screen is the desk librarian; the actor goes to `Library.Model` with every
  call, which checks it against each slice's `access`.
  """
  import Phoenix.Component, only: [assign: 3]

  @desk %{librarian: "desk"}

  def on_mount(:default, _params, _session, socket), do: {:cont, assign(socket, :actor, @desk)}
end
