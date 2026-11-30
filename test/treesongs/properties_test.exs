defmodule Treesongs.PropertiesTest do
  use Treesongs.DataCase, async: true
  import Treesongs.PropertiesFixtures
  alias Treesongs.Accounts.Scope
  alias Treesongs.Properties

  setup :seed_plots

  defp numbers(filters),
    do: Properties.list_plots() |> Properties.filter_plots(filters) |> Enum.map(& &1.plot_number)

  test "filters combine" do
    assert numbers(%{"collection" => "estate_acre", "feature" => "city_view"}) == [21, 22, 55, 56]
    assert length(numbers(%{"size" => "full"})) == 8
    assert numbers(%{"status" => "reserved"}) == [13, 14, 21, 25, 48]
    assert numbers(%{"min_price" => "70"}) == [19, 20, 21, 22]
    assert numbers(%{"max_price" => "17.5"}) == [33, 45]
    assert numbers(%{"q" => "23"}) == [23]
  end

  test "unrecognised filter values are ignored" do
    assert length(numbers(%{"status" => "nope", "min_price" => "abc", "max_price" => "1e300"})) ==
             57
  end

  test "price filters do not reveal hidden prices" do
    set_plot(23, %{status: :development})
    refute 23 in numbers(%{"min_price" => "1"})
    assert Properties.public_price(plot(23)) == nil
  end

  test "updates validate price, status and collection" do
    scope = admin_scope()

    for attrs <- [%{price_kes: 0}, %{price_kes: nil}, %{status: "nope"}, %{collection: nil}] do
      assert {:error, %Ecto.Changeset{}} = Properties.update_plot(scope, plot(23), attrs)
    end

    assert {:ok, %{price_kes: nil}} =
             Properties.update_plot(scope, plot(23), %{price_kes: nil, status: :development})
  end

  test "features can be cleared" do
    assert set_plot(23, %{"features" => [""]}).features == []
  end

  test "only admins may update plots" do
    scope = Scope.for_user(Treesongs.AccountsFixtures.user_fixture())
    assert {:error, :unauthorized} = Properties.update_plot(scope, plot(23), %{status: :sold})
  end

  test "updates are broadcast and counted" do
    Properties.subscribe()
    set_plot(23, %{status: :booked})
    assert_receive {:plot_updated, %{plot_number: 23, status: :booked}}

    assert Properties.status_counts(Properties.list_plots()) ==
             %{available: 40, booked: 2, reserved: 5, sold: 1, development: 9}
  end
end
