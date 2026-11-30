defmodule Treesongs.Sales.Throttle do
  @moduledoc "Limits how many enquiries one client may submit in a time window."
  use GenServer

  @limit 5
  @window :timer.minutes(10)

  def start_link(opts), do: GenServer.start_link(__MODULE__, opts, name: opts[:name])

  @doc "Records a submission, returning `:error` when the client is over the limit."
  def check(server \\ __MODULE__, client), do: GenServer.call(server, {:check, client})

  @impl true
  def init(opts) do
    window = opts[:window] || @window
    Process.send_after(self(), :prune, window)
    {:ok, %{hits: %{}, limit: opts[:limit] || @limit, window: window}}
  end

  @impl true
  def handle_call({:check, client}, _from, state) do
    recent = recent(Map.get(state.hits, client, []), state)

    if length(recent) >= state.limit do
      {:reply, :error, state}
    else
      {:reply, :ok, put_in(state.hits[client], [now() | recent])}
    end
  end

  @impl true
  def handle_info(:prune, state) do
    Process.send_after(self(), :prune, state.window)

    hits =
      for {client, times} <- state.hits, kept = recent(times, state), kept != [], into: %{} do
        {client, kept}
      end

    {:noreply, %{state | hits: hits}}
  end

  defp recent(times, state), do: Enum.filter(times, &(now() - &1 < state.window))
  defp now, do: System.monotonic_time(:millisecond)
end
