defmodule Inttegro.Coupons do
  @moduledoc """
  Create and manage reusable coupons for an Inttegro application.

  Coupons define a code, customer-facing profile, one or more typed benefits,
  and default promotion duration. Mutating operations accept idempotency keys.
  """
  alias Inttegro.Client

  @spec create(Client.t(), Inttegro.Coupons.CreateRequest.t(), keyword()) ::
          {:ok, Inttegro.Coupons.Coupon.t()} | {:error, Exception.t()}
  @doc "Creates a coupon and returns its current API representation."
  def create(client, request, options \\ []),
    do: resource(client, "/coupons/create", "coupons.create", request, options)

  @spec lookup(Client.t(), Inttegro.Coupons.LookupRequest.t(), keyword()) ::
          {:ok, Inttegro.Coupons.Coupon.t()} | {:error, Exception.t()}
  @doc "Retrieves a coupon by its stable resource ID."
  def lookup(client, request, options \\ []),
    do: resource(client, "/coupons/lookup", "coupons.lookup", request, options)

  @spec update(Client.t(), Inttegro.Coupons.UpdateRequest.t(), keyword()) ::
          {:ok, Inttegro.Coupons.Coupon.t()} | {:error, Exception.t()}
  @doc "Updates the mutable profile and promotion defaults of a coupon."
  def update(client, request, options \\ []),
    do: resource(client, "/coupons/update", "coupons.update", request, options)

  @spec page(Client.t(), Inttegro.Coupons.PageRequest.t(), keyword()) ::
          {:ok, Inttegro.Coupons.Page.t()} | {:error, Exception.t()}
  @doc "Returns a page of coupons in API order."
  def page(client, request, options \\ []) do
    with {:ok, value} <-
           Client.request(
             client,
             "POST",
             "/coupons/page",
             Inttegro.Codec.encode(request),
             options,
             "coupons.page",
             "page",
             true
           ) do
      {:ok, Inttegro.Coupons.Page.from_map(value)}
    end
  end

  @spec archive(Client.t(), Inttegro.Coupons.ActionRequest.t(), keyword()) ::
          {:ok, Inttegro.Coupons.Coupon.t()} | {:error, Exception.t()}
  @doc "Archives a coupon while preserving its historical references."
  def archive(client, request, options \\ []),
    do: resource(client, "/coupons/archive", "coupons.archive", request, options)

  defp resource(client, path, operation, request, options) do
    with {:ok, value} <-
           Client.request(
             client,
             "POST",
             path,
             Inttegro.Codec.encode(request),
             options,
             operation,
             "coupon",
             true
           ) do
      {:ok, Inttegro.Coupons.Coupon.from_map(value)}
    end
  end
end
