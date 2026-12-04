defmodule Library.Slices.SendReminder.ProcessorTest do
  # The automation as Datumo runs it: one pass over the overdue loans, each
  # reminded once. The decision itself is in the slice's scenarios.
  use ExUnit.Case, async: false

  @moduletag :extra

  test "an overdue loan gets its reminder, once" do
    db = Library.Application.fact_db()
    loan = "l#{System.unique_integer([:positive])}"

    {:ok, _} =
      Datumo.Store.append(
        db,
        [
          Datumo.Event.to_event(%Library.Slices.LendBook.BookLent{
            loan_id: loan,
            book_id: "b1",
            member_id: "m1",
            due_on: Date.add(Date.utc_today(), -1),
            lent_at: DateTime.utc_now()
          })
        ],
        {:none, 0}
      )

    [automation] = Datumo.App.automations(Library.Model)

    assert {loan, :ok} in Datumo.Processor.run_once(automation, db)
    refute Enum.any?(Datumo.Processor.run_once(automation, db), &match?({^loan, _}, &1))
  end
end
