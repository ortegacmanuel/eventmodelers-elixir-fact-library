defmodule Library.Slices.AddBook.Scenarios do
  use Datumo.Model.Scenarios, slice: "Add book"

  alias Library.Slices.AddBook.AddBook
  alias Library.Slices.AddBook.BookAdded

  scenario "A book is added to the catalogue" do
    decide %AddBook{book_id: "b1", title: "The Hobbit", author: "J. R. R. Tolkien"}
    expect {:ok, [%BookAdded{book_id: "b1", title: "The Hobbit", author: "J. R. R. Tolkien"}]}
  end
end
