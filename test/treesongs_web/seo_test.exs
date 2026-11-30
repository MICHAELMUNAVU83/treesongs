defmodule TreesongsWeb.SEOTest do
  use TreesongsWeb.ConnCase, async: true

  @site "https://treesongslimuru.com"

  defp page(conn, path), do: conn |> get(path) |> html_response(200) |> LazyHTML.from_document()

  defp attribute(doc, selector, name),
    do: doc |> LazyHTML.query(selector) |> LazyHTML.attribute(name)

  test "the home page is indexable with a canonical address and preview", %{conn: conn} do
    doc = page(conn, ~p"/?status=sold")
    assert attribute(doc, "link[rel=canonical]", "href") == [@site <> "/"]

    assert attribute(doc, "meta[property='og:image']", "content") == [
             @site <> "/images/og-image.jpg"
           ]

    assert [_] = attribute(doc, "meta[name=description]", "content")
    assert attribute(doc, "meta[name=robots]", "content") == []
  end

  test "structured data is valid JSON", %{conn: conn} do
    [{"script", _, children}] =
      conn |> page(~p"/") |> LazyHTML.query("#structured-data") |> LazyHTML.to_tree()

    assert %{"@graph" => [_, _, _]} = children |> Enum.join() |> Jason.decode!()
  end

  test "plot links have their own preview", %{conn: conn} do
    Treesongs.PropertiesFixtures.seed_plots()
    doc = page(conn, ~p"/?plot=23")
    assert [title] = attribute(doc, "meta[property='og:title']", "content")
    assert title =~ "Plot 23"
    assert attribute(doc, "meta[property='og:url']", "content") == [@site <> "/?plot=23"]
    assert attribute(doc, "link[rel=canonical]", "href") == [@site <> "/"]
  end

  test "login is kept out of search results", %{conn: conn} do
    assert conn |> page(~p"/users/log-in") |> attribute("meta[name=robots]", "content") ==
             ["noindex, nofollow"]
  end

  test "www redirects to the main domain, keeping the path", %{conn: conn} do
    conn = get(%{conn | host: "www.treesongslimuru.com"}, "/?plot=23")
    assert redirected_to(conn, 301) == @site <> "/?plot=23"
  end

  test "crawler files are served", %{conn: conn} do
    for path <- ~w(/robots.txt /sitemap.xml /site.webmanifest /images/og-image.jpg /favicon.ico) do
      assert conn |> get(path) |> response(200)
    end
  end
end
