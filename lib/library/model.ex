defmodule Library.Model do
  @moduledoc """
  The event model, generated from the board by `mix datumo.gen.model`.
  Don't edit it by hand: change the board or the slice's code and
  regenerate. Checked when it compiles (`Datumo.Model`); `mix
  datumo.validate` compares it with the board.
  """
  use Datumo.Model, name: "Lending library"

  alias Library.Slices

  chapter "Lending library" do
    state_change "Add book" do
      command Slices.AddBook.AddBook
      decider Slices.AddBook.Decider
      produces [Slices.AddBook.BookAdded]
    end

    state_view "Catalogue" do
      read_model Slices.Catalogue.ReadModel

      reads [
        Slices.AddBook.BookAdded,
        Slices.LendBook.BookLent,
        Slices.ReturnBook.BookReturned,
        Slices.CorrectBookTitle.BookTitleCorrected
      ]
    end

    state_change "Correct book title" do
      command Slices.CorrectBookTitle.CorrectBookTitle
      decider Slices.CorrectBookTitle.Decider
      produces [Slices.CorrectBookTitle.BookTitleCorrected]
    end

    state_change "Lend book" do
      command Slices.LendBook.LendBook
      decider Slices.LendBook.Decider
      produces [Slices.LendBook.BookLent]
    end

    state_view "Member's loans" do
      read_model Slices.MemberSLoans.ReadModel

      reads [
        Slices.AddBook.BookAdded,
        Slices.LendBook.BookLent,
        Slices.ReturnBook.BookReturned,
        Slices.CorrectBookTitle.BookTitleCorrected
      ]
    end

    state_view "Overdue loans to remind" do
      read_model Slices.OverdueLoansToRemind.ReadModel

      reads [
        Slices.LendBook.BookLent,
        Slices.ReturnBook.BookReturned,
        Slices.SendReminder.ReminderSent
      ]
    end

    state_change "Return book" do
      command Slices.ReturnBook.ReturnBook
      decider Slices.ReturnBook.Decider
      produces [Slices.ReturnBook.BookReturned]
    end

    automation "Send reminder" do
      processor Slices.SendReminder.Processor, name: "Reminder sender"
      todo "Overdue loans to remind"
      command Slices.SendReminder.SendReminder
      decider Slices.SendReminder.Decider
      produces [Slices.SendReminder.ReminderSent]
    end
  end
end
