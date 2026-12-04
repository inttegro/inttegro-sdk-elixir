defmodule Inttegro.Promotions.Schedule do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:starts_at, :ends_at, :visibility]
  defstruct [:starts_at, :ends_at, :visibility]
  @type t :: %__MODULE__{starts_at: DateTime.t(), ends_at: DateTime.t(), visibility: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{
      starts_at: Inttegro.Offers.datetime(Map.fetch!(map, "starts_at")),
      ends_at: Inttegro.Offers.datetime(Map.fetch!(map, "ends_at")),
      visibility: Map.fetch!(map, "visibility")
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.ScheduleParams do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:starts_at, :visibility]
  defstruct [:starts_at, :ends_at, :visibility]

  @type t :: %__MODULE__{
          starts_at: DateTime.t() | String.t(),
          ends_at: DateTime.t() | String.t() | nil,
          visibility: String.t()
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: struct!(__MODULE__, Inttegro.Offers.atomize_known_keys(map, __struct__()))

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.Activation do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:mode]
  defstruct [:mode]
  @type t :: %__MODULE__{mode: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{mode: Map.fetch!(map, "mode")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.ScheduleAdjustment do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:id, :previous_ends_at, :ends_at, :direction, :created_at]
  defstruct [:id, :previous_ends_at, :ends_at, :direction, :created_at, :reason]

  @type t :: %__MODULE__{
          id: String.t(),
          previous_ends_at: DateTime.t(),
          ends_at: DateTime.t(),
          direction: String.t(),
          created_at: DateTime.t(),
          reason: String.t() | nil
        }

  def from_map(map),
    do: %__MODULE__{
      id: Map.fetch!(map, "id"),
      previous_ends_at: Inttegro.Offers.datetime(Map.fetch!(map, "previous_ends_at")),
      ends_at: Inttegro.Offers.datetime(Map.fetch!(map, "ends_at")),
      direction: Map.fetch!(map, "direction"),
      created_at: Inttegro.Offers.datetime(Map.fetch!(map, "created_at")),
      reason: map["reason"]
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.Promotion do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:id, :type, :profile, :schedule, :activation, :priority, :status, :created_at]
  defstruct [
    :id,
    :type,
    :profile,
    :schedule,
    :activation,
    :priority,
    :status,
    :created_at,
    :coupon,
    :discount,
    :custom_data,
    :updated_at,
    :first_activated_at,
    :activated_at,
    :deactivated_at,
    :schedule_adjustments,
    :archived_at
  ]

  @type t :: %__MODULE__{
          id: String.t(),
          type: String.t(),
          profile: Inttegro.Offers.Profile.t(),
          schedule: Inttegro.Promotions.Schedule.t(),
          activation: Inttegro.Promotions.Activation.t(),
          priority: integer(),
          status: String.t(),
          created_at: DateTime.t(),
          coupon: Inttegro.Offers.TargetReference.t() | nil,
          discount: Inttegro.Offers.TargetReference.t() | nil,
          custom_data: map() | nil,
          updated_at: DateTime.t() | nil,
          first_activated_at: DateTime.t() | nil,
          activated_at: DateTime.t() | nil,
          deactivated_at: DateTime.t() | nil,
          schedule_adjustments: [Inttegro.Promotions.ScheduleAdjustment.t()] | nil,
          archived_at: DateTime.t() | nil
        }
  def from_map(map) do
    %__MODULE__{
      id: Map.fetch!(map, "id"),
      type: Map.fetch!(map, "type"),
      profile: Inttegro.Offers.Profile.from_map(Map.fetch!(map, "profile")),
      schedule: Inttegro.Promotions.Schedule.from_map(Map.fetch!(map, "schedule")),
      activation: Inttegro.Promotions.Activation.from_map(Map.fetch!(map, "activation")),
      priority: Map.fetch!(map, "priority"),
      status: Map.fetch!(map, "status"),
      created_at: Inttegro.Offers.datetime(Map.fetch!(map, "created_at")),
      coupon: if(map["coupon"], do: Inttegro.Offers.TargetReference.from_map(map["coupon"])),
      discount:
        if(map["discount"], do: Inttegro.Offers.TargetReference.from_map(map["discount"])),
      custom_data: map["custom_data"],
      updated_at: Inttegro.Offers.datetime(map["updated_at"]),
      first_activated_at: Inttegro.Offers.datetime(map["first_activated_at"]),
      activated_at: Inttegro.Offers.datetime(map["activated_at"]),
      deactivated_at: Inttegro.Offers.datetime(map["deactivated_at"]),
      schedule_adjustments:
        if(map["schedule_adjustments"],
          do:
            Enum.map(
              map["schedule_adjustments"],
              &Inttegro.Promotions.ScheduleAdjustment.from_map/1
            )
        ),
      archived_at: Inttegro.Offers.datetime(map["archived_at"])
    }
  end

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.CreateRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:type, :profile, :schedule, :activation, :priority]
  defstruct [:type, :profile, :schedule, :activation, :priority, :coupon, :discount, :custom_data]

  @type t :: %__MODULE__{
          type: String.t(),
          profile: Inttegro.Offers.Profile.t(),
          schedule: Inttegro.Promotions.ScheduleParams.t(),
          activation: Inttegro.Promotions.Activation.t(),
          priority: integer(),
          coupon: Inttegro.Offers.TargetReference.t() | nil,
          discount: Inttegro.Offers.TargetReference.t() | nil,
          custom_data: map() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map) do
    %__MODULE__{
      type: Map.fetch!(map, "type"),
      profile: Inttegro.Offers.Profile.from_map(Map.fetch!(map, "profile")),
      schedule: Inttegro.Promotions.ScheduleParams.from_map(Map.fetch!(map, "schedule")),
      activation: Inttegro.Promotions.Activation.from_map(Map.fetch!(map, "activation")),
      priority: Map.fetch!(map, "priority"),
      coupon: if(map["coupon"], do: Inttegro.Offers.TargetReference.from_map(map["coupon"])),
      discount:
        if(map["discount"], do: Inttegro.Offers.TargetReference.from_map(map["discount"])),
      custom_data: map["custom_data"]
    }
  end

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.LookupRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:promo_id]
  defstruct [:promo_id]
  @type t :: %__MODULE__{promo_id: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{promo_id: Map.fetch!(map, "promo_id")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.ActionRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:promo_id]
  defstruct [:promo_id]
  @type t :: %__MODULE__{promo_id: String.t()}
  def new!(attrs), do: struct!(__MODULE__, attrs)
  def from_map(map), do: %__MODULE__{promo_id: Map.fetch!(map, "promo_id")}
  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.UpdateRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:promo_id]
  defstruct [:promo_id, :profile, :schedule, :activation, :priority, :custom_data]

  @type t :: %__MODULE__{
          promo_id: String.t(),
          profile: Inttegro.Offers.Profile.t() | nil,
          schedule: Inttegro.Promotions.ScheduleParams.t() | nil,
          activation: Inttegro.Promotions.Activation.t() | nil,
          priority: integer() | nil,
          custom_data: map() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map) do
    %__MODULE__{
      promo_id: Map.fetch!(map, "promo_id"),
      profile: if(map["profile"], do: Inttegro.Offers.Profile.from_map(map["profile"])),
      schedule:
        if(map["schedule"], do: Inttegro.Promotions.ScheduleParams.from_map(map["schedule"])),
      activation:
        if(map["activation"], do: Inttegro.Promotions.Activation.from_map(map["activation"])),
      priority: map["priority"],
      custom_data: map["custom_data"]
    }
  end

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.AdjustScheduleRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:promo_id, :ends_at]
  defstruct [:promo_id, :ends_at, :reason]

  @type t :: %__MODULE__{
          promo_id: String.t(),
          ends_at: DateTime.t() | String.t(),
          reason: String.t() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{
      promo_id: Map.fetch!(map, "promo_id"),
      ends_at: Map.fetch!(map, "ends_at"),
      reason: map["reason"]
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.PageRequest do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :request)
  @enforce_keys [:page_number]
  defstruct [:page_number, :page_size, :include_targets, :target_type, :target_id]

  @type t :: %__MODULE__{
          page_number: non_neg_integer(),
          page_size: pos_integer() | nil,
          include_targets: boolean() | nil,
          target_type: String.t() | nil,
          target_id: String.t() | nil
        }
  def new!(attrs), do: struct!(__MODULE__, attrs)

  def from_map(map),
    do: %__MODULE__{
      page_number: Map.fetch!(map, "page_number"),
      page_size: map["page_size"],
      include_targets: map["include_targets"],
      target_type: map["target_type"],
      target_id: map["target_id"]
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end

defmodule Inttegro.Promotions.Page do
  @moduledoc Inttegro.Docs.module_doc(__MODULE__, :model)
  @enforce_keys [:number, :size, :promos, :coupons, :discounts]
  defstruct [:number, :size, :promos, :coupons, :discounts]

  @type t :: %__MODULE__{
          number: non_neg_integer(),
          size: non_neg_integer(),
          promos: [Inttegro.Promotions.Promotion.t()],
          coupons: [Inttegro.Coupons.Coupon.t()],
          discounts: [Inttegro.Discounts.Discount.t()]
        }
  def from_map(map),
    do: %__MODULE__{
      number: Map.fetch!(map, "number"),
      size: Map.fetch!(map, "size"),
      promos: Enum.map(Map.fetch!(map, "promos"), &Inttegro.Promotions.Promotion.from_map/1),
      coupons: Enum.map(Map.fetch!(map, "coupons"), &Inttegro.Coupons.Coupon.from_map/1),
      discounts: Enum.map(Map.fetch!(map, "discounts"), &Inttegro.Discounts.Discount.from_map/1)
    }

  def to_map(value), do: Inttegro.Offers.encode_struct(value)
end
