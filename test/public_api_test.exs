defmodule Inttegro.PublicAPITest do
  use ExUnit.Case, async: true

  test "client and typed values are available" do
    client = Inttegro.Client.new!("sk_test_example")
    assert %Inttegro.Client{} = client

    assert %Inttegro.Money.AmountParams{value: 5_000} =
             Inttegro.Money.AmountParams.new!(currency: :ghs, value: 5_000)
  end

  test "offer requests preserve typed wire shapes" do
    profile = Inttegro.Offers.Profile.new!(name: "Launch offer")

    coupon =
      Inttegro.Coupons.CreateRequest.new!(
        code: "WELCOME10",
        profile: profile,
        benefits: [Inttegro.Coupons.PercentOffBenefitParams.new!(percentage: "10")],
        promo_defaults: Inttegro.Coupons.PromoDefaults.new!(duration_value: 30)
      )

    discount =
      Inttegro.Discounts.CreateRequest.new!(
        profile: profile,
        conditions: [],
        applies_to: [Inttegro.Discounts.AppliesTo.new!(type: "order")],
        benefit:
          Inttegro.Discounts.BenefitParams.new!(
            type: "percent_off",
            percent_off: %{"percentage" => "15"}
          )
      )

    promotion =
      Inttegro.Promotions.CreateRequest.new!(
        type: "coupon",
        profile: profile,
        schedule:
          Inttegro.Promotions.ScheduleParams.new!(
            starts_at: ~U[2026-12-04 00:00:00Z],
            visibility: "public"
          ),
        activation: Inttegro.Promotions.Activation.new!(mode: "automatic"),
        priority: 10,
        coupon: Inttegro.Offers.TargetReference.new!(id: "co_123")
      )

    assert get_in(Inttegro.Codec.encode(coupon), ["promo_defaults", "duration", "unit"]) ==
             "day"

    assert get_in(Inttegro.Codec.encode(discount), ["applies_to", Access.at(0), "type"]) ==
             "order"

    assert Inttegro.Codec.encode(promotion)["type"] == "coupon"
    assert Inttegro.Codec.encode(promotion)["coupon"] == %{"id" => "co_123"}

    assert %Inttegro.Coupons.PercentOffBenefitParams{} =
             coupon
             |> Inttegro.Codec.encode()
             |> Inttegro.Coupons.CreateRequest.from_map()
             |> Map.fetch!(:benefits)
             |> List.first()

    assert %Inttegro.Discounts.BenefitParams{} =
             discount
             |> Inttegro.Codec.encode()
             |> Inttegro.Discounts.CreateRequest.from_map()
             |> Map.fetch!(:benefit)

    assert %Inttegro.Promotions.ScheduleParams{} =
             promotion
             |> Inttegro.Codec.encode()
             |> Inttegro.Promotions.CreateRequest.from_map()
             |> Map.fetch!(:schedule)
  end

  test "OTP purposes encode to their closed wire values" do
    assert Inttegro.Otp.Purpose.encode(:sign_in) == "sign_in"
    assert Inttegro.Otp.Purpose.decode("payment_confirmation") == :payment_confirmation
  end

  test "operating policy selections preserve their public wire shapes" do
    named = Inttegro.OperatingPolicies.SelectionByID.new!(id: "op_123")
    assert Inttegro.Codec.encode(named) == %{"id" => "op_123"}

    inline =
      Inttegro.OperatingPolicies.InlineSelection.new!(
        capabilities: Inttegro.OperatingPolicies.CapabilitiesInput.new!()
      )

    assert Inttegro.Codec.encode(inline) == %{"capabilities" => %{}}

    request = Inttegro.Apps.CreateApplicationRequest.new!(name: "Child", operating_policy: named)
    assert Inttegro.Codec.encode(request)["operating_policy"] == %{"id" => "op_123"}
  end

  test "balance transactions expose caller-safe allocation summaries" do
    transaction =
      Inttegro.BalanceTransactions.BalanceTransaction.from_map(%{
        "id" => "bt_1",
        "type" => "payment",
        "payment_id" => "py_1",
        "order_id" => "or_1",
        "amount" => %{
          "available" => 1_500,
          "currency" => "ghs",
          "pending" => 1_000,
          "spent" => 0,
          "value" => 2_500
        },
        "available_amount" => %{"currency" => "ghs", "value" => 1_500},
        "pending_amount" => %{"currency" => "ghs", "value" => 1_000},
        "spent_amount" => %{"currency" => "ghs", "value" => 0},
        "allocations" => [
          %{
            "id" => "bta_1",
            "type" => "payout",
            "status" => "pending",
            "payout" => %{
              "id" => "po_1",
              "amount" => %{"currency" => "ghs", "value" => 1_000}
            },
            "created_at" => "2026-09-07T00:01:00Z",
            "updated_at" => "2026-09-07T00:01:00Z"
          }
        ],
        "created_at" => "2026-09-07T00:00:00Z"
      })

    assert transaction.available_amount.value == 1_500
    assert transaction.amount.available == 1_500
    assert transaction.amount.spent == 0

    assert [%{type: :payout, status: :pending, payout: %{id: "po_1"}}] =
             transaction.allocations
  end

  test "wire envelopes are unwrapped into domain values" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{
        "app" => %{
          "id" => "app_test",
          "name" => "Test",
          "created_at" => "2026-09-07T00:00:00Z",
          "capabilities" => %{}
        }
      })
    end)

    http = Req.new(base_url: "https://api.inttegro.test", plug: {Req.Test, __MODULE__})
    client = Inttegro.Client.new!("sk_test_example", http: http)
    assert {:ok, %Inttegro.Apps.Application{id: "app_test"}} = Inttegro.Apps.lookup(client)
  end

  test "error reports encode with the shared camel-case schema" do
    report = %Inttegro.Telemetry.ErrorReport{
      schema_version: 1,
      event_id: "event_test",
      occurred_at: "2026-09-07T00:00:00Z",
      severity: "error",
      category: "api",
      operation: "orders.lookup",
      sdk: %Inttegro.Telemetry.SDKContext{language: "elixir", version: "0.2.0"},
      http: %Inttegro.Telemetry.HTTPContext{
        method: "POST",
        route: "/orders/lookup",
        server_address: "https://api.inttegro.com",
        status_code: 500,
        request_id: "request_test",
        duration_ms: 12
      },
      api_error: %Inttegro.Telemetry.APIErrorContext{
        type: "api",
        code: "internal_error",
        fix_code: nil
      },
      trace: nil,
      exception_type: "Inttegro.Errors.APIError",
      fingerprint: "inttegro:elixir:orders.lookup:api:500"
    }

    payload = Jason.encode!(report)
    assert payload =~ ~s("schemaVersion":1)
    assert payload =~ ~s("serverAddress":"https://api.inttegro.com")
    refute payload =~ "schema_version"
  end

  test "domain values live in their owning namespaces" do
    assert Code.ensure_loaded?(Inttegro.Files.File)
    assert Code.ensure_loaded?(Inttegro.Orders.Order)
    assert Code.ensure_loaded?(Inttegro.Orders.Address)
    assert Code.ensure_loaded?(Inttegro.PaymentMethods.PaymentMethod)
    assert Code.ensure_loaded?(Inttegro.Payments.Attempt)

    refute Code.ensure_loaded?(Inttegro.File)
    refute Code.ensure_loaded?(Inttegro.Order)
    refute Code.ensure_loaded?(Inttegro.PaymentMethod)
    refute Code.ensure_loaded?(Inttegro.Orders.OrderAddress)
    refute Code.ensure_loaded?(Inttegro.Payments.PaymentAttempt)
  end

  test "supporting type names do not repeat their domain namespace" do
    {:ok, modules} = :application.get_key(:inttegro, :modules)

    domain_names = %{
      "BalanceTransactions" => "BalanceTransaction",
      "Balances" => "Balance",
      "BankAccounts" => "BankAccount",
      "Broadcasts" => "Broadcast",
      "Checkout" => "Checkout",
      "Chimes" => "Chime",
      "Customers" => "Customer",
      "FileLinks" => "FileLink",
      "FileReferences" => "FileReference",
      "Files" => "File",
      "FinancialAccounts" => "FinancialAccount",
      "Invoices" => "Invoice",
      "MessageTemplates" => "MessageTemplate",
      "Orders" => "Order",
      "Otp" => "OTP",
      "PaymentMethods" => "PaymentMethod",
      "Payments" => "Payment",
      "Payouts" => "Payout",
      "Prices" => "Price",
      "Products" => "Product",
      "PurchaseIntents" => "PurchaseIntent",
      "Refunds" => "Refund",
      "Schedules" => "Schedule",
      "UploadRequests" => "UploadRequest",
      "Wallets" => "Wallet"
    }

    Enum.each(modules, fn module ->
      case Module.split(module) do
        ["Inttegro", namespace, leaf] ->
          case domain_names[namespace] do
            nil ->
              :ok

            domain when leaf == domain ->
              :ok

            domain ->
              refute leaf =~ domain,
                     "#{inspect(module)} repeats the #{namespace} domain in its leaf name"
          end

        _ ->
          :ok
      end
    end)
  end

  test "balance response exposes ghs statically" do
    balance =
      Inttegro.Balances.Balance.from_map(%{
        "ghs" => %{
          "available" => %{"amount" => 1_000},
          "includes_transactions_before" => "2026-09-09T12:00:00Z",
          "pending" => %{"amount" => 200},
          "refund" => %{"amount" => 50},
          "reserved" => %{"amount" => 100}
        }
      })

    assert balance.ghs.available.amount == 1_000
    assert %DateTime{} = balance.ghs.includes_transactions_before
    assert DateTime.to_iso8601(balance.ghs.includes_transactions_before) == "2026-09-09T12:00:00Z"

    assert get_in(Inttegro.Balances.Balance.to_map(balance), [
             "ghs",
             "includes_transactions_before"
           ]) ==
             "2026-09-09T12:00:00Z"
  end

  test "purchase intent exposes nested response types" do
    intent =
      Inttegro.PurchaseIntents.PurchaseIntent.from_map(%{
        "allow_variants" => false,
        "created_at" => "2026-09-09T12:00:00Z",
        "id" => "sale_123",
        "merchant" => %{"organization_name" => "Tea House Ltd"},
        "presentation" => %{
          "buy_page" => %{
            "text" => %{"checkout_section_title" => "Support this cause"}
          }
        },
        "product" => %{
          "active" => true,
          "created_at" => "2026-09-09T11:00:00Z",
          "dimensions" => %{"digital" => %{"bytes" => 1_024}},
          "id" => "prod_123",
          "name" => "Tea guide",
          "type" => "digital"
        },
        "quantity" => %{"min" => 1},
        "status" => "active",
        "usage" => %{
          "order" => %{"created_at" => "2026-09-09T12:02:00Z", "id" => "or_123"},
          "single_use" => true
        }
      })

    assert intent.merchant.organization_name == "Tea House Ltd"
    assert intent.product.dimensions.digital.bytes == 1_024
    assert intent.usage.order.id == "or_123"
    assert intent.presentation.buy_page.text.checkout_section_title == "Support this cause"
    assert %DateTime{} = intent.created_at

    request =
      Inttegro.PurchaseIntents.CreateRequest.new!(
        quantity: Inttegro.PurchaseIntents.CreateRequestQuantity.new!(min: 1),
        presentation:
          Inttegro.PurchaseIntents.Presentation.new!(
            buy_page:
              Inttegro.PurchaseIntents.BuyPagePresentation.new!(
                text:
                  Inttegro.PurchaseIntents.BuyPageText.new!(
                    amount_field_label: "Your contribution"
                  )
              )
          )
      )

    assert get_in(Inttegro.PurchaseIntents.CreateRequest.to_map(request), [
             "presentation",
             "buy_page",
             "text",
             "amount_field_label"
           ]) == "Your contribution"

    update =
      Inttegro.PurchaseIntents.UpdateRequest.new!(
        id: "sale_123",
        presentation:
          Inttegro.PurchaseIntents.UpdatePresentation.new!(
            buy_page:
              Inttegro.PurchaseIntents.UpdateBuyPagePresentation.new!(
                text:
                  Inttegro.PurchaseIntents.UpdateBuyPageText.new!(
                    checkout_section_title:
                      Inttegro.PurchaseIntents.TextValueUpdate.set("Contribute now"),
                    amount_field_label: Inttegro.PurchaseIntents.TextValueUpdate.clear()
                  )
              )
          )
      )

    update_text =
      get_in(Inttegro.PurchaseIntents.UpdateRequest.to_map(update), [
        "presentation",
        "buy_page",
        "text"
      ])

    assert update_text["checkout_section_title"] == "Contribute now"
    assert Map.has_key?(update_text, "amount_field_label")
    assert is_nil(update_text["amount_field_label"])
    refute Map.has_key?(update_text, "primary_action_label")
  end

  test "payout settings expose known destinations statically" do
    settings =
      Inttegro.Payouts.SettingsMutation.from_map(%{
        "destinations" => %{"ghs" => "fa_123"},
        "fx_enabled" => true,
        "id" => "settings_123",
        "limits" => %{
          "amount" => %{
            "ghs" => %{
              "min" => %{"value" => 25_000},
              "max" => %{"value" => 9_999_999}
            }
          }
        }
      })

    assert settings.destinations.ghs == "fa_123"
    assert settings.fx_enabled
    assert settings.limits.amount.ghs.min.value == 25_000
    assert settings.limits.amount.ghs.max.value == 9_999_999

    assert Inttegro.Payouts.SettingsMutation.to_map(settings)["destinations"] == %{
             "ghs" => "fa_123"
           }
  end

  test "refund settlement is discriminated and contains only masked account details" do
    refund =
      Inttegro.Refunds.Refund.from_map(%{
        "created_at" => "2026-09-09T12:00:00Z",
        "id" => "rf_123",
        "line_items" => [
          %{
            "id" => "rli_123",
            "order_line_item_id" => "oli_123",
            "order_line_item" => %{
              "id" => "oli_123",
              "type" => "product",
              "quantity" => 2,
              "product" => %{"id" => "prod_123", "name" => "Premium subscription"}
            },
            "original_amount_paid" => %{"currency" => "ghs", "value" => 200},
            "refund_amount" => %{"currency" => "ghs", "value" => 100}
          }
        ],
        "order_id" => "or_123",
        "reason" => "requested_by_customer",
        "settlement" => %{
          "type" => "payment_method",
          "payment_method" => %{
            "id" => "pm_123",
            "type" => "bank_account",
            "bank_account" => %{
              "type" => "ghana_bank_account",
              "ghana_bank_account" => %{
                "account_number" => "****1234",
                "last4" => "1234"
              }
            }
          }
        },
        "status" => "pending",
        "total" => %{"currency" => "ghs", "value" => 100}
      })

    assert refund.settlement.type == :payment_method
    assert refund.settlement.payment_method.type == :bank_account

    assert refund.settlement.payment_method.bank_account.ghana_bank_account.account_number ==
             "****1234"

    assert refund.line_items |> hd() |> Map.fetch!(:order_line_item) |> Map.fetch!(:type) ==
             :product

    assert refund.line_items
           |> hd()
           |> Map.fetch!(:order_line_item)
           |> Map.fetch!(:product)
           |> Map.fetch!(:id) == "prod_123"

    assert_raise FunctionClauseError, fn ->
      Inttegro.Refunds.Settlement.from_map(%{
        "type" => "offline",
        "payment_method" => %{"id" => "pm_123"}
      })
    end

    assert_raise FunctionClauseError, fn ->
      Inttegro.Refunds.Settlement.from_map(%{"type" => "payment_method"})
    end
  end

  test "public reference modules contain meaningful documentation" do
    {:ok, modules} = :application.get_key(:inttegro, :modules)

    modules =
      Enum.filter(modules, fn module ->
        String.starts_with?(inspect(module), "Inttegro.") and
          module not in [Inttegro.Codec, Inttegro.CustomData.Validation, Inttegro.Docs]
      end)

    Enum.each(modules, fn module ->
      assert {:docs_v1, _, :elixir, _, %{"en" => module_doc}, _, _} = Code.fetch_docs(module)
      assert String.length(module_doc) >= 80, "thin documentation for #{inspect(module)}"
      refute module_doc =~ "Typed Inttegro"
      refute module_doc =~ "Operations for Inttegro"
    end)

    file_doc = module_doc(Inttegro.Files.File)
    assert file_doc =~ "storage-provider credentials"
    assert file_doc =~ "scan_status"
    assert file_doc =~ "Inttegro.Files.contents/3"
  end

  test "the root namespace contains only domain entry points" do
    {:ok, modules} = :application.get_key(:inttegro, :modules)

    root_modules =
      modules
      |> Enum.filter(&(Module.split(&1) |> length() == 2))
      |> Enum.reject(&(&1 in [Inttegro.Codec, Inttegro.Docs]))

    allowed = [
      Inttegro.Apps,
      Inttegro.BalanceTransactions,
      Inttegro.Balances,
      Inttegro.BankAccounts,
      Inttegro.Broadcasts,
      Inttegro.Checkout,
      Inttegro.ChildrenPolicies,
      Inttegro.Chimes,
      Inttegro.Client,
      Inttegro.Coupons,
      Inttegro.CustomData,
      Inttegro.CustomDataInput,
      Inttegro.CustomDataPatch,
      Inttegro.Customers,
      Inttegro.Discounts,
      Inttegro.Errors,
      Inttegro.FileLinks,
      Inttegro.FileReferences,
      Inttegro.Files,
      Inttegro.FinancialAccounts,
      Inttegro.Invoices,
      Inttegro.Keys,
      Inttegro.MessageTemplates,
      Inttegro.Money,
      Inttegro.Offers,
      Inttegro.OperatingPolicies,
      Inttegro.Orders,
      Inttegro.Otp,
      Inttegro.PaymentMethods,
      Inttegro.Payments,
      Inttegro.Payouts,
      Inttegro.Prices,
      Inttegro.Products,
      Inttegro.Promotions,
      Inttegro.PurchaseIntents,
      Inttegro.Refunds,
      Inttegro.Schedules,
      Inttegro.Shared,
      Inttegro.Specifications,
      Inttegro.Telemetry,
      Inttegro.UploadRequests,
      Inttegro.Wallets
    ]

    assert Enum.sort(root_modules) == Enum.sort(allowed)
  end

  test "every resource operation has an ExDoc entry" do
    resource_modules = [
      Inttegro.Apps,
      Inttegro.BalanceTransactions,
      Inttegro.Balances,
      Inttegro.Broadcasts,
      Inttegro.Chimes,
      Inttegro.ChildrenPolicies,
      Inttegro.Coupons,
      Inttegro.Customers,
      Inttegro.Discounts,
      Inttegro.FileLinks,
      Inttegro.FileReferences,
      Inttegro.Files,
      Inttegro.FinancialAccounts,
      Inttegro.Keys,
      Inttegro.MessageTemplates,
      Inttegro.OperatingPolicies,
      Inttegro.Orders,
      Inttegro.Otp,
      Inttegro.PaymentMethods,
      Inttegro.Payouts,
      Inttegro.Prices,
      Inttegro.Products,
      Inttegro.Promotions,
      Inttegro.PurchaseIntents,
      Inttegro.Refunds,
      Inttegro.Schedules,
      Inttegro.Specifications,
      Inttegro.UploadRequests
    ]

    Enum.each(resource_modules, fn module ->
      assert {:docs_v1, _, :elixir, _, %{"en" => _}, _, entries} = Code.fetch_docs(module)

      missing =
        for {{:function, name, arity}, _, _, :none, _} <- entries,
            do: "#{name}/#{arity}"

      assert missing == [], "undocumented functions in #{inspect(module)}: #{inspect(missing)}"
    end)
  end

  test "financial account documentation explains workflows and real inputs" do
    module_doc = module_doc(Inttegro.FinancialAccounts)
    assert module_doc =~ "Push"
    assert module_doc =~ "Pull"
    assert module_doc =~ "Typical lifecycle"

    assert {:docs_v1, _, :elixir, _, _, _, entries} =
             Code.fetch_docs(Inttegro.FinancialAccounts)

    operation_docs =
      for {{:function, name, _arity}, _, _, %{"en" => doc}, _} <- entries,
          into: %{},
          do: {name, doc}

    expected_operations = [
      :connect,
      :create,
      :disable_pull,
      :disable_push,
      :disconnect,
      :enable_pull,
      :enable_push,
      :lookup,
      :page,
      :reconnect,
      :update
    ]

    Enum.each(expected_operations, fn operation ->
      doc = Map.fetch!(operation_docs, operation)
      assert String.length(doc) >= 500, "thin documentation for #{operation}"
      refute doc =~ "request_attributes"
      refute doc =~ "concrete_request"
    end)

    assert operation_docs.enable_pull =~ ~r/real\s+payer IP address/
    assert operation_docs.disable_push =~ "unset_as_payout_destination"
    assert operation_docs.connect =~ "FinancialAccounts.WalletRequest"
  end

  defp module_doc(module) do
    {:docs_v1, _, :elixir, _, %{"en" => module_doc}, _, _} = Code.fetch_docs(module)
    module_doc
  end
end
