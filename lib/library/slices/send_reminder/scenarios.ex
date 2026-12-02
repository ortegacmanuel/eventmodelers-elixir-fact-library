defmodule Library.Slices.SendReminder.Scenarios do
  use Datumo.Model.Scenarios, slice: "Send reminder"

  alias Library.Slices.LendBook.BookLent
  alias Library.Slices.ReturnBook.BookReturned
  alias Library.Slices.SendReminder.ReminderSent
  alias Library.Slices.SendReminder.SendReminder

  scenario "An overdue loan gets its reminder" do
    given [
      %BookLent{
        loan_id: "l3",
        book_id: "b3",
        member_id: "m2",
        due_on: ~D[2026-11-18],
        lent_at: "2026-11-04T09:15:00Z"
      }
    ]

    decide %SendReminder{
      loan_id: "l3",
      book_id: "b3",
      member_id: "m2",
      sent_at: ~U[2026-11-19T08:00:00Z]
    }

    expect {:ok,
            [
              %ReminderSent{
                loan_id: "l3",
                book_id: "b3",
                member_id: "m2",
                sent_at: ~U[2026-11-19T08:00:00Z]
              }
            ]}
  end

  scenario "A loan gets only one reminder" do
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

    decide %SendReminder{
      loan_id: "l3",
      book_id: "b3",
      member_id: "m2",
      sent_at: ~U[2026-11-19T08:00:05Z]
    }

    expect {:error, :already_reminded}
  end

  scenario "A loan returned before the reminder gets none" do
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

    decide %SendReminder{
      loan_id: "l3",
      book_id: "b3",
      member_id: "m2",
      sent_at: ~U[2026-11-19T08:00:00Z]
    }

    expect {:error, :loan_closed}
  end
end
