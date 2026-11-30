defmodule Treesongs.CatalogueTest do
  use Treesongs.DataCase, async: true
  import Treesongs.PropertiesFixtures
  alias Treesongs.Properties
  alias Treesongs.Properties.Catalogue

  test "covers plots 1 to 57 exactly once" do
    assert Enum.map(Catalogue.plots(), & &1.plot_number) == Enum.to_list(1..57)
  end

  test "collection and size totals match the catalogue" do
    assert Enum.frequencies_by(Catalogue.plots(), & &1.collection) ==
             %{signature: 13, premier: 11, select: 17, estate_acre: 7, bungalow: 9}

    assert Enum.frequencies_by(Catalogue.plots(), &(&1.size_sqm >= 3000)) ==
             %{true: 8, false: 49}
  end

  test "prices fall within each collection's advertised range" do
    ranges = %{
      signature: 30_000_000..35_000_000,
      premier: 22_000_000..25_000_000,
      select: 17_500_000..20_000_000,
      estate_acre: 66_000_000..70_000_000
    }

    for plot <- Catalogue.plots() do
      assert plot.size_sqm > 0
      assert Decimal.positive?(plot.acres)
      assert plot.map_shape["points"]

      if plot.plot_number in 1..9 do
        assert plot.price_kes == nil
      else
        assert plot.price_kes in ranges[plot.collection]
      end
    end
  end

  test "initial statuses match the colour-coded master plan" do
    statuses = Enum.group_by(Catalogue.plots(), & &1.status, & &1.plot_number)

    assert Map.delete(statuses, :available) == %{
             reserved: [13, 14, 21, 25, 48],
             development: [1, 2, 3, 4, 5, 6, 7, 8, 10],
             booked: [37],
             sold: [43]
           }

    assert length(statuses.available) == 41
  end

  test "reseeding neither duplicates plots nor overwrites admin edits" do
    seed_plots()
    set_plot(23, %{status: :sold, price_kes: 36_000_000})
    seed_plots()

    assert length(Properties.list_plots()) == 57
    assert %{status: :sold, price_kes: 36_000_000} = plot(23)
  end
end
