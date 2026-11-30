defmodule Treesongs.Release do
  @moduledoc """
  Tasks for releases, where Mix is unavailable:

      bin/treesongs eval "Treesongs.Release.migrate()"
      bin/treesongs eval "Treesongs.Release.seed()"
      bin/treesongs eval 'Treesongs.Release.ensure_admin("person@example.com")'
  """

  def migrate do
    {:ok, _, _} = with_repo(&Ecto.Migrator.run(&1, :up, all: true))
  end

  def seed,
    do: {:ok, _, _} = with_repo(fn _ -> {:ok, _} = Treesongs.Properties.seed_catalogue!() end)

  def ensure_admin(email),
    do: {:ok, _, _} = with_repo(fn _ -> {:ok, _} = Treesongs.Accounts.ensure_admin(email) end)

  defp with_repo(fun) do
    Application.load(:treesongs)
    Ecto.Migrator.with_repo(Treesongs.Repo, fun)
  end
end
