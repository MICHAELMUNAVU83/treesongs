defmodule TreesongsWeb.PropertyComponents do
  @moduledoc "Shared plot presentation."
  use TreesongsWeb, :html

  alias Treesongs.Properties.Display

  attr :status, :atom, required: true
  attr :id, :string, default: nil

  def status_badge(assigns) do
    ~H"""
    <span
      id={@id}
      class={[
        "inline-flex items-center gap-1.5 rounded px-2 py-1 text-xs font-semibold",
        "bg-(--status-soft) text-(--status-ink)",
        status_class(@status)
      ]}
    >
      <.icon name={status_icon(@status)} class="size-3.5" />{Display.status_label(@status)}
    </span>
    """
  end

  attr :features, :list, required: true

  def feature_chips(assigns) do
    ~H"""
    <ul class="flex flex-wrap gap-1.5">
      <li
        :for={feature <- @features}
        class="rounded border border-line px-2 py-0.5 text-xs text-muted"
      >
        {Display.feature_label(feature)}
      </li>
    </ul>
    """
  end

  def status_class(status), do: "status-#{status}"

  def status_icon(:available), do: "hero-check-circle-mini"
  def status_icon(:booked), do: "hero-clock-mini"
  def status_icon(:reserved), do: "hero-bookmark-mini"
  def status_icon(:sold), do: "hero-lock-closed-mini"
  def status_icon(:development), do: "hero-wrench-mini"
end
