defmodule Treesongs.Sales.Enquiry do
  @moduledoc "A visitor's purchase enquiry about a plot."
  use Ecto.Schema
  import Ecto.Changeset

  @states [:new, :contacted, :qualified, :closed, :spam]

  schema "enquiries" do
    field :name, :string, redact: true
    field :email, :string, redact: true
    field :phone, :string, redact: true
    field :message, :string, redact: true
    field :state, Ecto.Enum, values: @states, default: :new
    field :source, :string, default: "website"

    field :email_delivery_state, Ecto.Enum,
      values: [:pending, :sent, :failed],
      default: :pending

    belongs_to :plot, Treesongs.Properties.Plot

    timestamps(type: :utc_datetime)
  end

  def states, do: @states

  def changeset(enquiry, attrs) do
    enquiry
    |> cast(attrs, [:name, :email, :phone, :message])
    |> update_change(:name, &squish/1)
    |> update_change(:phone, &squish/1)
    |> update_change(:email, &(&1 && String.trim(&1)))
    |> validate_required([:name, :email, :phone])
    |> validate_length(:name, max: 120)
    |> validate_length(:email, max: 160)
    |> validate_length(:message, max: 2000)
    |> validate_format(:email, ~r/^[^@,;\s]+@[^@,;\s]+\.[^@,;\s]+$/,
      message: "must be a valid email address"
    )
    |> validate_format(:phone, ~r/^\+?[\d\s\-()]{7,24}$/, message: "must be a valid phone number")
    |> foreign_key_constraint(:plot_id)
  end

  def state_changeset(enquiry, attrs) do
    enquiry |> cast(attrs, [:state]) |> validate_required([:state])
  end

  # Collapsing whitespace also removes newlines, which must not reach mail headers.
  defp squish(nil), do: nil
  defp squish(value), do: value |> String.split() |> Enum.join(" ")
end
