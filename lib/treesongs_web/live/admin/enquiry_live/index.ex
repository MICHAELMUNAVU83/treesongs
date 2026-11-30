defmodule TreesongsWeb.Admin.EnquiryLive.Index do
  use TreesongsWeb, :live_view

  alias Treesongs.Sales
  alias Treesongs.Sales.Enquiry

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket |> assign(page_title: "Enquiries") |> load(%{})}
  end

  defp load(socket, filters) do
    socket
    |> assign(:filter_form, to_form(filters, as: :filters))
    |> stream(:enquiries, Sales.list_enquiries(socket.assigns.current_scope, filters),
      reset: true
    )
  end

  @impl true
  def handle_event("filter", params, socket),
    do: {:noreply, load(socket, Map.get(params, "filters", %{}))}

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} active={:enquiries}>
      <.header>
        Enquiries
        <:subtitle>Newest first.</:subtitle>
      </.header>
      <.form for={@filter_form} id="enquiry-filters" phx-change="filter" class="max-w-xs">
        <.input
          field={@filter_form[:state]}
          type="select"
          label="State"
          prompt="Any"
          options={Enum.map(Enquiry.states(), &{Phoenix.Naming.humanize(&1), &1})}
        />
      </.form>
      <div
        id="enquiries"
        phx-update="stream"
        class="divide-y divide-line rounded-lg border border-line bg-white"
      >
        <p id="enquiries-empty" class="hidden p-6 text-muted only:block">
          No enquiries here yet. They appear when a visitor sends one from a plot.
        </p>
        <.link
          :for={{id, enquiry} <- @streams.enquiries}
          id={id}
          navigate={~p"/admin/enquiries/#{enquiry}"}
          class="grid grid-cols-2 gap-x-4 gap-y-1 px-5 py-4 text-sm transition hover:bg-forest-50 md:grid-cols-[6rem_1fr_7rem_9rem_11rem]"
        >
          <span class="font-semibold">Plot {enquiry.plot.plot_number}</span>
          <span class="min-w-0 truncate">{enquiry.name}</span>
          <span>{Phoenix.Naming.humanize(enquiry.state)}</span>
          <span class={[
            if(enquiry.email_delivery_state == :failed, do: "text-danger", else: "text-muted")
          ]}>
            Email {enquiry.email_delivery_state}
          </span>
          <span class="text-muted">
            {Calendar.strftime(enquiry.inserted_at, "%d %b %Y, %H:%M")} UTC
          </span>
        </.link>
      </div>
    </Layouts.app>
    """
  end
end
