# Loads the 57 catalogue plots. Safe to rerun; admin edits are preserved.
{:ok, :seeded} = Treesongs.Properties.seed_catalogue!()

# Optionally creates an admin, who signs in with an emailed link:
#
#     TREESONGS_ADMIN_EMAIL=you@example.com mix run priv/repo/seeds.exs
case System.get_env("TREESONGS_ADMIN_EMAIL") do
  email when email in [nil, ""] -> :ok
  email -> {:ok, _user} = Treesongs.Accounts.ensure_admin(email)
end
