defmodule Treesongs.Sales do
  @moduledoc "Purchase enquiries and their follow-up."

  import Ecto.Query
  require Logger

  alias Treesongs.Accounts.Scope
  alias Treesongs.Properties.Plot
  alias Treesongs.Repo
  alias Treesongs.Sales.{Enquiry, Notifier, Throttle}

  def change_enquiry(%Enquiry{} = enquiry, attrs \\ %{}), do: Enquiry.changeset(enquiry, attrs)

  @doc """
  Saves an enquiry, then attempts to notify the sales team.

  The enquiry is committed before any mail is sent, so a delivery failure is
  recorded but never loses the lead. `client` identifies the submitter for
  throttling, and only valid submissions count against the limit.
  """
  def submit_enquiry(%Plot{} = plot, attrs, client, url_fun) do
    # Reload so a page left open cannot act on an outdated status or price.
    plot = Repo.get!(Plot, plot.id)
    changeset = Enquiry.changeset(%Enquiry{plot_id: plot.id}, attrs)

    cond do
      plot.status == :sold -> {:error, :unavailable}
      not changeset.valid? -> {:error, %{changeset | action: :insert}}
      Throttle.check(client) == :error -> {:error, :throttled}
      true -> insert_and_notify(changeset, plot, url_fun)
    end
  end

  defp insert_and_notify(changeset, plot, url_fun) do
    with {:ok, enquiry} <- Repo.transact(fn -> Repo.insert(changeset) end) do
      state = deliver(enquiry, plot, url_fun.(enquiry))
      enquiry |> Ecto.Changeset.change(email_delivery_state: state) |> Repo.update()
    end
  end

  defp deliver(enquiry, plot, url) do
    case Notifier.deliver_new_enquiry(enquiry, plot, url) do
      {:ok, _} -> :sent
      {:error, _reason} -> delivery_failed(enquiry)
    end
  rescue
    _error -> delivery_failed(enquiry)
  catch
    :exit, _reason -> delivery_failed(enquiry)
  end

  # The failure reason is omitted because it can contain the message itself.
  defp delivery_failed(enquiry) do
    Logger.error("Sales notification failed for enquiry #{enquiry.id}")
    :failed
  end

  def list_enquiries(%Scope{user: %{admin: true}}, filters \\ %{}) do
    Enquiry
    |> order_by([e], desc: e.inserted_at, desc: e.id)
    |> filter_state(filters["state"])
    |> preload(:plot)
    |> Repo.all()
  end

  defp filter_state(query, value) do
    case Enum.find(Enquiry.states(), &(Atom.to_string(&1) == value)) do
      nil -> query
      state -> where(query, state: ^state)
    end
  end

  def get_enquiry!(%Scope{user: %{admin: true}}, id) do
    Enquiry |> Repo.get!(id) |> Repo.preload(:plot)
  end

  def change_enquiry_state(%Enquiry{} = enquiry, attrs \\ %{}),
    do: Enquiry.state_changeset(enquiry, attrs)

  def update_enquiry_state(%Scope{user: %{admin: true}}, %Enquiry{} = enquiry, attrs) do
    enquiry |> Enquiry.state_changeset(attrs) |> Repo.update()
  end
end
