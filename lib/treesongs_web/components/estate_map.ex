defmodule TreesongsWeb.EstateMap do
  @moduledoc """
  The estate master plan, redrawn as vector art from the selling catalogue.

  It carries no prices or statuses of its own, so plots always reflect live data.
  """
  use TreesongsWeb, :html

  import TreesongsWeb.PropertyComponents, only: [status_class: 1]
  alias Treesongs.Properties
  alias Treesongs.Properties.Display

  attr :plots, :list, required: true
  attr :visible, :any, required: true, doc: "MapSet of plot numbers matching the filters"
  attr :selected, :integer, default: nil
  attr :open, :any, required: true, doc: "function from a plot to a JS command"

  def estate_map(assigns) do
    ~H"""
    <div id="estate-map" phx-hook=".EstateMap" class="relative">
      <svg
        id="estate-map-svg"
        viewBox="30 30 1310 1490"
        class="map-canvas block h-auto w-full select-none"
        role="group"
        aria-label="Treesongs master plan. Each plot opens its details."
        phx-mounted={JS.ignore_attributes(["viewBox", "class"])}
      >
        <.ground />
        <g
          :for={plot <- @plots}
          :if={plot.map_shape}
          id={"plot-#{plot.plot_number}"}
          role="button"
          tabindex="0"
          aria-label={label(plot)}
          class={[
            "map-plot",
            status_class(plot.status),
            !MapSet.member?(@visible, plot.plot_number) && "is-dimmed",
            @selected == plot.plot_number && "is-selected"
          ]}
          phx-click={@open.(plot)}
        >
          <title>{label(plot)}</title>
          <polygon points={plot.map_shape["points"]} />
          <.plot_label plot={plot} />
        </g>
      </svg>
      <div class="absolute left-3 top-3 flex flex-col overflow-hidden rounded-md border border-line bg-white shadow-sm">
        <button
          :for={
            {action, label, icon} <- [
              {"in", "Zoom in", "hero-plus"},
              {"out", "Zoom out", "hero-minus"},
              {"reset", "Show whole plan", "hero-arrows-pointing-out"}
            ]
          }
          id={"map-zoom-#{action}"}
          type="button"
          data-zoom={action}
          aria-label={label}
          class="grid size-11 cursor-pointer place-items-center transition hover:bg-forest-50"
        >
          <.icon name={icon} class="size-5" />
        </button>
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".EstateMap">
      const FULL = {x: 30, y: 30, w: 1310, h: 1490}
      export default {
        mounted() {
          this.svg = this.el.querySelector("svg")
          this.view = {...FULL}
          this.drag = null
          this.moved = false

          this.el.querySelectorAll("[data-zoom]").forEach(button => {
            button.addEventListener("click", () => {
              const action = button.dataset.zoom
              if (action === "reset") { this.view = {...FULL}; this.apply() }
              else { this.zoom(action === "in" ? 0.65 : 1 / 0.65) }
            })
          })

          this.svg.addEventListener("keydown", e => {
            const plot = e.target.closest("[role=button]")
            if (plot && (e.key === "Enter" || e.key === " ")) {
              e.preventDefault()
              plot.dispatchEvent(new MouseEvent("click", {bubbles: true, cancelable: true}))
            }
          })

          this.svg.addEventListener("pointerdown", e => {
            this.moved = false
            if (this.view.w < FULL.w && e.isPrimary) {
              this.drag = {x: e.clientX, y: e.clientY, view: {...this.view}}
            }
          })
          this.onMove = e => {
            if (!this.drag || !e.isPrimary) { return }
            const dx = e.clientX - this.drag.x, dy = e.clientY - this.drag.y
            if (Math.hypot(dx, dy) > 6) { this.moved = true }
            if (!this.moved) { return }
            const scale = this.drag.view.w / this.svg.clientWidth
            this.view.x = this.drag.view.x - dx * scale
            this.view.y = this.drag.view.y - dy * scale
            this.apply()
          }
          this.onUp = () => { this.drag = null }
          window.addEventListener("pointermove", this.onMove)
          window.addEventListener("pointerup", this.onUp)
          window.addEventListener("pointercancel", this.onUp)

          // A drag that ends over a plot must not open it.
          this.svg.addEventListener("click", e => {
            if (this.moved && e.detail > 0) { e.stopPropagation(); e.preventDefault() }
            this.moved = false
          }, true)
        },
        destroyed() {
          window.removeEventListener("pointermove", this.onMove)
          window.removeEventListener("pointerup", this.onUp)
          window.removeEventListener("pointercancel", this.onUp)
        },
        zoom(factor) {
          const v = this.view
          const w = Math.min(FULL.w, Math.max(FULL.w / 5, v.w * factor))
          const h = w * FULL.h / FULL.w
          this.view = {x: v.x + (v.w - w) / 2, y: v.y + (v.h - h) / 2, w, h}
          this.apply()
        },
        apply() {
          const v = this.view
          v.x = Math.min(FULL.x + FULL.w - v.w, Math.max(FULL.x, v.x))
          v.y = Math.min(FULL.y + FULL.h - v.h, Math.max(FULL.y, v.y))
          this.svg.setAttribute("viewBox", `${v.x} ${v.y} ${v.w} ${v.h}`)
          this.svg.classList.toggle("is-zoomed", v.w < FULL.w - 1)
        }
      }
    </script>
    """
  end

  defp ground(assigns) do
    ~H"""
    <g aria-hidden="true">
      <polygon
        fill="#cfe5c0"
        points="732,58 811,70 905,90 930,100 968,97 1043,91 1073,73 1125,80 1207,106 1249,161 1284,192 1310,262 1060,610 748,1050 705,1074 690,1070 600,1026 572,978 541,972 467,916 396,868 376,850 392,727 448,600 515,418 600,270 700,112"
      />
      <polygon
        fill="#cfe5c0"
        points="342,1066 380,1072 478,1101 615,1130 505,1200 95,1450 78,1445 78,1385 94,1256"
      />
      <.water />
      <path
        d="M652,1086 L680,1108 L760,1128 L850,1168 L980,1212 L1036,1217 L1100,1262 L1180,1362 L1295,1470 L1296,1520"
        fill="none"
        stroke="#8fc3dd"
        stroke-width="5"
      />
      <g fill="none" stroke="#fff" stroke-linecap="square" stroke-width="30">
        <.roads />
      </g>
      <g fill="none" stroke="#a9a79c" stroke-linecap="square" stroke-width="17">
        <.roads />
      </g>
      <path d="M436,376 L885,540 L1066,601" fill="none" stroke="#8f8c7f" stroke-width="25" />
      <path
        d="M600,436 L745,489"
        fill="none"
        stroke="#7fb069"
        stroke-width="7"
        stroke-linecap="round"
      />
      <circle cx="503" cy="1219" r="17" fill="#a9a79c" />
      <circle cx="503" cy="1219" r="6" fill="#fff" />
      <g font-size="22" fill="#5b6a62">
        <text x="330" y="352">Boulevard entrance</text>
        <text x="1080" y="640">Nairobi view</text>
        <text x="190" y="660">Tea farms</text>
        <text x="350" y="975">Ponds</text>
      </g>
      <g transform="translate(1270 1400)" fill="none" stroke="#1d2b25" stroke-width="3">
        <circle r="32" />
        <path d="M0,-52 V32 M-9,-40 L0,-54 L9,-40" />
        <text
          y="-62"
          font-size="24"
          font-weight="700"
          text-anchor="middle"
          fill="#1d2b25"
          stroke="none"
        >
          N
        </text>
      </g>
    </g>
    """
  end

  defp water(assigns) do
    ~H"""
    <g fill="#8fc3dd">
      <path d="M393,1010 C388,985 415,982 428,994 C445,1004 470,996 485,1000 C515,992 540,998 537,1018 C528,1030 540,1050 522,1057 C505,1056 500,1076 482,1073 C468,1060 462,1048 440,1049 C405,1055 408,1030 393,1010 Z" />
      <path d="M554,1058 C552,1040 575,1038 586,1050 C595,1062 592,1074 610,1073 C635,1068 655,1085 647,1100 C635,1114 605,1112 594,1103 C580,1096 585,1080 572,1075 C560,1072 554,1066 554,1058 Z" />
    </g>
    """
  end

  defp roads(assigns) do
    ~H"""
    <path d="M748,168 L940,240 M962,204 L1188,292 M648,330 L880,412 L1074,472 M959,190 L803,618 M522,522 L935,675 M706,600 L618,838 L800,914 M468,742 L626,799 M138,1328 L430,1149 L503,1219 L68,1484" />
    """
  end

  attr :plot, :map, required: true

  defp plot_label(assigns) do
    {x, y} = centroid(assigns.plot.map_shape["points"])
    assigns = assign(assigns, x: x, y: y)

    ~H"""
    <text x={@x} y={@y + if(@plot.status == :available, do: 9, else: 2)} font-size="27">
      {@plot.plot_number}
    </text>
    <text :if={@plot.status != :available} x={@x} y={@y + 22} font-size="15">
      {short_status(@plot.status)}
    </text>
    """
  end

  defp short_status(:development), do: "To develop"
  defp short_status(status), do: Display.status_label(status)

  defp label(plot) do
    "Plot #{plot.plot_number}, #{String.downcase(Display.status_label(plot.status))}, " <>
      Display.price(Properties.public_price(plot))
  end

  # Area centroid of the polygon, which unlike the vertex mean is not pulled
  # towards corners that were traced with several points.
  defp centroid(points) do
    vertices =
      for pair <- String.split(points) do
        [x, y] = String.split(pair, ",")
        {String.to_integer(x), String.to_integer(y)}
      end

    {area, cx, cy} =
      vertices
      |> Enum.zip(tl(vertices) ++ [hd(vertices)])
      |> Enum.reduce({0, 0, 0}, fn {{x1, y1}, {x2, y2}}, {area, cx, cy} ->
        cross = x1 * y2 - x2 * y1
        {area + cross, cx + (x1 + x2) * cross, cy + (y1 + y2) * cross}
      end)

    {round(cx / (3 * area)), round(cy / (3 * area))}
  end
end
