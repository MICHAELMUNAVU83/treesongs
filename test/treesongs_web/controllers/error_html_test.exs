defmodule TreesongsWeb.ErrorHTMLTest do
  use TreesongsWeb.ConnCase, async: true

  import Phoenix.Template, only: [render_to_string: 4]

  for status <- ~w(400 403 404 500 503) do
    test "renders #{status}.html with a way home" do
      html =
        TreesongsWeb.ErrorHTML
        |> render_to_string(unquote(status), "html", [])
        |> LazyHTML.from_document()

      assert Enum.count(LazyHTML.query(html, "#error-page a[href='/']")) == 2
    end
  end

  test "unknown paths get the 404 page", %{conn: conn} do
    assert conn |> get("/nope") |> html_response(404) =~ "error-page"
  end
end
