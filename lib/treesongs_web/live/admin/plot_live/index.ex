defmodule TreesongsWeb.Admin.PlotLive.Index do
  use TreesongsWeb, :live_view

  import TreesongsWeb.PropertyComponents

  alias Treesongs.Properties
  alias Treesongs.Properties.{Display, Plot}

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: Properties.subscribe()

    {:ok, socket |> assign(page_title: "Inventory", filters: %{}) |> load()}
  end

  defp load(socket) do
    plots = Properties.list_plots()
    filters = socket.assigns.filters

    socket
    |> assign(total: length(plots), counts: Properties.status_counts(plots))
    |> assign(:filter_form, to_form(filters, as: :filters))
    |> stream(:plots, Properties.filter_plots(plots, filters),
      reset: true,
      dom_id: &"admin-plot-#{&1.plot_number}"
    )
  end

  @impl true
  def handle_event("filter", params, socket) do
    {:noreply, socket |> assign(:filters, Map.get(params, "filters", %{})) |> load()}
  end

  @impl true
  def handle_info({:plot_updated, _plot}, socket), do: {:noreply, load(socket)}

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} active={:plots}>
      <.header>
        Inventory
        <:subtitle>Changes appear on the public site immediately.</:subtitle>
      </.header>
      <dl
        id="inventory-summary"
        class="my-6 grid grid-cols-3 gap-4 rounded-lg border border-line bg-white p-5 sm:grid-cols-6"
      >
        <div>
          <dt class="text-sm text-muted">Total</dt>
          <dd id="count-total" class="text-2xl">{@total}</dd>
        </div>
        <div :for={status <- Plot.statuses()}>
          <dt class="text-sm text-muted">{Display.status_label(status)}</dt>
          <dd id={"count-#{status}"} class="text-2xl">{@counts[status]}</dd>
        </div>
      </dl>
      <.form
        for={@filter_form}
        id="admin-plot-filters"
        phx-change="filter"
        phx-submit="filter"
        class="grid gap-x-4 sm:grid-cols-3"
      >
        <.input
          field={@filter_form[:q]}
          type="search"
          label="Plot number"
          inputmode="numeric"
          phx-debounce="200"
        />
        <.input
          field={@filter_form[:status]}
          type="select"
          label="Status"
          prompt="Any"
          options={Display.options(Plot.statuses(), &Display.status_label/1)}
        />
        <.input
          field={@filter_form[:collection]}
          type="select"
          label="Collection"
          prompt="Any"
          options={Display.options(Plot.collections(), &Display.collection_label/1)}
        />
      </.form>
      <div
        id="admin-plots"
        phx-update="stream"
        class="divide-y divide-line rounded-lg border border-line bg-white"
      >
        <p id="admin-plots-empty" class="hidden p-6 text-muted only:block">
          No plots match these filters.
        </p>
        <.link
          :for={{id, plot} <- @streams.plots}
          id={id}
          navigate={~p"/admin/plots/#{plot}/edit"}
          class="grid grid-cols-2 items-center gap-x-4 gap-y-1 px-5 py-3.5 text-sm transition hover:bg-forest-50 md:grid-cols-[6rem_9rem_1fr_9rem_10rem_3rem]"
        >
          <span class="font-semibold">Plot {plot.plot_number}</span>
          <span class="justify-self-end md:justify-self-start">
            <.status_badge status={plot.status} />
          </span>
          <span class="text-muted">{Display.collection_label(plot.collection)}</span>
          <span class="justify-self-end text-muted md:justify-self-start">
            {Display.number(plot.size_sqm)} sqm
          </span>
          <span class="font-medium">
            {if(plot.price_kes, do: Display.price(plot.price_kes), else: "No price")}
          </span>
          <span class="justify-self-end text-forest-700 underline">Edit</span>
        </.link>
      </div>
    </Layouts.app>
    """
  end
end
