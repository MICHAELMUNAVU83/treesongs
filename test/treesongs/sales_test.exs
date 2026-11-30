defmodule Treesongs.SalesTest do
  # Not async: one test swaps the mailer configuration.
  use Treesongs.DataCase, async: false
  import ExUnit.CaptureLog
  import Treesongs.PropertiesFixtures
  alias Treesongs.Sales
  alias Treesongs.Sales.{Enquiry, Throttle}

  setup :seed_plots

  defp submit(number, attrs, client \\ make_ref()),
    do: Sales.submit_enquiry(plot(number), attrs, client, &"https://x.test/#{&1.id}")

  test "stores the enquiry against its plot" do
    assert {:ok, enquiry} = submit(23, enquiry_attrs())
    assert enquiry.plot_id == plot(23).id
    assert %{state: :new, source: "website", email_delivery_state: :sent} = enquiry
  end

  test "rejects invalid details" do
    for attrs <- [
          %{"name" => " "},
          %{"email" => "nope"},
          %{"phone" => "call me"},
          %{"message" => String.duplicate("a", 2001)}
        ] do
      assert {:error, %Ecto.Changeset{}} = submit(23, enquiry_attrs(attrs))
    end
  end

  test "cannot set workflow fields through a submission" do
    {:ok, enquiry} = submit(23, enquiry_attrs(%{"state" => "closed", "plot_id" => 1}))
    assert enquiry.state == :new
  end

  test "keeps the lead when email delivery fails" do
    original = Application.fetch_env!(:treesongs, Treesongs.Mailer)
    on_exit(fn -> Application.put_env(:treesongs, Treesongs.Mailer, original) end)
    Application.put_env(:treesongs, Treesongs.Mailer, adapter: Treesongs.FailingMailAdapter)

    log =
      capture_log(fn ->
        assert {:ok, %{email_delivery_state: :failed}} = submit(23, enquiry_attrs())
      end)

    assert Repo.aggregate(Enquiry, :count) == 1
    refute log =~ "buyer@example.com"
  end

  test "rejects a plot sold after the page was opened" do
    stale = plot(23)
    set_plot(23, %{status: :sold})

    assert {:error, :unavailable} =
             Sales.submit_enquiry(stale, enquiry_attrs(), make_ref(), fn _ -> "" end)
  end

  test "throttles repeated submissions from one client" do
    client = make_ref()
    for _ <- 1..5, do: assert({:ok, _} = submit(23, enquiry_attrs(), client))
    assert {:error, :throttled} = submit(23, enquiry_attrs(), client)
  end

  test "throttle limits are per client" do
    throttle = start_supervised!({Throttle, limit: 1})
    assert Throttle.check(throttle, :a) == :ok
    assert Throttle.check(throttle, :a) == :error
    assert Throttle.check(throttle, :b) == :ok
  end

  test "admins move enquiries through the workflow" do
    scope = admin_scope()
    enquiry = enquiry_fixture()

    assert {:ok, %{state: :contacted}} =
             Sales.update_enquiry_state(scope, enquiry, %{state: "contacted"})

    assert [_] = Sales.list_enquiries(scope, %{"state" => "contacted"})
    assert [] = Sales.list_enquiries(scope, %{"state" => "new"})
    assert {:error, _} = Sales.update_enquiry_state(scope, enquiry, %{state: "nope"})
  end
end
