defmodule Inttegro.Coupons.PercentOffBenefitParams do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:percentage]
  defstruct [:percentage]
  @type t :: %__MODULE__{percentage: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{percentage: get_in(map, ["percent_off", "percentage"])}

  def to_map(value),
    do: %{"type" => "percent_off", "percent_off" => %{"percentage" => value.percentage}}
end

defmodule Inttegro.Coupons.AmountOffBenefitParams do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:amount]
  defstruct [:amount]
  @type t :: %__MODULE__{amount: Inttegro.Money.AmountParams.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{
      amount: Inttegro.Money.AmountParams.from_map(get_in(map, ["amount_off", "amount"]))
    }

  def to_map(value),
    do: %{
      "type" => "amount_off",
      "amount_off" => %{"amount" => Inttegro.Codec.encode(value.amount)}
    }
end

defmodule Inttegro.Coupons.PercentOffBenefit do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:percentage]
  defstruct [:percentage]
  @type t :: %__MODULE__{percentage: String.t()}

  def from_map(map),
    do: %__MODULE__{percentage: get_in(map, ["percent_off", "percentage"])}

  def to_map(value),
    do: %{"type" => "percent_off", "percent_off" => %{"percentage" => value.percentage}}
end

defmodule Inttegro.Coupons.AmountOffBenefit do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:amount]
  defstruct [:amount]
  @type t :: %__MODULE__{amount: Inttegro.Money.Amount.t()}

  def from_map(map),
    do: %__MODULE__{
      amount: Inttegro.Money.Amount.from_map(get_in(map, ["amount_off", "amount"]))
    }

  def to_map(value),
    do: %{
      "type" => "amount_off",
      "amount_off" => %{"amount" => Inttegro.Codec.encode(value.amount)}
    }
end

defmodule Inttegro.Coupons.PromoDefaults do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:duration_value]
  defstruct duration_value: nil, duration_unit: "day"
  @type t :: %__MODULE__{duration_value: non_neg_integer(), duration_unit: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map) do
    duration = Map.fetch!(map, "duration")

    %__MODULE__{
      duration_value: Map.fetch!(duration, "value"),
      duration_unit: Map.fetch!(duration, "unit")
    }
  end

  def to_map(value),
    do: %{"duration" => %{"value" => value.duration_value, "unit" => value.duration_unit}}
end

defmodule Inttegro.Coupons.Coupon do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:id, :code, :profile, :active, :benefits, :promo_defaults, :created_at]
  defstruct [
    :id,
    :code,
    :profile,
    :active,
    :benefits,
    :promo_defaults,
    :created_at,
    :reference,
    :custom_data,
    :updated_at,
    :archived_at
  ]

  @type t :: %__MODULE__{
          id: String.t(),
          code: String.t(),
          profile: Inttegro.Offers.Profile.t(),
          active: boolean(),
          benefits: [
            Inttegro.Coupons.PercentOffBenefit.t() | Inttegro.Coupons.AmountOffBenefit.t()
          ],
          promo_defaults: Inttegro.Coupons.PromoDefaults.t(),
          created_at: DateTime.t(),
          reference: String.t() | nil,
          custom_data: map() | nil,
          updated_at: DateTime.t() | nil,
          archived_at: DateTime.t() | nil
        }
  def from_map(map) do
    %__MODULE__{
      id: Map.fetch!(map, "id"),
      code: Map.fetch!(map, "code"),
      profile: Inttegro.Offers.Profile.from_map(Map.fetch!(map, "profile")),
      active: Map.fetch!(map, "active"),
      benefits:
        Enum.map(Map.fetch!(map, "benefits"), fn benefit ->
          case Map.fetch!(benefit, "type") do
            "percent_off" -> Inttegro.Coupons.PercentOffBenefit.from_map(benefit)
            "amount_off" -> Inttegro.Coupons.AmountOffBenefit.from_map(benefit)
          end
        end),
      promo_defaults: Inttegro.Coupons.PromoDefaults.from_map(Map.fetch!(map, "promo_defaults")),
      created_at: Inttegro.Offers.datetime(Map.fetch!(map, "created_at")),
      reference: map["reference"],
      custom_data: map["custom_data"],
      updated_at: Inttegro.Offers.datetime(map["updated_at"]),
      archived_at: Inttegro.Offers.datetime(map["archived_at"])
    }
  end

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Coupons.CreateRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:code, :profile, :benefits, :promo_defaults]
  defstruct [:code, :profile, :benefits, :promo_defaults, :reference, :custom_data]

  @type t :: %__MODULE__{
          code: String.t(),
          profile: Inttegro.Offers.Profile.t(),
          benefits: [
            Inttegro.Coupons.PercentOffBenefitParams.t()
            | Inttegro.Coupons.AmountOffBenefitParams.t()
          ],
          promo_defaults: Inttegro.Coupons.PromoDefaults.t(),
          reference: String.t() | nil,
          custom_data: map() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{
      code: Map.fetch!(map, "code"),
      profile: Inttegro.Offers.Profile.from_map(Map.fetch!(map, "profile")),
      benefits:
        Enum.map(Map.fetch!(map, "benefits"), fn benefit ->
          case Map.fetch!(benefit, "type") do
            "percent_off" -> Inttegro.Coupons.PercentOffBenefitParams.from_map(benefit)
            "amount_off" -> Inttegro.Coupons.AmountOffBenefitParams.from_map(benefit)
          end
        end),
      promo_defaults: Inttegro.Coupons.PromoDefaults.from_map(Map.fetch!(map, "promo_defaults")),
      reference: map["reference"],
      custom_data: map["custom_data"]
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Coupons.LookupRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:coupon_id]
  defstruct [:coupon_id]
  @type t :: %__MODULE__{coupon_id: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{coupon_id: Map.fetch!(map, "coupon_id")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Coupons.ActionRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:coupon_id]
  defstruct [:coupon_id]
  @type t :: %__MODULE__{coupon_id: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{coupon_id: Map.fetch!(map, "coupon_id")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Coupons.UpdateRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:coupon_id]
  defstruct [:coupon_id, :profile, :reference, :promo_defaults]

  @type t :: %__MODULE__{
          coupon_id: String.t(),
          profile: Inttegro.Offers.Profile.t() | nil,
          reference: String.t() | nil,
          promo_defaults: Inttegro.Coupons.PromoDefaults.t() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{
      coupon_id: Map.fetch!(map, "coupon_id"),
      profile: if(map["profile"], do: Inttegro.Offers.Profile.from_map(map["profile"])),
      reference: map["reference"],
      promo_defaults:
        if(map["promo_defaults"],
          do: Inttegro.Coupons.PromoDefaults.from_map(map["promo_defaults"])
        )
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Coupons.PageRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:page_number]
  defstruct [:page_number, :page_size]
  @type t :: %__MODULE__{page_number: non_neg_integer(), page_size: pos_integer() | nil}
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{page_number: Map.fetch!(map, "page_number"), page_size: map["page_size"]}

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Coupons.Page do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:number, :size, :coupons]
  defstruct [:number, :size, :coupons]

  @type t :: %__MODULE__{
          number: non_neg_integer(),
          size: non_neg_integer(),
          coupons: [Inttegro.Coupons.Coupon.t()]
        }
  def from_map(map),
    do: %__MODULE__{
      number: Map.fetch!(map, "number"),
      size: Map.fetch!(map, "size"),
      coupons: Enum.map(Map.fetch!(map, "coupons"), &Inttegro.Coupons.Coupon.from_map/1)
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end
