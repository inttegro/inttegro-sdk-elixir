defmodule Inttegro.Promotions do
  @moduledoc """
  Schedule and control coupon or discount promotions.

  Promotions bind an offer target to a customer-facing profile, visibility,
  activation mode, priority, and time window. Mutations accept idempotency keys.
  """
  alias Inttegro.Client

  @operations [
    create: {"/promos/create", Inttegro.Promotions.CreateRequest},
    lookup: {"/promos/lookup", Inttegro.Promotions.LookupRequest},
    update: {"/promos/update", Inttegro.Promotions.UpdateRequest},
    activate: {"/promos/activate", Inttegro.Promotions.ActionRequest},
    deactivate: {"/promos/deactivate", Inttegro.Promotions.ActionRequest},
    adjust_schedule: {"/promos/adjust_schedule", Inttegro.Promotions.AdjustScheduleRequest},
    archive: {"/promos/archive", Inttegro.Promotions.ActionRequest}
  ]

  for {name, {path, request}} <- @operations do
    @spec unquote(name)(Client.t(), unquote(request).t(), keyword()) ::
            {:ok, Inttegro.Promotions.Promotion.t()} | {:error, Exception.t()}
    @doc "Calls the #{name} promotion operation and returns the current promotion."
    def unquote(name)(client, request, options \\ []) do
      with {:ok, value} <-
             Client.request(
               client,
               "POST",
               unquote(path),
               Inttegro.Codec.encode(request),
               options,
               "promos.#{unquote(name)}",
               "promo",
               true
             ) do
        {:ok, Inttegro.Promotions.Promotion.from_map(value)}
      end
    end
  end

  @spec page(Client.t(), Inttegro.Promotions.PageRequest.t(), keyword()) ::
          {:ok, Inttegro.Promotions.Page.t()} | {:error, Exception.t()}
  @doc "Returns a page of promotions and optional expanded offer targets."
  def page(client, request, options \\ []) do
    with {:ok, value} <-
           Client.request(
             client,
             "POST",
             "/promos/page",
             Inttegro.Codec.encode(request),
             options,
             "promos.page",
             "page",
             true
           ) do
      {:ok, Inttegro.Promotions.Page.from_map(value)}
    end
  end
end
