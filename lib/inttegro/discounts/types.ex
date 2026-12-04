defmodule Inttegro.Discounts.ConditionParams do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:amount]
  defstruct [:amount]
  @type t :: %__MODULE__{amount: Inttegro.Money.AmountParams.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{
      amount:
        Inttegro.Money.AmountParams.from_map(get_in(map, ["minimum_order_amount", "amount"]))
    }

  def to_map(value),
    do: %{
      "type" => "minimum_order_amount",
      "minimum_order_amount" => %{"amount" => Inttegro.Codec.encode(value.amount)}
    }
end

defmodule Inttegro.Discounts.AppliesTo do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:type]
  defstruct [:type, :line_item_type, :product_type, :product, :bundle]

  @type t :: %__MODULE__{
          type: String.t(),
          line_item_type: map() | nil,
          product_type: map() | nil,
          product: map() | nil,
          bundle: map() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: struct!(__MODULE__, Inttegro.Offers.atomize_known_keys(map, __struct__()))

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.BenefitParams do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:type]
  defstruct [:type, :percent_off, :amount_off]
  @type t :: %__MODULE__{type: String.t(), percent_off: map() | nil, amount_off: map() | nil}
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: struct!(__MODULE__, Inttegro.Offers.atomize_known_keys(map, __struct__()))

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.Condition do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:amount]
  defstruct [:amount]
  @type t :: %__MODULE__{amount: Inttegro.Money.Amount.t()}

  def from_map(map),
    do: %__MODULE__{
      amount: Inttegro.Money.Amount.from_map(get_in(map, ["minimum_order_amount", "amount"]))
    }

  def to_map(value),
    do: %{
      "type" => "minimum_order_amount",
      "minimum_order_amount" => %{"amount" => Inttegro.Codec.encode(value.amount)}
    }
end

defmodule Inttegro.Discounts.Benefit do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:type]
  defstruct [:type, :percent_off, :amount_off]
  @type t :: %__MODULE__{type: String.t(), percent_off: map() | nil, amount_off: map() | nil}
  def from_map(map),
    do: struct!(__MODULE__, Inttegro.Offers.atomize_known_keys(map, __struct__()))

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.Discount do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:id, :profile, :conditions, :applies_to, :benefit, :active, :created_at]
  defstruct [
    :id,
    :profile,
    :conditions,
    :applies_to,
    :benefit,
    :active,
    :created_at,
    :reference,
    :custom_data,
    :updated_at,
    :archived_at
  ]

  @type t :: %__MODULE__{
          id: String.t(),
          profile: Inttegro.Offers.Profile.t(),
          conditions: [Inttegro.Discounts.Condition.t()],
          applies_to: [Inttegro.Discounts.AppliesTo.t()],
          benefit: Inttegro.Discounts.Benefit.t(),
          active: boolean(),
          created_at: DateTime.t(),
          reference: String.t() | nil,
          custom_data: map() | nil,
          updated_at: DateTime.t() | nil,
          archived_at: DateTime.t() | nil
        }
  def from_map(map) do
    %__MODULE__{
      id: Map.fetch!(map, "id"),
      profile: Inttegro.Offers.Profile.from_map(Map.fetch!(map, "profile")),
      conditions:
        Enum.map(Map.fetch!(map, "conditions"), &Inttegro.Discounts.Condition.from_map/1),
      applies_to:
        Enum.map(Map.fetch!(map, "applies_to"), &Inttegro.Discounts.AppliesTo.from_map/1),
      benefit: Inttegro.Discounts.Benefit.from_map(Map.fetch!(map, "benefit")),
      active: Map.fetch!(map, "active"),
      created_at: Inttegro.Offers.datetime(Map.fetch!(map, "created_at")),
      reference: map["reference"],
      custom_data: map["custom_data"],
      updated_at: Inttegro.Offers.datetime(map["updated_at"]),
      archived_at: Inttegro.Offers.datetime(map["archived_at"])
    }
  end

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.CreateRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:profile, :conditions, :applies_to, :benefit]
  defstruct [:profile, :conditions, :applies_to, :benefit, :reference, :custom_data]

  @type t :: %__MODULE__{
          profile: Inttegro.Offers.Profile.t(),
          conditions: [Inttegro.Discounts.ConditionParams.t()],
          applies_to: [Inttegro.Discounts.AppliesTo.t()],
          benefit: Inttegro.Discounts.BenefitParams.t(),
          reference: String.t() | nil,
          custom_data: map() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map) do
    %__MODULE__{
      profile: Inttegro.Offers.Profile.from_map(Map.fetch!(map, "profile")),
      conditions:
        Enum.map(Map.fetch!(map, "conditions"), &Inttegro.Discounts.ConditionParams.from_map/1),
      applies_to:
        Enum.map(Map.fetch!(map, "applies_to"), &Inttegro.Discounts.AppliesTo.from_map/1),
      benefit: Inttegro.Discounts.BenefitParams.from_map(Map.fetch!(map, "benefit")),
      reference: map["reference"],
      custom_data: map["custom_data"]
    }
  end

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.LookupRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:discount_id]
  defstruct [:discount_id]
  @type t :: %__MODULE__{discount_id: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{discount_id: Map.fetch!(map, "discount_id")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.AssignCatalogTarget do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:type, :id]
  defstruct [:type, :id]
  @type t :: %__MODULE__{type: String.t(), id: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{type: Map.fetch!(map, "type"), id: Map.fetch!(map, "id")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.UpdateRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:discount_id]
  defstruct [:discount_id, :profile, :reference, :assign_catalog_target]

  @type t :: %__MODULE__{
          discount_id: String.t(),
          profile: Inttegro.Offers.Profile.t() | nil,
          reference: String.t() | nil,
          assign_catalog_target: Inttegro.Discounts.AssignCatalogTarget.t() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map) do
    %__MODULE__{
      discount_id: Map.fetch!(map, "discount_id"),
      profile: if(map["profile"], do: Inttegro.Offers.Profile.from_map(map["profile"])),
      reference: map["reference"],
      assign_catalog_target:
        if(map["assign_catalog_target"],
          do: Inttegro.Discounts.AssignCatalogTarget.from_map(map["assign_catalog_target"])
        )
    }
  end

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.ArchiveRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:discount_id]
  defstruct [:discount_id]
  @type t :: %__MODULE__{discount_id: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{discount_id: Map.fetch!(map, "discount_id")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.PageRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:page_number]
  defstruct [:page_number, :page_size]
  @type t :: %__MODULE__{page_number: non_neg_integer(), page_size: pos_integer() | nil}
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{page_number: Map.fetch!(map, "page_number"), page_size: map["page_size"]}

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Discounts.Page do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:number, :size, :discounts]
  defstruct [:number, :size, :discounts]

  @type t :: %__MODULE__{
          number: non_neg_integer(),
          size: non_neg_integer(),
          discounts: [Inttegro.Discounts.Discount.t()]
        }
  def from_map(map),
    do: %__MODULE__{
      number: Map.fetch!(map, "number"),
      size: Map.fetch!(map, "size"),
      discounts: Enum.map(Map.fetch!(map, "discounts"), &Inttegro.Discounts.Discount.from_map/1)
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end
