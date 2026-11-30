defmodule Library.Slices.AddBook.AddBook do
  use Datumo.Command

  embedded_schema do
    field :book_id, :string
    field :title, :string
    field :author, :string
  end
end
