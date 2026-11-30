defmodule TreesongsWeb.Admin.EnquiryLiveTest do
  use TreesongsWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  import Treesongs.PropertiesFixtures

  setup :seed_plots
  setup %{conn: conn}, do: %{conn: log_in_user(conn, admin_fixture())}

  test "shows an empty state", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/admin/enquiries")
    assert has_element?(view, "#enquiries-empty")
  end

  test "lists and filters enquiries", %{conn: conn} do
    enquiry = enquiry_fixture()
    {:ok, view, _} = live(conn, ~p"/admin/enquiries")
    assert has_element?(view, "#enquiries-#{enquiry.id}")
    view |> form("#enquiry-filters", filters: %{state: "closed"}) |> render_change()
    refute has_element?(view, "#enquiries-#{enquiry.id}")
  end

  test "updates the workflow state", %{conn: conn} do
    enquiry = enquiry_fixture()
    {:ok, view, _} = live(conn, ~p"/admin/enquiries/#{enquiry}")
    assert has_element?(view, "#delivery-state", "Sent")
    view |> form("#enquiry-state-form", enquiry: %{state: "qualified"}) |> render_submit()
    assert Treesongs.Repo.reload(enquiry).state == :qualified
  end
end
