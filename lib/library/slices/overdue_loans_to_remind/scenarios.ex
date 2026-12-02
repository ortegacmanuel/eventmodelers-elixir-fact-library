defmodule Library.Slices.OverdueLoansToRemind.Scenarios do
  use Datumo.Model.Scenarios, slice: "Overdue loans to remind"

  alias Library.Slices.LendBook.BookLent
  alias Library.Slices.ReturnBook.BookReturned
  alias Library.Slices.SendReminder.ReminderSent

  scenario "A loan past its due date waits for its reminder" do
    given [
      %BookLent{
        loan_id: "l1",
        book_id: "b1",
        member_id: "m1",
        due_on: ~D[2026-11-19],
        lent_at: "2026-11-03T10:00:00Z"
      },
      %BookLent{
        loan_id: "l3",
        book_id: "b3",
        member_id: "m2",
        due_on: ~D[2026-11-18],
        lent_at: "2026-11-04T09:15:00Z"
      }
    ]

    read ~D[2026-11-19]
    expect [%{book_id: "b3", due_on: ~D[2026-11-18], loan_id: "l3", member_id: "m2"}]
  end

  scenario "A reminded loan leaves the list" do
    given [
      %BookLent{
        loan_id: "l3",
        book_id: "b3",
        member_id: "m2",
        due_on: ~D[2026-11-18],
        lent_at: "2026-11-04T09:15:00Z"
      },
      %ReminderSent{
        loan_id: "l3",
        book_id: "b3",
        member_id: "m2",
        sent_at: "2026-11-19T08:00:00Z"
      }
    ]

    read ~D[2026-11-20]
    expect []
  end

  scenario "A returned loan leaves the list" do
    given [
      %BookLent{
        loan_id: "l3",
        book_id: "b3",
        member_id: "m2",
        due_on: ~D[2026-11-18],
        lent_at: "2026-11-04T09:15:00Z"
      },
      %BookReturned{
        loan_id: "l3",
        book_id: "b3",
        member_id: "m2",
        returned_at: "2026-11-19T07:55:00Z"
      }
    ]

    read ~D[2026-11-20]
    expect []
  end
end
