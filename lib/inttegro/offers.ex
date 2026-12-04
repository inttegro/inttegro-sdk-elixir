defmodule Inttegro.Offers do
  @moduledoc """
  Shared value types used by coupons, discounts, and promotions.

  These types preserve the offer profile and target-reference shapes used by
  the Commerce API while keeping each resource's requests strongly typed.
  """

  def encode_struct(value) do
    value
    |> Map.from_struct()
    |> Enum.reject(fn {_key, item} -> is_nil(item) end)
    |> Map.new(fn {key, item} -> {Atom.to_string(key), Inttegro.Codec.encode(item)} end)
  end

  def datetime(nil), do: nil
  def datetime(value), do: Inttegro.Codec.decode_timestamp(value)

  def atomize_known_keys(map, struct) do
    known_keys = struct |> Map.from_struct() |> Map.keys() |> MapSet.new()

    Map.new(map, fn {key, value} ->
      atom_key = String.to_existing_atom(key)
      if MapSet.member?(known_keys, atom_key), do: {atom_key, value}, else: {key, value}
    end)
  end
end

defmodule Inttegro.Offers.Profile do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:name]
  defstruct [:name, :about]
  @type t :: %__MODULE__{name: String.t(), about: String.t() | nil}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{name: Map.fetch!(map, "name"), about: map["about"]}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Offers.TargetReference do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:id]
  defstruct [:id]
  @type t :: %__MODULE__{id: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{id: Map.fetch!(map, "id")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end
