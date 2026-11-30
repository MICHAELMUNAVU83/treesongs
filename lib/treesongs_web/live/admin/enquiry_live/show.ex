defmodule TreesongsWeb.Admin.EnquiryLive.Show do
  use TreesongsWeb, :live_view

  import TreesongsWeb.PropertyComponents

  alias Treesongs.Properties.Display
  alias Treesongs.Sales
  alias Treesongs.Sales.Enquiry

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Enquiry")
     |> assign_enquiry(Sales.get_enquiry!(socket.assigns.current_scope, id))}
  end

  defp assign_enquiry(socket, enquiry) do
    assign(socket, enquiry: enquiry, form: to_form(Sales.change_enquiry_state(enquiry)))
  end

  @impl true
  def handle_event("save", %{"enquiry" => params}, socket) do
    %{current_scope: scope, enquiry: enquiry} = socket.assigns

    case Sales.update_enquiry_state(scope, enquiry, params) do
      {:ok, enquiry} ->
        {:noreply, socket |> assign_enquiry(enquiry) |> put_flash(:info, "Enquiry updated.")}

      {:error, changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} active={:enquiries}>
      <div id="enquiry-detail" class="mx-auto max-w-2xl">
        <.link navigate={~p"/admin/enquiries"} class="text-sm text-forest-700 underline">
          All enquiries
        </.link>
        <div class="mt-4">
          <.header>{@enquiry.name}</.header>
        </div>
        <dl class="grid gap-x-6 gap-y-3 rounded-lg border border-line bg-white p-6 sm:grid-cols-[9rem_1fr] [&_dt]:text-muted">
          <dt>Plot</dt>
          <dd class="flex flex-wrap items-center gap-3">
            <.link navigate={~p"/admin/plots/#{@enquiry.plot}/edit"} class="underline">
              Plot {@enquiry.plot.plot_number}
            </.link>
            <.status_badge status={@enquiry.plot.status} />
            {Display.price(@enquiry.plot.price_kes)}
          </dd>
          <dt>Email</dt>
          <dd>
            <a href={"mailto:#{@enquiry.email}"} class="break-all underline">{@enquiry.email}</a>
          </dd>
          <dt>Phone</dt>
          <dd><a href={"tel:#{@enquiry.phone}"} class="underline">{@enquiry.phone}</a></dd>
          <dt>Message</dt>
          <dd class="whitespace-pre-line break-words">{@enquiry.message || "None"}</dd>
          <dt>Received</dt>
          <dd>{Calendar.strftime(@enquiry.inserted_at, "%d %b %Y, %H:%M")} UTC</dd>
          <dt>Source</dt>
          <dd>{@enquiry.source}</dd>
          <dt>Sales email</dt>
          <dd id="delivery-state">{Phoenix.Naming.humanize(@enquiry.email_delivery_state)}</dd>
        </dl>
        <.form for={@form} id="enquiry-state-form" phx-submit="save" class="mt-6 max-w-xs">
          <.input
            field={@form[:state]}
            type="select"
            label="Follow-up state"
            options={Enum.map(Enquiry.states(), &{Phoenix.Naming.humanize(&1), &1})}
          />
          <.button id="enquiry-state-save" variant="primary">Save</.button>
        </.form>
      </div>
    </Layouts.app>
    """
  end
end
