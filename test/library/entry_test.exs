defmodule Library.EntryTest do
  # The screens' way in: `Library.Model` checks the actor, fills what the
  # server owns and stamps who did it. The decisions are in the scenarios.
  use ExUnit.Case, async: false

  @moduletag :extra

  @desk %{librarian: "desk"}

  test "a librarian adds and lends a book; the ids and times are the server's" do
    {:ok, [added]} =
      Library.Model.execute(
        "Add book",
        %{"book_id" => "forged", "title" => "Momo", "author" => "Michael Ende"},
        @desk
      )

    refute added.book_id == "forged"

    {:ok, [lent]} =
      Library.Model.execute(
        "Lend book",
        %{
          "book_id" => added.book_id,
          "member_id" => "M-1",
          "due_on" => Date.utc_today() |> Date.add(14) |> Date.to_iso8601(),
          "loan_id" => "forged"
        },
        @desk
      )

    refute lent.loan_id == "forged"

    [stored] =
      Datumo.Store.read(
        Library.Application.fact_db(),
        Datumo.Query.types(["BookLent"]) |> Datumo.Query.tags(["book:#{added.book_id}"])
      )

    assert %{"actor" => %{"librarian" => "desk"}, "slice" => "Lend book"} =
             stored["event_metadata"]

    assert [%{book_id: book}] =
             Library.Model.read("Member's loans", "M-1", @desk)
             |> Enum.filter(&(&1.book_id == added.book_id))

    assert book == added.book_id
  end

  test "without a librarian, nothing is read or written" do
    assert Library.Model.execute("Add book", %{"title" => "T", "author" => "A"}, %{}) ==
             {:error, :forbidden}

    assert Library.Model.read("Catalogue", nil, nil) == {:error, :forbidden}
  end

  test "the automation's to-do view isn't open to the screens" do
    log =
      ExUnit.CaptureLog.capture_log(fn ->
        assert Library.Model.read("Overdue loans to remind", Date.utc_today(), @desk) ==
                 {:error, :forbidden}
      end)

    assert log =~ "declares no `access`"
  end
end
