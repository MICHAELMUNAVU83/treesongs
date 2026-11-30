defmodule Treesongs.Sales.Notifier do
  @moduledoc "Emails the sales team about new enquiries."
  import Swoosh.Email

  alias Treesongs.Mailer
  alias Treesongs.Properties.Display

  def deliver_new_enquiry(enquiry, plot, url) do
    rows = [
      {"Plot", "Plot #{plot.plot_number}"},
      {"Status", Display.status_label(plot.status)},
      {"Price", Display.price(plot.price_kes)},
      {"Name", enquiry.name},
      {"Email", enquiry.email},
      {"Phone", enquiry.phone},
      {"Message", enquiry.message || "None"}
    ]

    new()
    |> to(Application.fetch_env!(:treesongs, :sales_email))
    |> from(Application.fetch_env!(:treesongs, :mail_from))
    |> reply_to({enquiry.name, enquiry.email})
    |> subject("New enquiry for Plot #{plot.plot_number}")
    |> text_body(text(rows, url))
    |> html_body(html(rows, url))
    |> Mailer.deliver()
  end

  defp text(rows, url) do
    Enum.map_join(rows, "\n", fn {label, value} -> "#{label}: #{value}" end) <>
      "\n\nOpen enquiry: #{url}\n"
  end

  defp html(rows, url) do
    cells =
      Enum.map_join(rows, fn {label, value} ->
        "<tr><td style=\"padding:6px 20px 6px 0;color:#666;vertical-align:top\">#{label}</td>" <>
          "<td style=\"padding:6px 0;white-space:pre-wrap\">#{escape(value)}</td></tr>"
      end)

    "<div style=\"font-family:Helvetica,Arial,sans-serif;color:#17362b\">" <>
      "<h1 style=\"font-size:20px\">New plot enquiry</h1><table>#{cells}</table>" <>
      "<p><a href=\"#{escape(url)}\" style=\"color:#1f4e3d\">Open enquiry</a></p></div>"
  end

  defp escape(value), do: value |> Plug.HTML.html_escape()
end
