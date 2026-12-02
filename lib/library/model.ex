defmodule Library.Model do
  @moduledoc """
  The lending library's event model: the board's slices, declared in code and
  checked when this module compiles (`Datumo.Model`). `mix datumo.validate`
  compares it with the board in `.build-kit/.slices`.
  """
  use Datumo.Model, name: "Lending library"

  alias Library.Slices.{
    AddBook,
    Catalogue,
    CorrectBookTitle,
    LendBook,
    MemberSLoans,
    OverdueLoansToRemind,
    ReturnBook,
    SendReminder
  }

  chapter "Lending library" do
    state_change "Add book" do
      command AddBook.AddBook
      decider AddBook.Decider
      produces AddBook.BookAdded
    end

    state_change "Correct book title" do
      command CorrectBookTitle.CorrectBookTitle
      decider CorrectBookTitle.Decider
      produces CorrectBookTitle.BookTitleCorrected
    end

    state_view "Catalogue" do
      read_model Catalogue.ReadModel

      reads [
        AddBook.BookAdded,
        CorrectBookTitle.BookTitleCorrected,
        LendBook.BookLent,
        ReturnBook.BookReturned
      ]
    end

    state_change "Lend book" do
      command LendBook.LendBook
      decider LendBook.Decider
      produces LendBook.BookLent
    end

    state_change "Return book" do
      command ReturnBook.ReturnBook
      decider ReturnBook.Decider
      produces ReturnBook.BookReturned
    end

    state_view "Member's loans" do
      read_model MemberSLoans.ReadModel

      reads [
        AddBook.BookAdded,
        CorrectBookTitle.BookTitleCorrected,
        LendBook.BookLent,
        ReturnBook.BookReturned
      ]
    end

    state_view "Overdue loans to remind" do
      read_model OverdueLoansToRemind.ReadModel
      reads [LendBook.BookLent, ReturnBook.BookReturned, SendReminder.ReminderSent]
    end

    automation "Send reminder" do
      processor SendReminder.Processor, name: "Reminder sender"
      todo "Overdue loans to remind"
      command SendReminder.SendReminder
      decider SendReminder.Decider
      produces SendReminder.ReminderSent
    end
  end
end
