defmodule Library.Slices.ReturnBook.ReturnBook do
  use Datumo.Command, generated: [:returned_at]

  embedded_schema do
    field :book_id, :string
    field :returned_at, :string
  end

  # Filled by the server, whoever calls (`Datumo.Entry`).
  def generated(_actor), do: %{returned_at: DateTime.utc_now() |> DateTime.to_iso8601()}
end
