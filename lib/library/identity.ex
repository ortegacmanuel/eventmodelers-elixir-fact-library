defmodule Library.Identity do
  @moduledoc """
  Who is calling the model, as the library knows it (`Datumo.Identity`).

  Every screen on the board sits in one lane, "Librarian", so the library has
  one kind of actor: `%{librarian: name}`. It has no sign-in yet: the screens
  act as the desk librarian (`LibraryWeb.Librarian`). A sign-in would put the
  librarian it found in the same map, and nothing here would change.
  """
  @behaviour Datumo.Identity

  @impl true
  def allowed?(%{librarian: name}, :librarian) when is_binary(name), do: true
  def allowed?(_actor, _access), do: false

  @impl true
  def audit(%{librarian: name}), do: %{"librarian" => name}
end
