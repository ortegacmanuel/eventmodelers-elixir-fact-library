defmodule Library.Slices.MemberSLoans.Context do
  alias Library.Slices.MemberSLoans.ReadModel

  def read(member_id),
    do: Datumo.StateView.read(Library.Application.fact_db(), ReadModel, member_id)
end
