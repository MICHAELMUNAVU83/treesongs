defmodule Treesongs.Sales.NotifierTest do
  use ExUnit.Case, async: true
  import Swoosh.TestAssertions
  alias Treesongs.Properties.Plot
  alias Treesongs.Sales.{Enquiry, Notifier}

  test "sends plot and buyer details to the sales address, escaping HTML" do
    plot = %Plot{plot_number: 23, status: :available, price_kes: 35_000_000}

    enquiry = %Enquiry{
      name: "Buyer",
      email: "buyer@example.com",
      phone: "0700000000",
      message: "<script>x</script>"
    }

    assert {:ok, _} = Notifier.deliver_new_enquiry(enquiry, plot, "https://x.test/1")

    assert_email_sent(fn email ->
      assert [{_, recipient}] = email.to
      assert recipient == Application.fetch_env!(:treesongs, :sales_email)
      assert email.reply_to == {"Buyer", "buyer@example.com"}

      for text <- ["Plot 23", "Available", "KES 35,000,000", "0700000000", "https://x.test/1"] do
        assert email.text_body =~ text
        assert email.html_body =~ text
      end

      refute email.html_body =~ "<script>"
      true
    end)
  end
end
