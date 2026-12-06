defmodule Library.Model do
  @moduledoc """
  The event model: every slice, its parts and its scenarios. Written slice by
  slice as the board's slices are built, and checked when it compiles
  (`Datumo.Model`). `mix datumo.validate` compares it with the board,
  translated by the build kit (`.build-kit/model.json`).

  It is also the entry point: the screens call `execute/3` and `read/3` with
  the actor (`Library.Identity`). Each slice's `access` comes from the lane
  its screen sits in on the board (`.build-kit/access.json`); "Overdue loans
  to remind" has no screen, so only its automation reads it.
  """
  use Datumo.Model,
    name: "Lending library",
    store: {Library.Application, :fact_db, []},
    identity: Library.Identity

  alias Library.Slices

  chapter "Lending library" do
    state_change "Add book" do
      command Slices.AddBook.AddBook
      decider Slices.AddBook.Decider
      produces [Slices.AddBook.BookAdded]
      scenarios Slices.AddBook.Scenarios
      access(:librarian)
    end

    state_view "Catalogue" do
      read_model Slices.Catalogue.ReadModel

      reads [
        Slices.AddBook.BookAdded,
        Slices.LendBook.BookLent,
        Slices.ReturnBook.BookReturned,
        Slices.CorrectBookTitle.BookTitleCorrected
      ]

      scenarios Slices.Catalogue.Scenarios
      access(:librarian)
    end

    state_change "Correct book title" do
      command Slices.CorrectBookTitle.CorrectBookTitle
      decider Slices.CorrectBookTitle.Decider
      produces [Slices.CorrectBookTitle.BookTitleCorrected]
      scenarios Slices.CorrectBookTitle.Scenarios
      access(:librarian)
    end

    state_change "Lend book" do
      command Slices.LendBook.LendBook
      decider Slices.LendBook.Decider
      produces [Slices.LendBook.BookLent]
      scenarios Slices.LendBook.Scenarios
      access(:librarian)
    end

    state_view "Member's loans" do
      read_model Slices.MemberSLoans.ReadModel

      reads [
        Slices.AddBook.BookAdded,
        Slices.LendBook.BookLent,
        Slices.ReturnBook.BookReturned,
        Slices.CorrectBookTitle.BookTitleCorrected
      ]

      scenarios Slices.MemberSLoans.Scenarios
      access(:librarian)
    end

    state_view "Overdue loans to remind" do
      read_model Slices.OverdueLoansToRemind.ReadModel

      reads [
        Slices.LendBook.BookLent,
        Slices.ReturnBook.BookReturned,
        Slices.SendReminder.ReminderSent
      ]

      scenarios Slices.OverdueLoansToRemind.Scenarios
    end

    state_change "Return book" do
      command Slices.ReturnBook.ReturnBook
      decider Slices.ReturnBook.Decider
      produces [Slices.ReturnBook.BookReturned]
      scenarios Slices.ReturnBook.Scenarios
      access(:librarian)
    end

    automation "Send reminder" do
      processor Slices.SendReminder.Processor, name: "Reminder sender"
      todo "Overdue loans to remind"
      command Slices.SendReminder.SendReminder
      decider Slices.SendReminder.Decider
      produces [Slices.SendReminder.ReminderSent]
      scenarios Slices.SendReminder.Scenarios
    end
  end
end
