defmodule Treesongs.Properties.Plot do
  @moduledoc "A plot of land and its current commercial state."
  use Ecto.Schema
  import Ecto.Changeset

  @collections [:signature, :premier, :select, :estate_acre, :bungalow]
  @statuses [:available, :booked, :reserved, :sold, :development]
  @features [
    :city_view,
    :privacy,
    :tea_farms,
    :water_feature,
    :green_corridor,
    :quiet_inner_road
  ]

  schema "plots" do
    field :plot_number, :integer
    field :size_sqm, :integer
    field :acres, :decimal
    field :collection, Ecto.Enum, values: @collections
    field :status, Ecto.Enum, values: @statuses, default: :available
    field :price_kes, :integer
    field :features, {:array, Ecto.Enum}, values: @features, default: []
    field :public_note, :string
    field :map_shape, :map

    timestamps(type: :utc_datetime)
  end

  def collections, do: @collections
  def statuses, do: @statuses
  def features, do: @features

  @doc "Changeset for the fields an administrator may edit."
  def changeset(plot, attrs) do
    plot
    |> cast(attrs, [:status, :collection, :price_kes, :features, :public_note])
    |> validate_commercial()
  end

  @doc "Changeset for creating a plot from catalogue data."
  def catalogue_changeset(plot, attrs) do
    plot
    |> cast(attrs, [
      :plot_number,
      :size_sqm,
      :acres,
      :collection,
      :status,
      :price_kes,
      :features,
      :map_shape
    ])
    |> validate_required([:plot_number, :size_sqm, :acres])
    |> validate_inclusion(:plot_number, 1..57)
    |> validate_number(:size_sqm, greater_than: 0)
    |> validate_number(:acres, greater_than: 0)
    |> validate_commercial()
    |> unique_constraint(:plot_number)
  end

  defp validate_commercial(changeset) do
    changeset
    |> validate_required([:collection, :status])
    |> validate_number(:price_kes, greater_than: 0, less_than: 100_000_000_000)
    |> validate_length(:public_note, max: 1000)
    |> validate_price_present()
    |> check_constraint(:price_kes, name: :price_positive, message: "must be greater than 0")
  end

  defp validate_price_present(changeset) do
    if get_field(changeset, :collection) == :bungalow or
         get_field(changeset, :status) == :development do
      changeset
    else
      validate_required(changeset, [:price_kes], message: "is required for this plot")
    end
  end
end
