defmodule Library.Slices.AddBook.AddBook do
  use Datumo.Command, generated: [:book_id]

  embedded_schema do
    field :book_id, :string
    field :title, :string
    field :author, :string
  end

  # Filled by the server, whoever calls (`Datumo.Entry`).
  def generated(_actor), do: %{book_id: Ecto.UUID.generate()}
end
