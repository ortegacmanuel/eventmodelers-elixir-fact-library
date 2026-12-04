defmodule Library.Slices.SendReminder.Processor do
  # Datumo runs it (`Datumo.App`): it wakes when a loan is lent, returned or
  # reminded, and once a minute, since a loan becomes overdue with time alone.
  # 1 in flight: neither the board nor the mailer states a limit (the mailer
  # is a fake that only logs).
  use Datumo.Processor, max_in_flight: 1, sweep: :timer.minutes(1)

  require Logger

  alias Library.Slices.SendReminder.SendReminder

  # "Overdue" is relative to today: the to-do view takes the date.
  @impl true
  def todo_args, do: Date.utc_today()

  @impl true
  def key(loan), do: loan.loan_id

  # The mail first; a failure returns before the command, so the loan stays in
  # the to-do view for the next sweep.
  @impl true
  def work(loan) do
    with :ok <- send_mail(loan) do
      SendReminder.new(
        Map.take(loan, [:loan_id, :book_id, :member_id]),
        %{sent_at: DateTime.utc_now() |> DateTime.truncate(:second)}
      )
    end
  end

  # The external system: a fake mailer that only logs, so the example runs
  # without credentials. A real one goes here.
  defp send_mail(loan) do
    Logger.info(
      "Reminder sent: member #{loan.member_id}, book #{loan.book_id}, loan #{loan.loan_id}"
    )
  end
end
