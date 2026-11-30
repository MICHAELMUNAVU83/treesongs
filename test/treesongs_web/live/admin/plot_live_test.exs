defmodule TreesongsWeb.Admin.PlotLiveTest do
  use TreesongsWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  import Treesongs.PropertiesFixtures

  setup :seed_plots

  test "visitors and ordinary users are turned away", %{conn: conn} do
    user_conn = log_in_user(conn, Treesongs.AccountsFixtures.user_fixture())

    for path <- ["/admin/plots", "/admin/plots/#{plot(23).id}/edit", "/admin/enquiries"] do
      assert {:error, {:redirect, %{to: "/users/log-in"}}} = live(conn, path)
      assert {:error, {:redirect, %{to: "/"}}} = live(user_conn, path)
    end
  end

  describe "as an admin" do
    setup %{conn: conn}, do: %{conn: log_in_user(conn, admin_fixture())}

    test "shows totals and filters", %{conn: conn} do
      {:ok, view, _} = live(conn, ~p"/admin/plots")
      assert has_element?(view, "#count-total", "57")
      assert has_element?(view, "#count-reserved", "5")

      view |> form("#admin-plot-filters", filters: %{q: "23"}) |> render_change()
      assert has_element?(view, "#admin-plot-23")
      refute has_element?(view, "#admin-plot-24")
    end

    test "has its own navbar, marking the current page", %{conn: conn} do
      {:ok, view, _} = live(conn, ~p"/admin/plots")
      assert has_element?(view, "#admin-navbar #nav-admin-plots[aria-current=page]")
      refute has_element?(view, "#nav-admin-enquiries[aria-current]")
      refute has_element?(view, "#public-navbar")

      {:ok, view, _} = live(conn, ~p"/")
      assert has_element?(view, "#nav-admin[href='/admin/plots']")
    end

    test "edits a plot", %{conn: conn} do
      {:ok, view, _} = live(conn, ~p"/admin/plots/#{plot(23)}/edit")

      view
      |> form("#plot-form",
        plot: %{status: "booked", price_kes: "36000000", features: ["privacy"], public_note: "Hi"}
      )
      |> render_submit()

      assert_redirect(view, ~p"/admin/plots")

      assert %{status: :booked, price_kes: 36_000_000, features: [:privacy], public_note: "Hi"} =
               plot(23)
    end

    test "rejects an invalid price", %{conn: conn} do
      {:ok, view, _} = live(conn, ~p"/admin/plots/#{plot(23)}/edit")

      for price <- ["-1", ""] do
        view |> form("#plot-form", plot: %{price_kes: price}) |> render_submit()
        assert has_element?(view, "#plot-form .text-danger")
      end

      assert plot(23).price_kes == 35_000_000
    end
  end
end
