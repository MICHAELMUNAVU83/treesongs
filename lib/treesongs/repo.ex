defmodule Treesongs.Repo do
  use Ecto.Repo,
    otp_app: :treesongs,
    adapter: Ecto.Adapters.Postgres
end
