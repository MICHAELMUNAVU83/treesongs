defmodule TreesongsWeb.PropertyLive.Index do
  use TreesongsWeb, :live_view

  import TreesongsWeb.EstateMap
  import TreesongsWeb.PropertyComponents

  alias Treesongs.{Properties, Sales}
  alias Treesongs.Properties.{Display, Plot}
  alias Treesongs.Sales.Enquiry

  @filters ~w(status collection size feature min_price max_price)

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: Properties.subscribe()

    {:ok,
     socket
     |> assign(:client, client_id(socket))
     |> assign(plots: Properties.list_plots(), filters: nil, plot: nil)
     |> assign(enquiring: false, enquiry_sent: false, form: nil)}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    filters =
      for key <- @filters, value = params[key], is_binary(value), value != "", into: %{} do
        {key, value}
      end

    socket =
      if filters == socket.assigns.filters do
        socket
      else
        socket
        |> assign(filters: filters, filter_form: to_form(filters, as: :filters))
        |> refresh_results()
      end

    {:noreply, socket |> select_plot(params["plot"]) |> assign_seo()}
  end

  defp select_plot(socket, number) do
    plot = Enum.find(socket.assigns.plots, &(to_string(&1.plot_number) == number))

    if plot && socket.assigns.plot && plot.id == socket.assigns.plot.id do
      socket
    else
      assign(socket,
        plot: plot,
        page_title: page_title(plot),
        enquiring: false,
        enquiry_sent: false,
        form: nil
      )
    end
  end

  defp refresh_results(socket) do
    %{plots: plots, filters: filters} = socket.assigns
    results = Properties.filter_plots(plots, filters)

    socket
    |> assign(:visible, MapSet.new(results, & &1.plot_number))
    |> assign(:result_count, length(results))
    |> assign(:from_price, from_price(plots))
    |> assign(:counts, Properties.status_counts(plots))
    |> stream(:results, results, reset: true, dom_id: &"plot-card-#{&1.plot_number}")
  end

  @impl true
  def handle_event("filter", params, socket) do
    filters =
      for {key, value} <- Map.get(params, "filters", %{}),
          key in @filters,
          is_binary(value),
          value != "",
          into: %{},
          do: {key, value}

    {:noreply, push_patch(socket, to: home_path(filters), replace: true)}
  end

  def handle_event("start_enquiry", _params, %{assigns: %{plot: %Plot{status: status}}} = socket)
      when status != :sold do
    form = to_form(Sales.change_enquiry(%Enquiry{}))
    {:noreply, assign(socket, enquiring: true, form: form)}
  end

  def handle_event("start_enquiry", _params, socket), do: {:noreply, socket}

  def handle_event("validate_enquiry", %{"enquiry" => params}, socket) do
    form = to_form(Sales.change_enquiry(%Enquiry{}, params), action: :validate)
    {:noreply, assign(socket, form: form)}
  end

  # The hidden "website" field is only ever filled in by bots.
  def handle_event("submit_enquiry", %{"website" => trap}, socket) when trap != "" do
    {:noreply, assign(socket, enquiring: false, enquiry_sent: true)}
  end

  def handle_event(
        "submit_enquiry",
        %{"enquiry" => params},
        %{assigns: %{plot: %Plot{} = plot}} = socket
      ) do
    case Sales.submit_enquiry(plot, params, socket.assigns.client, &enquiry_url/1) do
      {:ok, _enquiry} ->
        {:noreply, assign(socket, enquiring: false, enquiry_sent: true)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}

      {:error, :throttled} ->
        {:noreply,
         put_flash(socket, :error, "You have sent several enquiries. Please try again shortly.")}

      {:error, :unavailable} ->
        {:noreply,
         socket
         |> assign(enquiring: false)
         |> put_flash(:error, "This plot has just been sold.")}
    end
  end

  def handle_event("submit_enquiry", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_info({:plot_updated, plot}, socket) do
    plots = Enum.map(socket.assigns.plots, &if(&1.id == plot.id, do: plot, else: &1))
    selected = socket.assigns.plot

    {:noreply,
     socket
     |> assign(:plots, plots)
     |> assign(:plot, if(selected && selected.id == plot.id, do: plot, else: selected))
     |> refresh_results()}
  end

  # Mail adapters and HTTP pools may message the delivering process.
  def handle_info(_message, socket), do: {:noreply, socket}

  defp from_price(plots) do
    plots
    |> Enum.filter(&(&1.status == :available and &1.price_kes))
    |> Enum.min_by(& &1.price_kes, fn -> %{price_kes: nil} end)
    |> Map.get(:price_kes)
  end

  defp page_title(nil), do: "Land for Sale in Limuru, Kenya"

  defp page_title(plot),
    do: "Plot #{plot.plot_number}, #{Display.number(plot.size_sqm)} sqm in Limuru"

  # Filters and open plots are views of one page, so search engines only index
  # the main address. Shared plot links still get their own preview text.
  defp assign_seo(%{assigns: %{plot: nil}} = socket) do
    assign(socket, :seo, %{
      description:
        "Half-acre and full-acre plots for sale at Treesongs, a 45-acre gated estate beside tea " <>
          "farms in Limuru, Kenya. Explore the map, prices and availability.",
      path: "/"
    })
  end

  defp assign_seo(%{assigns: %{plot: plot}} = socket) do
    assign(socket, :seo, %{
      description:
        "Plot #{plot.plot_number} at Treesongs, Limuru: #{Display.number(plot.size_sqm)} sqm " <>
          "(#{Display.acres(plot.acres)}), #{Display.status_label(plot.status)}. #{price_label(plot)}.",
      path: home_path(%{}, plot.plot_number)
    })
  end

  defp enquiry_url(enquiry), do: url(~p"/admin/enquiries/#{enquiry.id}")

  # Connect info is only available while mounting.
  defp client_id(socket) do
    forwarded =
      if Application.get_env(:treesongs, :trust_proxy) do
        for {"x-forwarded-for", value} <- get_connect_info(socket, :x_headers) || [], do: value
      else
        []
      end

    case {List.last(forwarded), get_connect_info(socket, :peer_data)} do
      {value, _} when is_binary(value) ->
        value |> String.split(",") |> List.last() |> String.trim()

      {nil, %{address: address}} ->
        address

      _ ->
        :unknown
    end
  end

  defp home_path(filters, plot_number \\ nil) do
    params = if plot_number, do: Map.put(filters, "plot", plot_number), else: filters
    ~p"/?#{params}"
  end

  defp open_plot(filters, plot),
    do: JS.push_focus() |> JS.patch(home_path(filters, plot.plot_number))

  defp action_label(:available), do: "Request to buy"
  defp action_label(:booked), do: "Join the waitlist"
  defp action_label(:reserved), do: "Enquire about this plot"
  defp action_label(:development), do: "Enquire for updates"

  defp price_label(%Plot{status: :sold} = plot) do
    if price = Properties.public_price(plot), do: Display.price(price), else: "Price withheld"
  end

  defp price_label(plot), do: Display.price(Properties.public_price(plot))

  defp collections do
    [
      {:signature, "13 plots", "KES 30M to 35M",
       "Half-acre plots with the strongest combination of view, privacy and setting."},
      {:premier, "11 plots", "KES 22M to 25M",
       "Well-placed half-acre plots with a clear advantage in position or outlook."},
      {:select, "17 plots", "KES 17.5M to 20M",
       "The entry point to Treesongs, on the boulevard and inner roads."},
      {:estate_acre, "7 plots", "KES 66M to 70M",
       "Full-acre plots, including the waterfront acres beside the ponds."},
      {:bungalow, "9 plots", "Enquire",
       "Plots for bungalow houses, by the ponds and western edge."}
    ]
  end

  defp highlights do
    [
      {"City view", "Eastern, open-outlook plots that look out beyond the estate."},
      {"Privacy",
       "Perimeter and corner positions buffered by green strips and landscaped edges."},
      {"Tea farms", "Western plots overlooking neighbouring tea estates: calm, green and open."},
      {"Water", "Plots beside the estate ponds and seasonal stream."},
      {"Green corridors", "Plots fronting the tree-lined boulevard and internal green pockets."}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} wide>
      <section
        id="hero"
        phx-hook="HeroCarousel"
        aria-roledescription="carousel"
        aria-label="Life at Treesongs"
        class="relative isolate -mt-15 flex min-h-[100svh] items-end overflow-hidden bg-forest-900 text-white"
      >
        <picture
          id="hero-slide-1"
          data-hero-slide
          data-slide-label="Homes among the tea hills"
          aria-hidden="false"
          class="hero-slide is-active"
        >
          <source
            media="(max-width: 640px) and (orientation: portrait)"
            srcset={"#{photo_src("hero-portrait", 800)} 800w, #{photo_src("hero-portrait", 1600)} 976w"}
            sizes="100vw"
          />
          <img
            src={photo_src("hero", 1600)}
            alt="Gabled family homes among gardens and trees, with a tea hill behind"
            width="1600"
            height="900"
            fetchpriority="high"
            class="landing-drift absolute inset-0 -z-20 size-full object-cover"
          />
        </picture>
        <picture
          id="hero-slide-2"
          data-hero-slide
          data-slide-label="A warm evening at home"
          aria-hidden="true"
          class="hero-slide"
        >
          <source
            srcset={"#{photo_src("house-dusk", 800)} 800w, #{photo_src("house-dusk", 1600)} 1600w"}
            sizes="100vw"
          />
          <img
            src={photo_src("house-dusk", 1600)}
            alt="A contemporary Treesongs home glowing warmly at dusk"
            width="1600"
            height="900"
            loading="eager"
            class="landing-drift absolute inset-0 -z-20 size-full object-cover object-center"
          />
        </picture>
        <picture
          id="hero-slide-3"
          data-hero-slide
          data-slide-label="Evenings beside the lake"
          aria-hidden="true"
          class="hero-slide"
        >
          <source
            srcset={"#{photo_src("lake", 800)} 800w, #{photo_src("lake", 1600)} 1600w"}
            sizes="100vw"
          />
          <img
            src={photo_src("lake", 1600)}
            alt="A family and horses beside the lake at sunset"
            width="1600"
            height="900"
            loading="lazy"
            class="landing-drift absolute inset-0 -z-20 size-full object-cover object-center"
          />
        </picture>
        <div class="photo-shade absolute inset-0 -z-10"></div>
        <button
          id="hero-motion"
          type="button"
          data-hero-pause
          aria-label="Pause carousel"
          aria-pressed="false"
          class="absolute right-4 top-20 grid size-11 cursor-pointer place-items-center rounded-full bg-forest-900/40 transition hover:bg-forest-900/80 sm:right-8"
        >
          <span data-pause-icon><.icon name="hero-pause-mini" class="block size-5" /></span>
          <span data-play-icon class="hidden"><.icon name="hero-play-mini" class="block size-5" /></span>
        </button>
        <div class="mx-auto grid w-full max-w-7xl items-end gap-8 px-4 pb-10 pt-32 sm:px-8 sm:pb-14 lg:grid-cols-[1fr_22rem] lg:gap-16">
          <h1 class="text-5xl leading-[1.05] sm:text-6xl lg:text-7xl xl:text-[5.25rem]">
            Live among the trees. Wake up to the tea hills.
          </h1>
          <div>
            <p class="text-lg leading-relaxed">
              A 45-acre gated estate in Limuru, with half-acre and full-acre plots for private
              family homes.
            </p>
            <a
              id="hero-explore"
              href="#plots"
              class="mt-6 inline-flex rounded-md bg-gold-500 px-7 py-4 font-semibold text-forest-900 transition hover:bg-gold-300"
            >
              Explore the plots
            </a>
            <p :if={@counts.available > 0} id="hero-availability" class="mt-4 text-sm">
              {@counts.available} plots available<span :if={@from_price}>, from {Display.compact_price(
                @from_price
              )}</span>
            </p>
            <div class="mt-7 flex items-center gap-3" aria-label="Choose a hero image">
              <button
                id="hero-previous"
                type="button"
                data-hero-previous
                aria-label="Previous image"
                class="grid size-10 cursor-pointer place-items-center rounded-full border border-white/35 transition hover:border-white hover:bg-white/10 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
              >
                <.icon name="hero-chevron-left-mini" class="size-5" />
              </button>
              <div class="flex gap-2" role="group" aria-label="Hero images">
                <button
                  :for={index <- 0..2}
                  id={"hero-dot-#{index + 1}"}
                  type="button"
                  data-hero-dot={index}
                  aria-label={"Show image #{index + 1}"}
                  aria-controls={"hero-slide-#{index + 1}"}
                  aria-current={if(index == 0, do: "true", else: "false")}
                  class="hero-dot size-2.5 cursor-pointer rounded-full bg-white/45 transition"
                ></button>
              </div>
              <button
                id="hero-next"
                type="button"
                data-hero-next
                aria-label="Next image"
                class="grid size-10 cursor-pointer place-items-center rounded-full border border-white/35 transition hover:border-white hover:bg-white/10 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
              >
                <.icon name="hero-chevron-right-mini" class="size-5" />
              </button>
              <p data-hero-status class="sr-only" aria-live="polite" aria-atomic="true">
                Image 1 of 3: Homes among the tea hills
              </p>
            </div>
          </div>
        </div>
      </section>

      <section id="estate" class="mx-auto max-w-7xl px-4 py-20 sm:px-8 lg:py-28">
        <div class="grid items-center gap-12 lg:grid-cols-2 lg:gap-20">
          <div>
            <h2 class="text-4xl leading-tight text-forest-800 sm:text-5xl">
              A master-planned community in the hills
            </h2>
            <p class="mt-6 max-w-prose text-lg leading-relaxed text-muted">
              A gatehouse and a landscaped entrance boulevard lead to quiet internal roads, green
              corridors and water features. No two positions are the same, so each plot is priced
              for its outlook, privacy, setting, size and slope.
            </p>
            <dl class="mt-10 grid grid-cols-2 gap-x-6 gap-y-7 border-t border-line pt-8">
              <div
                :for={
                  {value, label} <- [
                    {"45", "Acres"},
                    {"57", "Plots in total"},
                    {"49", "Half-acre plots"},
                    {"8", "Larger and full-acre plots"}
                  ]
                }
                class="flex flex-col-reverse"
              >
                <dt class="text-sm text-muted">{label}</dt>
                <dd class="font-display text-5xl text-forest-700">{value}</dd>
              </div>
            </dl>
          </div>
          <.photo
            name="arrival"
            alt="A couple walking their dog along a planted drive towards a home"
            class="aspect-[4/5] max-h-[44rem] w-full"
            position="object-[25%_50%]"
          />
        </div>
      </section>

      <section id="setting" class="bg-forest-800 text-white">
        <div class="mx-auto max-w-7xl px-4 py-20 sm:px-8 lg:py-28">
          <h2 class="max-w-2xl text-4xl leading-tight sm:text-5xl">
            Mornings in the tea, evenings by the water
          </h2>
          <div class="mt-12 grid gap-4 md:grid-cols-3 md:grid-rows-2">
            <.photo
              name="tea-ride"
              alt="Two children on horseback led along a path through tea fields"
              class="aspect-[4/3] md:col-span-2 md:row-span-2 md:aspect-auto md:h-full"
            />
            <.photo name="yoga" alt="Morning yoga beside a tea field" class="aspect-[4/3]" />
            <.photo
              name="waterfall"
              alt="A couple hiking beside a forest waterfall"
              class="aspect-[4/3]"
              position="object-[60%_50%]"
            />
            <.photo
              name="lake"
              alt="A family with horses watching ducks on a lake at sunset"
              class="aspect-[4/3] md:col-span-3 md:aspect-[21/9]"
              position="object-[50%_65%]"
            />
          </div>
          <ul class="mt-14 grid gap-x-10 gap-y-8 sm:grid-cols-2 lg:grid-cols-5">
            <li :for={{title, text} <- highlights()} class="border-t border-gold-500 pt-4">
              <h3 class="font-semibold">{title}</h3>
              <p class="mt-1.5 text-sm leading-relaxed text-forest-100">{text}</p>
            </li>
          </ul>
        </div>
      </section>

      <section id="plots" class="border-y border-line bg-white">
        <div class="mx-auto max-w-7xl px-4 py-16 sm:px-8">
          <h2 class="text-4xl text-forest-800 sm:text-5xl">Find your plot</h2>
          <p class="mt-3 text-muted">Select a plot on the plan or in the list to see its details.</p>

          <.form
            for={@filter_form}
            id="plot-filters"
            phx-change="filter"
            phx-submit="filter"
            class="mt-8 grid grid-cols-2 gap-x-3 md:grid-cols-3 lg:grid-cols-6"
          >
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
            <.input
              field={@filter_form[:size]}
              type="select"
              label="Size"
              prompt="Any"
              options={[{"Half acre", "half"}, {"Larger / full acre", "full"}]}
            />
            <.input
              field={@filter_form[:feature]}
              type="select"
              label="Feature"
              prompt="Any"
              options={Display.options(Plot.features(), &Display.feature_label/1)}
            />
            <.input
              field={@filter_form[:min_price]}
              type="number"
              min="0"
              step="0.5"
              label="Min price (KES M)"
              phx-debounce="300"
            />
            <.input
              field={@filter_form[:max_price]}
              type="number"
              min="0"
              step="0.5"
              label="Max price (KES M)"
              phx-debounce="300"
            />
          </.form>

          <div class="flex flex-wrap items-center justify-between gap-3 border-t border-line pt-5">
            <p id="result-count" class="text-sm" aria-live="polite">
              <strong>{@result_count}</strong>
              of {length(@plots)} plots
              <.link
                :if={@filters != %{}}
                id="clear-filters"
                patch={home_path(%{})}
                class="ml-3 text-forest-700 underline"
              >
                Clear filters
              </.link>
            </p>
            <ul id="status-legend" class="flex flex-wrap gap-2" aria-label="Plots by status">
              <li :for={status <- Plot.statuses()} class="flex items-center gap-1.5 text-sm">
                <.status_badge status={status} /> {@counts[status]}
              </li>
            </ul>
          </div>

          <div class="mt-6 grid gap-8 lg:grid-cols-[minmax(0,1fr)_25rem]">
            <div class="self-start rounded-lg border border-line bg-paper lg:sticky lg:top-20">
              <.estate_map
                plots={@plots}
                visible={@visible}
                selected={@plot && @plot.plot_number}
                open={&open_plot(@filters, &1)}
              />
            </div>
            <div
              id="plot-list"
              phx-update="stream"
              class="grid content-start gap-3 sm:grid-cols-2 lg:max-h-[56rem] lg:grid-cols-1 lg:overflow-y-auto lg:p-1"
            >
              <p id="plots-empty" class="hidden rounded-lg bg-forest-50 p-6 text-muted only:block">
                No plots match these filters. Try widening the price range or clearing a filter.
              </p>
              <button
                :for={{id, plot} <- @streams.results}
                id={id}
                type="button"
                phx-click={open_plot(@filters, plot)}
                class="cursor-pointer rounded-lg border border-line bg-white p-4 text-left transition hover:border-forest-500 hover:shadow-md"
              >
                <span class="flex items-center justify-between gap-2">
                  <span class="text-lg font-semibold text-forest-800">Plot {plot.plot_number}</span>
                  <.status_badge status={plot.status} />
                </span>
                <span class="mt-2 block font-semibold">{price_label(plot)}</span>
                <span class="mt-1 block text-sm text-muted">
                  {Display.collection_label(plot.collection)}, {Display.number(plot.size_sqm)} sqm
                </span>
                <span class="mt-1 block text-sm text-muted">
                  {Enum.map_join(plot.features, ", ", &Display.feature_label/1)}
                </span>
              </button>
            </div>
          </div>
        </div>
      </section>

      <section id="collections" class="mx-auto max-w-7xl px-4 py-16 sm:px-8 lg:py-20">
        <h2 class="text-4xl text-forest-800 sm:text-5xl">Ways to own a piece of Treesongs</h2>
        <ul class="mt-8 border-t border-line">
          <li :for={{collection, count, price, text} <- collections()}>
            <.link
              id={"collection-#{collection}"}
              href={"/?collection=#{collection}#plots"}
              class="grid gap-1 border-b border-line py-5 transition hover:bg-forest-50 md:grid-cols-[14rem_1fr_7rem_11rem] md:items-baseline md:gap-6"
            >
              <span class="text-xl text-forest-800">{Display.collection_label(collection)}</span>
              <span class="text-muted">{text}</span>
              <span class="text-sm text-muted">{count}</span>
              <span class="font-semibold md:text-right">{price}</span>
            </.link>
          </li>
        </ul>
        <p class="mt-4 text-sm text-muted">
          Catalogue price ranges. The plot list above shows current prices and availability.
        </p>
      </section>

      <section id="homes" class="mx-auto max-w-7xl px-4 pb-20 sm:px-8 lg:pb-28">
        <h2 class="text-4xl text-forest-800 sm:text-5xl">Room for the home you imagine</h2>
        <div class="mt-10 grid gap-4 md:grid-cols-2">
          <.photo
            name="pond"
            alt="A couple beside a lily pond in front of a home"
            class="aspect-[16/9] md:col-span-2"
          />
          <.photo
            name="picnic"
            alt="A family picnic on the lawn at dusk"
            class="aspect-[4/3]"
            position="object-[75%_50%]"
          />
          <.photo
            name="kites"
            alt="Children flying kites in a garden"
            class="aspect-[4/3]"
            position="object-[80%_50%]"
          />
          <.photo
            name="balcony"
            alt="A couple on a bedroom balcony above the garden"
            class="aspect-[16/9] md:col-span-2"
          />
        </div>
        <p class="mt-4 text-sm text-muted">
          Images on this page are artist's impressions. Plots are sold as land unless stated otherwise.
        </p>
      </section>

      <section
        id="contact"
        class="relative isolate flex min-h-[38rem] items-end overflow-hidden bg-forest-900 text-white"
      >
        <img
          src={photo_src("house-dusk", 1600)}
          alt=""
          loading="lazy"
          width="1600"
          height="900"
          class="absolute inset-0 -z-20 size-full object-cover"
        />
        <div class="photo-shade absolute inset-0 -z-10"></div>
        <div class="mx-auto flex w-full max-w-7xl flex-col items-start justify-between gap-8 px-4 py-14 sm:px-8 md:flex-row md:items-end">
          <div>
            <h2 class="text-4xl sm:text-5xl">Secure your plot at Treesongs</h2>
            <p class="mt-4 max-w-xl text-lg">
              Choose a position and send an enquiry. Our sales team will guide you from there and
              arrange a site visit.
            </p>
          </div>
          <a
            href="#plots"
            class="shrink-0 rounded-md bg-gold-500 px-7 py-4 font-semibold text-forest-900 transition hover:bg-gold-300"
          >
            Choose a plot
          </a>
        </div>
      </section>

      <.plot_modal
        :if={@plot}
        plot={@plot}
        close={home_path(@filters)}
        enquiring={@enquiring}
        enquiry_sent={@enquiry_sent}
        form={@form}
      />
    </Layouts.app>
    """
  end

  attr :name, :string, required: true
  attr :alt, :string, required: true
  attr :class, :any, default: nil
  attr :position, :string, default: nil

  defp photo(assigns) do
    ~H"""
    <div class={["photo", @class]}>
      <img
        src={photo_src(@name, 1600)}
        srcset={"#{photo_src(@name, 800)} 800w, #{photo_src(@name, 1600)} 1600w"}
        sizes="(min-width: 768px) 60vw, 100vw"
        alt={@alt}
        loading="lazy"
        width="1600"
        height="900"
        class={@position}
      />
    </div>
    """
  end

  defp photo_src(name, width), do: ~p"/images/estate/#{"#{name}-#{width}.webp"}"

  attr :plot, Plot, required: true
  attr :close, :string, required: true
  attr :enquiring, :boolean, required: true
  attr :enquiry_sent, :boolean, required: true
  attr :form, :any, required: true

  defp plot_modal(assigns) do
    assigns = assign(assigns, :price, Properties.public_price(assigns.plot))

    ~H"""
    <div
      id="plot-modal"
      class="fixed inset-0 z-40 overflow-y-auto bg-forest-900/70"
      phx-mounted={JS.add_class("overflow-hidden", to: "body") |> JS.focus(to: "#plot-modal-close")}
      phx-remove={JS.remove_class("overflow-hidden", to: "body") |> JS.pop_focus()}
      phx-window-keydown={JS.patch(@close)}
      phx-key="Escape"
    >
      <div class="flex min-h-full items-end justify-center sm:items-center sm:p-6">
        <.focus_wrap
          id="plot-modal-content"
          role="dialog"
          aria-modal="true"
          aria-labelledby="plot-modal-title"
          phx-click-away={JS.patch(@close)}
          class="w-full max-w-lg rounded-t-xl bg-white p-6 shadow-2xl sm:rounded-xl sm:p-8"
        >
          <div class="flex items-start justify-between gap-4">
            <div>
              <h2 id="plot-modal-title" class="text-3xl text-forest-800">
                Plot {@plot.plot_number}
              </h2>
              <p class="mt-1 text-muted">{Display.collection_label(@plot.collection)} collection</p>
            </div>
            <div class="flex items-center gap-3">
              <.status_badge id="plot-modal-status" status={@plot.status} />
              <button
                id="plot-modal-close"
                type="button"
                phx-click={JS.patch(@close)}
                aria-label="Close plot details"
                class="grid size-11 cursor-pointer place-items-center rounded-md transition hover:bg-forest-50"
              >
                <.icon name="hero-x-mark" class="size-5" />
              </button>
            </div>
          </div>

          <div class="mt-5 border-t-2 border-gold-500 pt-5">
            <p id="plot-modal-price" class="text-2xl font-semibold">{price_label(@plot)}</p>
            <p :if={@price} id="plot-modal-rate" class="text-sm text-muted">
              {Display.price_per_sqm(@price, @plot.size_sqm)}
            </p>
          </div>

          <p class="my-5">
            {Display.number(@plot.size_sqm)} sqm
            <span class="text-muted">({Display.acres(@plot.acres)})</span>
          </p>
          <.feature_chips features={@plot.features} />
          <p
            :if={@plot.public_note}
            id="plot-modal-note"
            class="mt-5 whitespace-pre-line rounded-md bg-forest-50 p-4 text-sm"
          >
            {@plot.public_note}
          </p>

          <div class="mt-7">
            <%= cond do %>
              <% @enquiry_sent -> %>
                <div
                  id="enquiry-success"
                  role="status"
                  tabindex="-1"
                  phx-mounted={JS.focus()}
                  class="rounded-md bg-forest-100 p-5"
                >
                  <p class="font-semibold text-forest-800">Thank you. We have your enquiry.</p>
                  <p class="mt-1 text-sm">
                    Our sales team will contact you about Plot {@plot.plot_number}.
                  </p>
                </div>
              <% @plot.status == :sold -> %>
                <.button id="plot-action" type="button" disabled class="w-full">
                  This plot is sold
                </.button>
              <% @enquiring -> %>
                <.form
                  for={@form}
                  id="enquiry-form"
                  phx-change="validate_enquiry"
                  phx-submit="submit_enquiry"
                  phx-mounted={JS.focus_first()}
                >
                  <.input
                    field={@form[:name]}
                    label="Name"
                    autocomplete="name"
                    required
                    phx-debounce="blur"
                  />
                  <.input
                    field={@form[:email]}
                    type="email"
                    label="Email"
                    autocomplete="email"
                    required
                    phx-debounce="blur"
                  />
                  <.input
                    field={@form[:phone]}
                    type="tel"
                    label="Phone number"
                    autocomplete="tel"
                    required
                    phx-debounce="blur"
                  />
                  <.input
                    field={@form[:message]}
                    type="textarea"
                    label="Message (optional)"
                    rows="3"
                    maxlength="2000"
                    phx-debounce="blur"
                  />
                  <div class="hidden" aria-hidden="true">
                    <.input
                      id="enquiry-website"
                      name="website"
                      value=""
                      label="Leave this empty"
                      tabindex="-1"
                      autocomplete="off"
                    />
                  </div>
                  <.button
                    id="enquiry-submit"
                    variant="primary"
                    class="w-full"
                    phx-disable-with="Sending..."
                  >
                    Send enquiry
                  </.button>
                </.form>
              <% true -> %>
                <.button
                  id="plot-action"
                  type="button"
                  variant="primary"
                  class="w-full"
                  phx-click="start_enquiry"
                >
                  {action_label(@plot.status)}
                </.button>
            <% end %>
          </div>
          <p class="mt-5 text-xs text-muted">
            Prices, sizes, features and availability are subject to final survey, approvals and
            confirmation.
          </p>
        </.focus_wrap>
      </div>
    </div>
    """
  end
end
