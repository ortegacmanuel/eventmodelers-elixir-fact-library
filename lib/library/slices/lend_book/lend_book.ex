defmodule Library.Slices.LendBook.LendBook do
  use Datumo.Command, generated: [:loan_id, :lent_at]

  embedded_schema do
    field :loan_id, :string
    field :book_id, :string
    field :member_id, :string
    field :due_on, :date
    field :lent_at, :string
  end

  # Filled by the server, whoever calls (`Datumo.Entry`).
  def generated(_actor),
    do: %{loan_id: Ecto.UUID.generate(), lent_at: DateTime.utc_now() |> DateTime.to_iso8601()}
end
