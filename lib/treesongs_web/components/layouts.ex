defmodule TreesongsWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use TreesongsWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://phoenix.hexdocs.pm/scopes.html)"

  attr :active, :atom, default: nil, doc: "the current admin navbar entry"
  attr :wide, :boolean, default: false, doc: "lets the page control its own full-width layout"
  slot :inner_block, required: true

  def app(assigns) do
    assigns =
      assign(assigns,
        contact: Application.get_env(:treesongs, :contact, []),
        admin?: Treesongs.Accounts.Scope.admin?(assigns.current_scope)
      )

    ~H"""
    <a
      href="#main-content"
      class="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-50 focus:rounded focus:bg-white focus:px-4 focus:py-2"
    >
      Skip to content
    </a>
    <%= if @admin? and not @wide do %>
      <.admin_navbar email={@current_scope.user.email} active={@active} />
    <% else %>
      <.public_navbar current_scope={@current_scope} admin?={@admin?} overlay={@wide} />
    <% end %>

    <main id="main-content" class={[!@wide && "mx-auto max-w-7xl px-4 py-12 sm:px-8 min-h-[70vh]"]}>
      {render_slot(@inner_block)}
    </main>

    <footer :if={@wide or not @admin?} class="bg-forest-900 py-12 text-sm text-forest-100">
      <div class="mx-auto max-w-7xl px-4 sm:px-8">
        <div class="flex flex-col gap-8 md:flex-row md:justify-between">
          <div class="space-y-1">
            <.logo class="mb-3 h-9 w-auto" />
            <p>Riversprings Properties Ltd</p>
            <p :if={@contact[:address]}>{@contact[:address]}</p>
            <p :if={@contact[:phone]}><a href={"tel:#{@contact[:phone]}"}>{@contact[:phone]}</a></p>
            <p class="pt-3 text-forest-300">
              Master plan: L.Arch Gloria Maingi &amp; Arch Caleb Toroitich
            </p>
          </div>
          <p class="max-w-md text-forest-300">
            Prices, sizes and features are indicative and subject to final survey, approvals and
            availability. This website does not constitute an offer.
          </p>
        </div>
        <p class="mt-10 border-t border-white/15 pt-5 text-forest-300">
          Developed by
          <a
            id="developer-credit"
            href="https://michaelmunavu.com"
            target="_blank"
            rel="noopener noreferrer"
            class="font-semibold text-forest-100 underline decoration-gold-500/70 underline-offset-4 transition hover:text-gold-300 focus-visible:rounded-sm focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-gold-300"
          >
            Michael Munavu
          </a>
        </p>
      </div>
    </footer>

    <.flash_group flash={@flash} />
    """
  end

  @doc "The logo for dark backgrounds."
  attr :class, :any, default: nil

  def logo(assigns) do
    ~H"""
    <img src={~p"/images/logo-light.svg"} alt="Treesongs" width="345" height="64" class={@class} />
    """
  end

  attr :current_scope, :map, required: true
  attr :admin?, :boolean, required: true
  attr :overlay, :boolean, required: true

  defp public_navbar(assigns) do
    ~H"""
    <header class={["sticky top-0 z-30 bg-forest-900 text-white", @overlay && "header-overlay"]}>
      <nav
        id="public-navbar"
        aria-label="Main"
        class="mx-auto flex h-15 max-w-7xl items-center justify-between gap-x-6 px-4 sm:px-8"
      >
        <.link href={~p"/"} aria-label="Treesongs home"><.logo class="h-8 w-auto" /></.link>
        <div class="flex items-center gap-x-4 text-sm font-medium sm:gap-x-6 [&_a]:transition [&_a:hover]:text-gold-300">
          <%= if @current_scope && !@admin? do %>
            <span class="hidden text-forest-100 sm:inline">{@current_scope.user.email}</span>
            <.link id="nav-settings" href={~p"/users/settings"}>Settings</.link>
            <.link id="nav-log-out" href={~p"/users/log-out"} method="delete">Log out</.link>
          <% else %>
            <.link href={~p"/#estate"} class="hidden sm:inline">The estate</.link>
            <.link href={~p"/#plots"}>Plots</.link>
            <.link href={~p"/#contact"}>Contact</.link>
            <.link
              id="nav-admin"
              href={if(@admin?, do: ~p"/admin/plots", else: ~p"/users/log-in")}
              class="rounded-md border border-white/50 px-3 py-1.5 hover:border-gold-300"
            >
              Admin
            </.link>
          <% end %>
        </div>
      </nav>
    </header>
    """
  end

  attr :email, :string, required: true
  attr :active, :atom, required: true

  defp admin_navbar(assigns) do
    ~H"""
    <header class="sticky top-0 z-30 bg-forest-900 text-white shadow-sm">
      <nav
        id="admin-navbar"
        aria-label="Admin"
        class="mx-auto flex max-w-7xl flex-wrap items-center gap-x-8 px-4 sm:px-8"
      >
        <.link
          navigate={~p"/admin/plots"}
          class="flex h-15 items-center"
          aria-label="Treesongs admin"
        >
          <.logo class="h-8 w-auto" />
        </.link>
        <div class="order-last -mx-4 flex w-screen gap-1 border-t border-white/15 px-4 sm:order-none sm:mx-0 sm:w-auto sm:border-0 sm:px-0">
          <.link
            :for={
              {key, label, icon, path} <- [
                {:plots, "Inventory", "hero-map", ~p"/admin/plots"},
                {:enquiries, "Enquiries", "hero-inbox", ~p"/admin/enquiries"}
              ]
            }
            id={"nav-admin-#{key}"}
            navigate={path}
            aria-current={@active == key && "page"}
            class={[
              "flex h-12 items-center gap-2 border-b-2 px-3 text-sm font-semibold transition sm:h-15",
              if(@active == key,
                do: "border-gold-500 text-white",
                else: "border-transparent text-forest-100 hover:text-gold-300"
              )
            ]}
          >
            <.icon name={icon} class="size-5" />{label}
          </.link>
        </div>
        <div class="ml-auto flex items-center gap-1 text-sm font-medium">
          <span class="mr-3 hidden max-w-56 truncate text-forest-300 lg:inline">{@email}</span>
          <.link
            :for={
              {id, label, icon, path, method} <- [
                {"nav-view-site", "View site", "hero-globe-alt", ~p"/", "get"},
                {"nav-settings", "Settings", "hero-cog-6-tooth", ~p"/users/settings", "get"},
                {"nav-log-out", "Log out", "hero-arrow-right-start-on-rectangle", ~p"/users/log-out",
                 "delete"}
              ]
            }
            id={id}
            href={path}
            method={method}
            title={label}
            class="flex h-11 items-center gap-2 rounded-md px-2.5 transition hover:bg-white/10"
          >
            <.icon name={icon} class="size-5" /><span class="sr-only md:not-sr-only">{label}</span>
          </.link>
        </div>
      </nav>
    </header>
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end
end
