defmodule Library.Slices.AddBook.BookAdded do
  @derive {Datumo.Event, type: "BookAdded", tags: [:book_id]}
  defstruct [:book_id, :title, :author]
end
