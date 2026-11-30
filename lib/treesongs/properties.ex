defmodule Treesongs.Properties do
  @moduledoc "Plots, public filtering, inventory summaries and admin updates."

  import Ecto.Query

  alias Treesongs.Accounts.Scope
  alias Treesongs.Properties.{Catalogue, Plot}
  alias Treesongs.Repo

  @topic "plots"

  def subscribe, do: Phoenix.PubSub.subscribe(Treesongs.PubSub, @topic)

  def list_plots, do: Repo.all(from p in Plot, order_by: p.plot_number)

  def get_plot!(id), do: Repo.get!(Plot, id)

  def get_plot_by_number(number), do: Repo.get_by(Plot, plot_number: number)

  def change_plot(%Plot{} = plot, attrs \\ %{}), do: Plot.changeset(plot, attrs)

  @doc "Updates a plot on behalf of an admin and notifies open pages."
  def update_plot(%Scope{} = scope, %Plot{} = plot, attrs) do
    if Scope.admin?(scope) do
      with {:ok, plot} <- plot |> Plot.changeset(attrs) |> Repo.update() do
        Phoenix.PubSub.broadcast(Treesongs.PubSub, @topic, {:plot_updated, plot})
        {:ok, plot}
      end
    else
      {:error, :unauthorized}
    end
  end

  @doc """
  Filters plots by the string-keyed `status`, `collection`, `size`, `feature`,
  `min_price`, `max_price` (in millions of KES) and `q` (plot number).

  Blank and unrecognised values are ignored. Price filters only consider prices
  the public may see, so a hidden price cannot be discovered by filtering.
  """
  def filter_plots(plots, filters) do
    Enum.filter(plots, fn plot ->
      matches?(filters["status"], Plot.statuses(), &(plot.status == &1)) and
        matches?(filters["collection"], Plot.collections(), &(plot.collection == &1)) and
        matches?(filters["feature"], Plot.features(), &(&1 in plot.features)) and
        size_matches?(filters["size"], plot) and
        price_matches?(filters["min_price"], plot, &>=/2) and
        price_matches?(filters["max_price"], plot, &<=/2) and
        number_matches?(filters["q"], plot)
    end)
  end

  defp matches?(value, allowed, fun) do
    case Enum.find(allowed, &(Atom.to_string(&1) == value)) do
      nil -> true
      atom -> fun.(atom)
    end
  end

  defp size_matches?("half", plot), do: plot.size_sqm < 3000
  defp size_matches?("full", plot), do: plot.size_sqm >= 3000
  defp size_matches?(_size, _plot), do: true

  defp price_matches?(value, plot, compare) when is_binary(value) do
    case Float.parse(value) do
      {millions, ""} when millions >= 0 and millions < 1.0e6 ->
        price = public_price(plot)
        price != nil and compare.(price, millions * 1_000_000)

      _ ->
        true
    end
  end

  defp price_matches?(_value, _plot, _compare), do: true

  defp number_matches?(value, plot) when is_binary(value) do
    case Integer.parse(String.trim(value)) do
      {number, ""} -> plot.plot_number == number
      _ -> true
    end
  end

  defp number_matches?(_value, _plot), do: true

  @doc "The price visitors may see, or nil when it is absent or withheld."
  def public_price(%Plot{status: :development}), do: nil

  def public_price(%Plot{status: :sold} = plot) do
    if Application.get_env(:treesongs, :show_sold_prices, true), do: plot.price_kes
  end

  def public_price(%Plot{} = plot), do: plot.price_kes

  @doc "Counts plots per status, including statuses with no plots."
  def status_counts(plots) do
    counts = Enum.frequencies_by(plots, & &1.status)
    Map.new(Plot.statuses(), &{&1, Map.get(counts, &1, 0)})
  end

  @doc """
  Loads the catalogue. Safe to rerun: existing plots get refreshed physical
  facts, while admin-managed price, status, collection, features and note stay.
  """
  def seed_catalogue! do
    Repo.transact(fn ->
      for attrs <- Catalogue.plots() do
        %Plot{}
        |> Plot.catalogue_changeset(attrs)
        |> Repo.insert!(
          on_conflict: {:replace, [:size_sqm, :acres, :map_shape, :updated_at]},
          conflict_target: :plot_number
        )
      end

      {:ok, :seeded}
    end)
  end
end
