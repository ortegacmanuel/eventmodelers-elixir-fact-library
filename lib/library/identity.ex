defmodule Library.Identity do
  @moduledoc """
  Who is calling the model, as the library knows it (`Datumo.Identity`).

  Every screen on the board sits in one lane, "Librarian", so the library has
  one kind of actor: `%{librarian: name}`. It has no sign-in yet: the screens
  act as the desk librarian (`LibraryWeb.Librarian`). A sign-in would put the
  librarian it found in the same map, and nothing here would change. The
  JSON API says who it is with a token (`identify/1`).
  """
  @behaviour Datumo.Identity

  @impl true
  def allowed?(%{librarian: name}, :librarian) when is_binary(name), do: true
  def allowed?(_actor, _access), do: false

  @impl true
  def audit(%{librarian: name}), do: %{"librarian" => name}

  # The JSON API (`Datumo.Web` at /api): a librarian's tool sends the token in
  # `Authorization: Bearer …` and acts as the "api" librarian. Without a token
  # configured (`LIBRARY_API_TOKEN`), no request is anyone.
  @impl true
  def identify(conn) do
    token = Application.get_env(:library, :api_token)

    with "Bearer " <> sent <- conn |> Plug.Conn.get_req_header("authorization") |> List.first(""),
         true <- is_binary(token) and Plug.Crypto.secure_compare(sent, token) do
      %{librarian: "api"}
    else
      _ -> nil
    end
  end
end
