defmodule Inttegro.Discounts do
  @moduledoc """
  Create and manage rule-based discounts for an Inttegro application.

  Discounts combine typed eligibility conditions, catalog targets, and a
  monetary or percentage benefit. Mutating operations accept idempotency keys.
  """
  alias Inttegro.Client

  for {name, path} <- [
        create: "/discounts/create",
        lookup: "/discounts/lookup",
        update: "/discounts/update",
        archive: "/discounts/archive"
      ] do
    request =
      Module.concat(
        Inttegro.Discounts,
        name |> Atom.to_string() |> Macro.camelize() |> then(&"#{&1}Request")
      )

    @spec unquote(name)(Client.t(), unquote(request).t(), keyword()) ::
            {:ok, Inttegro.Discounts.Discount.t()} | {:error, Exception.t()}
    @doc "Calls the #{name} discount operation and returns the current discount."
    def unquote(name)(client, request, options \\ []) do
      with {:ok, value} <-
             Client.request(
               client,
               "POST",
               unquote(path),
               Inttegro.Codec.encode(request),
               options,
               "discounts.#{unquote(name)}",
               "discount",
               true
             ) do
        {:ok, Inttegro.Discounts.Discount.from_map(value)}
      end
    end
  end

  @spec page(Client.t(), Inttegro.Discounts.PageRequest.t(), keyword()) ::
          {:ok, Inttegro.Discounts.Page.t()} | {:error, Exception.t()}
  @doc "Returns a page of discounts in API order."
  def page(client, request, options \\ []) do
    with {:ok, value} <-
           Client.request(
             client,
             "POST",
             "/discounts/page",
             Inttegro.Codec.encode(request),
             options,
             "discounts.page",
             "page",
             true
           ) do
      {:ok, Inttegro.Discounts.Page.from_map(value)}
    end
  end
end
