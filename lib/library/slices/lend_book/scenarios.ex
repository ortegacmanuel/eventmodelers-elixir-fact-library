defmodule Library.Slices.LendBook.Scenarios do
  use Datumo.Model.Scenarios, slice: "Lend book"

  alias Library.Slices.AddBook.BookAdded
  alias Library.Slices.LendBook.{BookLent, LendBook}

  scenario "An added book is lent to a member" do
    given [%BookAdded{book_id: "b1", title: "The Hobbit", author: "J. R. R. Tolkien"}]

    decide %LendBook{
      loan_id: "l1",
      book_id: "b1",
      member_id: "m1",
      due_on: ~D[2026-11-17],
      lent_at: "2026-11-03T10:00:00Z"
    }

    expect {:ok,
            [
              %BookLent{
                loan_id: "l1",
                book_id: "b1",
                member_id: "m1",
                due_on: ~D[2026-11-17],
                lent_at: "2026-11-03T10:00:00Z"
              }
            ]}
  end

  scenario "A book that was never added can't be lent" do
    decide %LendBook{
      loan_id: "l1",
      book_id: "b9",
      member_id: "m1",
      due_on: ~D[2026-11-17],
      lent_at: "2026-11-03T10:00:00Z"
    }

    expect {:error, :book_not_found}
  end

  scenario "A book already lent can't be lent again" do
    given [
      %BookAdded{book_id: "b1", title: "The Hobbit", author: "J. R. R. Tolkien"},
      %BookLent{
        loan_id: "l1",
        book_id: "b1",
        member_id: "m1",
        due_on: ~D[2026-11-17],
        lent_at: "2026-11-03T10:00:00Z"
      }
    ]

    decide %LendBook{
      loan_id: "l2",
      book_id: "b1",
      member_id: "m2",
      due_on: ~D[2026-11-18],
      lent_at: "2026-11-04T09:00:00Z"
    }

    expect {:error, :book_already_lent}
  end

  scenario "A returned book can be lent again" do
    given [
      %BookAdded{book_id: "b1", title: "The Hobbit", author: "J. R. R. Tolkien"},
      %BookLent{
        loan_id: "l1",
        book_id: "b1",
        member_id: "m1",
        due_on: ~D[2026-11-17],
        lent_at: "2026-11-03T10:00:00Z"
      },
      %{
        type: "BookReturned",
        data: %{
          loan_id: "l1",
          book_id: "b1",
          member_id: "m1",
          returned_at: "2026-11-10T17:30:00Z"
        },
        tags: ["loan:l1", "book:b1", "member:m1"]
      }
    ]

    decide %LendBook{
      loan_id: "l2",
      book_id: "b1",
      member_id: "m2",
      due_on: ~D[2026-11-25],
      lent_at: "2026-11-11T09:00:00Z"
    }

    expect {:ok,
            [
              %BookLent{
                loan_id: "l2",
                book_id: "b1",
                member_id: "m2",
                due_on: ~D[2026-11-25],
                lent_at: "2026-11-11T09:00:00Z"
              }
            ]}
  end

  scenario "A member holding 2 books can't borrow a third" do
    given [
      %BookAdded{book_id: "b3", title: "Dune", author: "Frank Herbert"},
      %BookLent{
        loan_id: "l1",
        book_id: "b1",
        member_id: "m1",
        due_on: ~D[2026-11-17],
        lent_at: "2026-11-03T10:00:00Z"
      },
      %BookLent{
        loan_id: "l2",
        book_id: "b2",
        member_id: "m1",
        due_on: ~D[2026-11-18],
        lent_at: "2026-11-04T10:00:00Z"
      }
    ]

    decide %LendBook{
      loan_id: "l3",
      book_id: "b3",
      member_id: "m1",
      due_on: ~D[2026-11-19],
      lent_at: "2026-11-05T10:00:00Z"
    }

    expect {:error, :member_holds_two_books}
  end

  scenario "A member who returned one of 2 books can borrow another" do
    given [
      %BookAdded{book_id: "b3", title: "Dune", author: "Frank Herbert"},
      %BookLent{
        loan_id: "l1",
        book_id: "b1",
        member_id: "m1",
        due_on: ~D[2026-11-17],
        lent_at: "2026-11-03T10:00:00Z"
      },
      %BookLent{
        loan_id: "l2",
        book_id: "b2",
        member_id: "m1",
        due_on: ~D[2026-11-18],
        lent_at: "2026-11-04T10:00:00Z"
      },
      %{
        type: "BookReturned",
        data: %{
          loan_id: "l1",
          book_id: "b1",
          member_id: "m1",
          returned_at: "2026-11-05T09:00:00Z"
        },
        tags: ["loan:l1", "book:b1", "member:m1"]
      }
    ]

    decide %LendBook{
      loan_id: "l3",
      book_id: "b3",
      member_id: "m1",
      due_on: ~D[2026-11-19],
      lent_at: "2026-11-05T10:00:00Z"
    }

    expect {:ok,
            [
              %BookLent{
                loan_id: "l3",
                book_id: "b3",
                member_id: "m1",
                due_on: ~D[2026-11-19],
                lent_at: "2026-11-05T10:00:00Z"
              }
            ]}
  end
end
