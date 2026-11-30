defmodule TreesongsWeb.SEO do
  @moduledoc """
  Search and social metadata for the document head.

  A page opts in by assigning `:seo` with `:description` and `:path`. Pages that
  don't, such as login and admin, are kept out of search results.
  """
  use TreesongsWeb, :html

  attr :title, :string, default: nil
  attr :seo, :map, default: nil

  def meta(%{seo: nil} = assigns) do
    ~H"""
    <meta name="robots" content="noindex, nofollow" />
    """
  end

  def meta(assigns) do
    site = Application.fetch_env!(:treesongs, :site_url)

    assigns =
      assign(assigns,
        home: site <> "/",
        url: site <> assigns.seo.path,
        image: site <> "/images/og-image.jpg",
        structured_data: structured_data(site)
      )

    ~H"""
    <meta name="description" content={@seo.description} />
    <link rel="canonical" href={@home} />
    <meta property="og:type" content="website" />
    <meta property="og:site_name" content="Treesongs" />
    <meta property="og:locale" content="en_KE" />
    <meta property="og:title" content={"#{@title} | Treesongs"} />
    <meta property="og:description" content={@seo.description} />
    <meta property="og:url" content={@url} />
    <meta property="og:image" content={@image} />
    <meta property="og:image:url" content={@image} />
    <meta property="og:image:secure_url" content={@image} />
    <meta property="og:image:type" content="image/jpeg" />
    <meta property="og:image:width" content="1200" />
    <meta property="og:image:height" content="630" />
    <meta property="og:image:alt" content="Treesongs, Limuru: homes among trees beside a tea hill" />
    <meta name="twitter:card" content="summary_large_image" />
    <meta name="twitter:title" content={"#{@title} | Treesongs"} />
    <meta name="twitter:description" content={@seo.description} />
    <meta name="twitter:image" content={@image} />
    <meta name="twitter:image:alt" content="Treesongs, Limuru: homes among trees beside a tea hill" />
    <script id="structured-data" type="application/ld+json">
      <%= raw(@structured_data) %>
    </script>
    """
  end

  defp structured_data(site) do
    contact = Application.get_env(:treesongs, :contact, [])

    organization =
      %{
        "@type" => "Organization",
        "@id" => site <> "/#organization",
        "name" => "Riversprings Properties Ltd",
        "brand" => %{"@type" => "Brand", "name" => "Treesongs"},
        "url" => site <> "/",
        "logo" => site <> "/images/icon-512.png"
      }
      |> put_present("telephone", contact[:phone])
      |> put_present("address", contact[:address])

    Jason.encode!(
      %{
        "@context" => "https://schema.org",
        "@graph" => [
          organization,
          %{
            "@type" => "WebSite",
            "@id" => site <> "/#website",
            "name" => "Treesongs",
            "url" => site <> "/",
            "inLanguage" => "en-KE",
            "publisher" => %{"@id" => site <> "/#organization"}
          },
          %{
            "@type" => "Place",
            "@id" => site <> "/#estate",
            "name" => "Treesongs",
            "description" =>
              "A 45-acre gated residential estate of 57 plots beside tea farms in Limuru, Kenya.",
            "url" => site <> "/",
            "image" => site <> "/images/og-image.jpg",
            "address" => %{
              "@type" => "PostalAddress",
              "addressLocality" => "Limuru",
              "addressRegion" => "Kiambu County",
              "addressCountry" => "KE"
            }
          }
        ]
      },
      escape: :html_safe
    )
  end

  defp put_present(map, _key, value) when value in [nil, ""], do: map
  defp put_present(map, key, value), do: Map.put(map, key, value)
end
