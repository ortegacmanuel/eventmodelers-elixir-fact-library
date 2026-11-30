defmodule Library.Slices.Catalogue.Context do
  alias Library.Slices.Catalogue.ReadModel

  def read, do: Datumo.StateView.read(Library.Application.fact_db(), ReadModel, nil)
end
