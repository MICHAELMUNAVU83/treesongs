defmodule TreesongsWeb.Admin.PlotLive.Form do
  use TreesongsWeb, :live_view

  alias Treesongs.Properties
  alias Treesongs.Properties.{Display, Plot}

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    plot = Properties.get_plot!(id)

    {:ok,
     socket
     |> assign(plot: plot, page_title: "Edit plot #{plot.plot_number}")
     |> assign(:form, to_form(Properties.change_plot(plot)))}
  end

  @impl true
  def handle_event("validate", %{"plot" => params}, socket) do
    changeset = Properties.change_plot(socket.assigns.plot, params)
    {:noreply, assign(socket, :form, to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"plot" => params}, socket) do
    case Properties.update_plot(socket.assigns.current_scope, socket.assigns.plot, params) do
      {:ok, plot} ->
        {:noreply,
         socket
         |> put_flash(:info, "Plot #{plot.plot_number} updated.")
         |> push_navigate(to: ~p"/admin/plots")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}

      {:error, :unauthorized} ->
        {:noreply, push_navigate(socket, to: ~p"/")}
    end
  end

  # Values are strings when they come from params and atoms when from the plot.
  defp feature_selected?(form, feature) do
    Enum.any?(List.wrap(form[:features].value), &(to_string(&1) == Atom.to_string(feature)))
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} active={:plots}>
      <div class="mx-auto max-w-xl">
        <.header>
          Edit plot {@plot.plot_number}
          <:subtitle>
            {Display.number(@plot.size_sqm)} sqm, {Display.acres(@plot.acres)}
          </:subtitle>
        </.header>
        <.form for={@form} id="plot-form" phx-change="validate" phx-submit="save">
          <.input
            field={@form[:status]}
            type="select"
            label="Status"
            options={Display.options(Plot.statuses(), &Display.status_label/1)}
          />
          <.input
            field={@form[:collection]}
            type="select"
            label="Collection"
            options={Display.options(Plot.collections(), &Display.collection_label/1)}
          />
          <.input
            field={@form[:price_kes]}
            type="number"
            min="1"
            step="1"
            label="Price in whole KES (optional for bungalow and development plots)"
          />
          <fieldset class="mb-4">
            <legend class="mb-1.5 text-sm font-medium">Features</legend>
            <input type="hidden" name="plot[features][]" value="" />
            <div class="grid gap-2 sm:grid-cols-2">
              <label :for={feature <- Plot.features()} class="flex items-center gap-2 text-sm">
                <input
                  type="checkbox"
                  id={"plot-feature-#{feature}"}
                  name="plot[features][]"
                  value={feature}
                  checked={feature_selected?(@form, feature)}
                  class="size-4 accent-forest-700"
                />
                {Display.feature_label(feature)}
              </label>
            </div>
          </fieldset>
          <.input
            field={@form[:public_note]}
            type="textarea"
            rows="4"
            maxlength="1000"
            label="Public note (shown to visitors)"
          />
          <div class="mt-6 flex gap-3">
            <.button id="plot-save" variant="primary" phx-disable-with="Saving...">Save plot</.button>
            <.button navigate={~p"/admin/plots"}>Cancel</.button>
          </div>
        </.form>
      </div>
    </Layouts.app>
    """
  end
end
