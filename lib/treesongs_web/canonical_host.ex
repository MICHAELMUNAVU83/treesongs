defmodule TreesongsWeb.CanonicalHost do
  @moduledoc "Permanently redirects www.<site host> to the site's main address."
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    site = Application.fetch_env!(:treesongs, :site_url)

    if conn.method in ~w(GET HEAD) and conn.host == "www." <> URI.parse(site).host do
      query = if conn.query_string == "", do: "", else: "?" <> conn.query_string

      conn
      |> put_resp_header("location", site <> conn.request_path <> query)
      |> send_resp(301, "")
      |> halt()
    else
      conn
    end
  end
end
