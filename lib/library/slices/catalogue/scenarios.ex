defmodule Library.Slices.Catalogue.Scenarios do
  use Datumo.Model.Scenarios, slice: "Catalogue"

  alias Library.Slices.AddBook.BookAdded
  alias Library.Slices.CorrectBookTitle.BookTitleCorrected
  alias Library.Slices.LendBook.BookLent
  alias Library.Slices.ReturnBook.BookReturned

  scenario "Every added book, with whether it can be lent" do
    given [
      %BookAdded{book_id: "b1", title: "The Hobbit", author: "J. R. R. Tolkien"},
      %BookAdded{book_id: "b2", title: "Dune", author: "Frank Herbert"},
      %BookLent{
        loan_id: "l1",
        book_id: "b1",
        member_id: "m1",
        due_on: ~D[2026-11-17],
        lent_at: "2026-11-03T10:00:00Z"
      }
    ]

    read nil

    expect [
      %{author: "J. R. R. Tolkien", available: false, book_id: "b1", title: "The Hobbit"},
      %{author: "Frank Herbert", available: true, book_id: "b2", title: "Dune"}
    ]
  end

  scenario "A returned book is available again" do
    given [
      %BookAdded{book_id: "b1", title: "The Hobbit", author: "J. R. R. Tolkien"},
      %BookLent{
        loan_id: "l1",
        book_id: "b1",
        member_id: "m1",
        due_on: ~D[2026-11-17],
        lent_at: "2026-11-03T10:00:00Z"
      },
      %BookReturned{
        loan_id: "l1",
        book_id: "b1",
        member_id: "m1",
        returned_at: "2026-11-10T17:30:00Z"
      }
    ]

    read nil
    expect [%{author: "J. R. R. Tolkien", available: true, book_id: "b1", title: "The Hobbit"}]
  end

  scenario "A corrected title replaces the old one" do
    given [
      %BookAdded{book_id: "b1", title: "The Hobit", author: "J. R. R. Tolkien"},
      %BookTitleCorrected{book_id: "b1", title: "The Hobbit"}
    ]

    read nil
    expect [%{author: "J. R. R. Tolkien", available: true, book_id: "b1", title: "The Hobbit"}]
  end

  scenario "An empty library has an empty catalogue" do
    read nil
    expect []
  end
end
