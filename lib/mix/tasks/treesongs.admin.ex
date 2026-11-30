defmodule Mix.Tasks.Treesongs.Admin do
  @shortdoc "Grants admin access to an email address"
  @moduledoc """
  Creates the account if needed and grants it admin access.

      mix treesongs.admin person@example.com

  The admin then signs in at /users/log-in with an emailed link.
  """
  use Mix.Task

  @impl true
  def run([email]) do
    Mix.Task.run("app.start")

    case Treesongs.Accounts.ensure_admin(email) do
      {:ok, user} -> Mix.shell().info("#{user.email} is now an admin.")
      {:error, _changeset} -> Mix.raise("#{email} is not a valid email address")
    end
  end

  def run(_args), do: Mix.raise("Usage: mix treesongs.admin EMAIL")
end
