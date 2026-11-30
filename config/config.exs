# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :treesongs, :scopes,
  user: [
    default: true,
    module: Treesongs.Accounts.Scope,
    assign_key: :current_scope,
    access_path: [:user, :id],
    schema_key: :user_id,
    schema_type: :id,
    schema_table: :users,
    test_data_fixture: Treesongs.AccountsFixtures,
    test_setup_helper: :register_and_log_in_user
  ]

config :treesongs,
  ecto_repos: [Treesongs.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configure the endpoint
config :treesongs, TreesongsWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: TreesongsWeb.ErrorHTML, json: TreesongsWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Treesongs.PubSub,
  live_view: [signing_salt: "3n1L69AI"]

# Sales and contact settings (overridden from the environment in runtime.exs)
config :treesongs,
  sales_email: "sales@localhost",
  mail_from: {"Treesongs", "no-reply@localhost"},
  site_url: "https://treesongslimuru.com",
  show_sold_prices: true,
  trust_proxy: false,
  contact: []

# Keep personal details out of request and event logs
config :phoenix, :filter_parameters, ["password", "token", "email", "phone", "name", "message"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :treesongs, Treesongs.Mailer, adapter: Swoosh.Adapters.Local

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  treesongs: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.3.0",
  treesongs: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
