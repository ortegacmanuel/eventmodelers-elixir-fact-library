defmodule Library.Slices.CorrectBookTitle.Scenarios do
  use Datumo.Model.Scenarios, slice: "Correct book title"

  alias Library.Slices.AddBook.BookAdded
  alias Library.Slices.CorrectBookTitle.BookTitleCorrected
  alias Library.Slices.CorrectBookTitle.CorrectBookTitle

  scenario "The title of an added book is corrected" do
    given [%BookAdded{book_id: "b1", title: "The Hobit", author: "J. R. R. Tolkien"}]
    decide %CorrectBookTitle{book_id: "b1", title: "The Hobbit"}
    expect {:ok, [%BookTitleCorrected{book_id: "b1", title: "The Hobbit"}]}
  end

  scenario "A book that was never added can't be corrected" do
    decide %CorrectBookTitle{book_id: "b9", title: "The Hobbit"}
    expect {:error, :book_not_found}
  end
end
