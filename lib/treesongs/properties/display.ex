defmodule Treesongs.Properties.Display do
  @moduledoc "Human-readable labels and number formatting for plots."

  def price(nil), do: "Enquire for pricing"
  def price(amount), do: "KES " <> number(amount)

  def compact_price(nil), do: "Enquire"

  def compact_price(amount) do
    millions = :erlang.float_to_binary(amount / 1_000_000, [{:decimals, 2}, :compact])
    "KES #{String.replace_suffix(millions, ".0", "")}M"
  end

  def price_per_sqm(nil, _size), do: nil
  def price_per_sqm(amount, size), do: "KES #{number(round(amount / size))} per sqm"

  def number(integer) do
    integer
    |> Integer.to_string()
    |> String.reverse()
    |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
    |> String.reverse()
  end

  def acres(decimal), do: "#{Decimal.round(decimal, 2)} acres"

  def status_label(:available), do: "Available"
  def status_label(:booked), do: "Booked"
  def status_label(:reserved), do: "Reserved"
  def status_label(:sold), do: "Sold"
  def status_label(:development), do: "To be developed"

  def collection_label(:signature), do: "Signature"
  def collection_label(:premier), do: "Premier"
  def collection_label(:select), do: "Select"
  def collection_label(:estate_acre), do: "Estate Acre"
  def collection_label(:bungalow), do: "Bungalow House"

  def feature_label(:city_view), do: "City view"
  def feature_label(:privacy), do: "Privacy"
  def feature_label(:tea_farms), do: "Tea farms"
  def feature_label(:water_feature), do: "Water feature"
  def feature_label(:green_corridor), do: "Green corridor"
  def feature_label(:quiet_inner_road), do: "Quiet inner-road position"

  def options(values, label_fun), do: Enum.map(values, &{label_fun.(&1), &1})
end
