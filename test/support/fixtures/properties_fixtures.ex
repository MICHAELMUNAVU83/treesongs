defmodule Treesongs.PropertiesFixtures do
  @moduledoc "Catalogue, admin and enquiry helpers for tests."

  alias Treesongs.Accounts.Scope
  alias Treesongs.{AccountsFixtures, Properties, Sales}

  def seed_plots(_context \\ %{}) do
    {:ok, :seeded} = Properties.seed_catalogue!()
    :ok
  end

  def plot(number), do: Properties.get_plot_by_number(number)

  def admin_fixture do
    {:ok, user} = Treesongs.Accounts.ensure_admin(AccountsFixtures.user_fixture().email)
    user
  end

  def admin_scope, do: Scope.for_user(admin_fixture())

  def set_plot(number, attrs) do
    {:ok, plot} = Properties.update_plot(admin_scope(), plot(number), attrs)
    plot
  end

  def enquiry_attrs(attrs \\ %{}) do
    Enum.into(attrs, %{
      "name" => "Test Buyer",
      "email" => "buyer@example.com",
      "phone" => "+254 700 000 000",
      "message" => "Weekend visit?"
    })
  end

  def enquiry_fixture(number \\ 23) do
    {:ok, enquiry} =
      Sales.submit_enquiry(plot(number), enquiry_attrs(), make_ref(), &"https://x.test/#{&1.id}")

    enquiry
  end
end
