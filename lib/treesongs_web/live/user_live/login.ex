defmodule TreesongsWeb.UserLive.Login do
  use TreesongsWeb, :live_view

  alias Treesongs.Accounts

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="mx-auto grid max-w-5xl overflow-hidden rounded-lg border border-line bg-white md:grid-cols-2">
        <img
          src={~p"/images/estate/arrival-1600.webp"}
          alt=""
          width="1600"
          height="900"
          class="hidden h-full w-full object-cover object-[28%_50%] md:block"
        />
        <div class="px-6 py-10 sm:px-10">
          <.header>
            Log in
            <:subtitle>
              <%= if @current_scope do %>
                You need to reauthenticate to perform sensitive actions on your account.
              <% else %>
                Manage plots and enquiries.
              <% end %>
            </:subtitle>
          </.header>

          <.form
            for={@form}
            id="login_form_password"
            action={~p"/users/log-in"}
            phx-submit="submit_password"
            phx-trigger-action={@trigger_submit}
            class="mt-4"
          >
            <.input
              readonly={!!@current_scope}
              field={@form[:email]}
              id="login_form_password_email"
              type="email"
              label="Email"
              autocomplete="username"
              spellcheck="false"
              required
              phx-mounted={JS.focus()}
            />
            <.input
              field={@form[:password]}
              type="password"
              label="Password"
              autocomplete="current-password"
              required
            />
            <.input field={@form[:remember_me]} type="checkbox" label="Stay logged in" />
            <.button id="login-submit" variant="primary" class="w-full">Log in</.button>
          </.form>

          <details id="login-magic" class="mt-8 border-t border-line pt-5">
            <summary class="cursor-pointer text-sm font-medium text-forest-700">
              No password? Get a login link
            </summary>
            <.form
              for={@form}
              id="login_form_magic"
              action={~p"/users/log-in"}
              phx-submit="submit_magic"
              class="mt-4"
            >
              <.input
                readonly={!!@current_scope}
                field={@form[:email]}
                id="login_form_magic_email"
                type="email"
                label="Email"
                autocomplete="username"
                spellcheck="false"
                required
              />
              <.button class="w-full">Log in with email</.button>
            </.form>
          </details>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    email =
      Phoenix.Flash.get(socket.assigns.flash, :email) ||
        get_in(socket.assigns, [:current_scope, Access.key(:user), Access.key(:email)])

    form = to_form(%{"email" => email}, as: "user")

    {:ok, assign(socket, form: form, trigger_submit: false)}
  end

  @impl true
  def handle_event("submit_password", _params, socket) do
    {:noreply, assign(socket, :trigger_submit, true)}
  end

  def handle_event("submit_magic", %{"user" => %{"email" => email}}, socket) do
    if user = Accounts.get_user_by_email(email) do
      Accounts.deliver_login_instructions(
        user,
        &url(~p"/users/log-in/#{&1}")
      )
    end

    info =
      "If your email is in our system, you will receive instructions for logging in shortly."

    {:noreply,
     socket
     |> put_flash(:info, info)
     |> push_navigate(to: ~p"/users/log-in")}
  end
end
