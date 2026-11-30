defmodule TreesongsWeb.PropertyLive.IndexTest do
  use TreesongsWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  import Treesongs.PropertiesFixtures
  alias Treesongs.Repo
  alias Treesongs.Sales.Enquiry

  setup :seed_plots

  # Each test gets its own address so throttling cannot leak between tests.
  setup %{conn: conn} do
    address = {10, :rand.uniform(255), :rand.uniform(255), :rand.uniform(255)}

    peer = %{address: address, port: 1, ssl_cert: nil}
    %{conn: Plug.Test.put_peer_data(conn, peer)}
  end

  defp open_form(conn, number) do
    {:ok, view, _} = live(conn, ~p"/?plot=#{number}")
    view |> element("#plot-action") |> render_click()
    view
  end

  test "renders every plot on the map and in the list", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/")

    for number <- 1..57 do
      assert has_element?(view, "#plot-#{number}[role=button][tabindex='0'][aria-label]")
      assert has_element?(view, "#plot-card-#{number}")
    end
  end

  test "renders an accessible hero carousel with controls", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/")

    assert has_element?(view, "#hero[phx-hook='HeroCarousel'][aria-roledescription='carousel']")
    assert has_element?(view, "#hero-slide-1.is-active[aria-hidden='false']")
    assert has_element?(view, "#hero-slide-2[aria-hidden='true']")
    assert has_element?(view, "#hero-slide-3[aria-hidden='true']")
    assert has_element?(view, "#hero-previous[aria-label='Previous image']")
    assert has_element?(view, "#hero-next[aria-label='Next image']")
    assert has_element?(view, "#hero-motion[aria-label='Pause carousel']")

    for index <- 1..3 do
      assert has_element?(view, "#hero-dot-#{index}[aria-controls='hero-slide-#{index}']")
    end
  end

  test "credits the site developer in the public footer", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/")

    assert has_element?(
             view,
             "#developer-credit[href='https://michaelmunavu.com'][target='_blank'][rel='noopener noreferrer']",
             "Michael Munavu"
           )
  end

  test "filters through the form and the URL", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/")
    view |> form("#plot-filters", filters: %{collection: "estate_acre"}) |> render_change()
    assert_patch(view, ~p"/?collection=estate_acre")
    assert has_element?(view, "#plot-card-19")
    refute has_element?(view, "#plot-card-23")
    assert has_element?(view, "#plot-23.is-dimmed")

    view |> element("#clear-filters") |> render_click()
    assert has_element?(view, "#plot-card-23")
  end

  test "shows an empty state", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/?status=sold&collection=select")
    assert has_element?(view, "#plots-empty")
    refute has_element?(view, "#plot-list button")
  end

  test "opens from map and list, keeps filters and closes", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/?collection=signature")

    for source <- ["#plot-23", "#plot-card-23"] do
      view |> element(source) |> render_click()
      assert_patch(view, ~p"/?collection=signature&plot=23")
      assert has_element?(view, "#plot-modal-price", "KES 35,000,000")
      assert has_element?(view, "#plot-modal-rate", "KES 17,073 per sqm")
      view |> element("#plot-modal-close") |> render_click()
      refute has_element?(view, "#plot-modal")
    end
  end

  test "ignores unknown plots and malformed params", %{conn: conn} do
    {:ok, view, _} = live(conn, "/?plot=999&status[]=x&min_price=abc")
    refute has_element?(view, "#plot-modal")
  end

  test "bungalow plots invite a price enquiry", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/?plot=1")
    assert has_element?(view, "#plot-modal-price", "Enquire for pricing")
    refute has_element?(view, "#plot-modal-rate")
  end

  test "sold plots cannot be requested", %{conn: conn} do
    set_plot(23, %{status: :sold})
    {:ok, view, _} = live(conn, ~p"/?plot=23")
    assert has_element?(view, "#plot-action[disabled]")
    render_hook(view, "start_enquiry", %{})
    refute has_element?(view, "#enquiry-form")
  end

  test "reflects admin changes immediately", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/?plot=23")
    set_plot(23, %{status: :booked, price_kes: 36_000_000})
    assert has_element?(view, "#plot-modal-price", "KES 36,000,000")
    assert has_element?(view, "#plot-modal-status.status-booked")
    assert has_element?(view, "#plot-23.status-booked")
  end

  test "shows validation errors", %{conn: conn} do
    view = open_form(conn, 23)
    view |> form("#enquiry-form", enquiry: %{email: "nope"}) |> render_submit()
    assert has_element?(view, "#enquiry-form .text-danger")
    assert Repo.aggregate(Enquiry, :count) == 0
  end

  test "saves an enquiry and confirms it", %{conn: conn} do
    view = open_form(conn, 23)
    view |> form("#enquiry-form", enquiry: enquiry_attrs()) |> render_submit()
    assert has_element?(view, "#enquiry-success")
    assert Repo.one(Enquiry).plot_id == plot(23).id
  end

  test "silently discards honeypot submissions", %{conn: conn} do
    view = open_form(conn, 23)

    view
    |> form("#enquiry-form", website: "spam", enquiry: enquiry_attrs())
    |> render_submit()

    assert has_element?(view, "#enquiry-success")
    assert Repo.aggregate(Enquiry, :count) == 0
  end

  test "public registration is not exposed", %{conn: conn} do
    assert conn |> get("/users/register") |> response(404)
  end
end
