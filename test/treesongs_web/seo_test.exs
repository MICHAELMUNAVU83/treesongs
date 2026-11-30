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

    assert attribute(doc, "meta[property='og:image:secure_url']", "content") == [
             @site <> "/images/og-image.jpg"
           ]

    assert attribute(doc, "meta[property='og:image:type']", "content") == ["image/jpeg"]
    assert attribute(doc, "meta[name='twitter:card']", "content") == ["summary_large_image"]

    assert attribute(doc, "meta[name='twitter:image']", "content") == [
             @site <> "/images/og-image.jpg"
           ]

    assert [_] = attribute(doc, "meta[name=description]", "content")
    assert attribute(doc, "meta[name=robots]", "content") == []
  end

  test "the document advertises browser, Apple, and installable app icons", %{conn: conn} do
    doc = page(conn, ~p"/")

    assert ["/favicon.ico"] = attribute(doc, "link[rel='shortcut icon']", "href")

    assert ["180x180"] =
             attribute(doc, "link[rel='apple-touch-icon']", "sizes")

    assert ["/site.webmanifest"] = attribute(doc, "link[rel=manifest]", "href")
    assert ["#112e24"] = attribute(doc, "meta[name='theme-color']", "content")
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
    for path <-
          ~w(/robots.txt /sitemap.xml /site.webmanifest /images/og-image.jpg /images/icon.svg /images/icon-192.png /images/icon-512.png /images/apple-touch-icon.png /favicon.ico) do
      assert conn |> get(path) |> response(200)
    end
  end

  test "the web manifest describes installable and maskable icons", %{conn: conn} do
    manifest = conn |> get("/site.webmanifest") |> json_response(200)

    assert manifest["display"] == "standalone"
    assert manifest["theme_color"] == "#112e24"
    assert Enum.map(manifest["icons"], & &1["sizes"]) == ["192x192", "512x512"]
    assert Enum.all?(manifest["icons"], &(&1["purpose"] == "any maskable"))
  end
end
