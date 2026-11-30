defmodule Treesongs.Repo.Migrations.CreatePlots do
  use Ecto.Migration

  def change do
    create table(:plots) do
      add :plot_number, :integer, null: false
      add :size_sqm, :integer, null: false
      add :acres, :decimal, precision: 6, scale: 2, null: false
      add :collection, :string, null: false
      add :status, :string, null: false, default: "available"
      add :price_kes, :bigint
      add :features, {:array, :string}, null: false, default: []
      add :public_note, :text
      add :map_shape, :map

      timestamps(type: :utc_datetime)
    end

    create unique_index(:plots, [:plot_number])
    create constraint(:plots, :plot_number_in_range, check: "plot_number BETWEEN 1 AND 57")
    create constraint(:plots, :size_positive, check: "size_sqm > 0")
    create constraint(:plots, :acres_positive, check: "acres > 0")
    create constraint(:plots, :price_positive, check: "price_kes > 0")

    create constraint(:plots, :collection_allowed,
             check: "collection IN ('signature', 'premier', 'select', 'estate_acre', 'bungalow')"
           )

    create constraint(:plots, :status_allowed,
             check: "status IN ('available', 'booked', 'reserved', 'sold', 'development')"
           )
  end
end
