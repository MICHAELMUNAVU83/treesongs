defmodule TreesongsWeb.ErrorHTML do
  @moduledoc """
  Error pages.

  They are complete documents that use neither the database nor the session, so
  they still render when those are the cause of the error.
  """
  use TreesongsWeb, :html

  embed_templates "error_html/*"

  def render(template, _assigns) do
    {title, message, photo} = content(template)
    page(%{title: title, message: message, photo: photo})
  end

  defp content("404" <> _) do
    {"This path ends in the trees",
     "We couldn't find the page you were looking for. It may have moved, or the link may be incomplete.",
     "waterfall"}
  end

  defp content("403" <> _) do
    {"This gate is closed",
     "Your session may have expired, or you may not have access. Go back, refresh and try again.",
     "arrival"}
  end

  defp content("4" <> _) do
    {"That request didn't work",
     "Something in the link or form wasn't right. Go back and try again.", "pond"}
  end

  defp content(_template) do
    {"Something went wrong on our side",
     "The page could not be loaded. Please try again in a few minutes.", "lake"}
  end
end
