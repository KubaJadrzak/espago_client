## [Unreleased]

## [0.10.0] - 2026-12-31

- **Breaking:** `Response` is abstract. A custom response class inherits from it, sets `Body` and defines `parse_body(raw_body)`, instead of passing a lambda to `Response.new`.
- `Charge::List`, `Client::List`, `Refund::List` and `DccRates::Get` attach a response class of their own, such as `Request::Charge::List::Response`, where they used to attach a plain `Response`.
- **Breaking:** `Model::Parsing` is replaced by `Model::Base`, which every model and request body inherits from, so each of them has `.parse(raw_body)`.
- `Request::Base::List` is the base class of the list requests, and sends their `page:` and `per:`.

## [0.9.0] - 2026-12-18

- **Breaking:** `Request::Refund::Create` is now `Request::Refund::CreateWithoutCharge`, because it sends money with no charge behind it. To refund a charge, use `Request::Charge::Refund`.
- **Breaking:** `Request::GetDccRates` is now `Request::DccRates::Get`.

## [0.8.0] - 2026-12-18

- **Breaking:** `Response#success?`, `#failure?`, `#uncertain?` and `#status` are now `#request_succeeded?`, `#request_failed?`, `#request_uncertain?` and `#http_status`, because a rejected payment was a `success?` too.
- **Breaking:** `Response#errors` is now `#api_errors`, and `#error` is now `#http_error`. `#http_error` is also set after a 4xx, to `:client_error`, where `#error` was nil.
- Responses have methods for what their request was about, such as `charge_executed?`, `refund_rejected?`, `client_created?` and `charge_not_found?`. The README lists them for each request. `BackRequest` has the `charge_` ones.
- `Model::Charge#success?` is true for `executed`, `preauthorized`, `authorized`, `refunded`, `reversed` and `refund_executed`.
- **Breaking:** `Model::Charge#pending?` is no longer true for `preauthorized` and `authorized`, and `#declined?` is now true for `refund_rejected`, so each state is in exactly one of `success?`, `pending?` and `declined?`.
- Fixed: `Model::Charge#refunded_amount` was always nil in `Charge::Get` and `Charge::List`, where Espago names the field `refund_amount`.
- `Model::Refund` has `executed?` and `rejected?`, and `Model::ConnectionTest` has `failed?`.
- **Breaking:** a custom request class sets `ResponseType` instead of `ResponseBody`, and defines `build_response(result)` instead of `parse_body(raw_body)`.

## [0.7.0] - 2026-12-17

- **Breaking:** the base classes live under `Request::Base`. Rename `Request::GetBase` to `Request::Base::Get`, `PostBase` to `Base::Post`, `PutBase` to `Base::Put` and `DeleteBase` to `Base::Delete`.

## [0.6.0] - 2026-12-17

- **Breaking:** requests are grouped by resource under `Request::Charge`, `Request::Refund`, `Request::Client` and `Request::Token`. Rename `CreateCharge` to `Charge::Create`, `InitCharge` to `Charge::Init`, `RegisterSecureWebPage` to `Charge::RegisterSecureWebPage`, `GetCharge` to `Charge::Get`, `RefundCharge` to `Charge::Refund`, `ReverseCharge` to `Charge::Reverse` and `DeleteClient` to `Client::Delete`. `GetDccRates`, `TestConnection` and the base classes stay directly under `Request`.

### Charges

- `Request::GetBase`, `Request::PostBase`, `Request::PutBase` and `Request::DeleteBase` sit between `Request::Base` and the request classes and set the HTTP method. `GetBase` and `DeleteBase` send no body.
- New requests: `Charge::Complete`, `Charge::Discard`, `Charge::GetByExternalId`, `Charge::List` (with `page:`, `per:` and `client:`), `Charge::DecideDcc`, `GetDccRates` and `TestConnection`.
- `Request::Base#query` gives the URL parameters, sent by `Connection#call` through its new `query:` keyword.
- `Model::Charge` has the `discarded` state, and `declined?` is true for it.
- `Model::Card` has `authorized_cvv_cvc`, `issuer_response_code`, `card_type`, `country`, `currency`, `bank` and `description`.
- `Response#errors` also reads a bare list of errors, messages keyed by parameter, and a single `error` message, which it used to return as `[]` or as one empty error.
- **Breaking:** `Model::ErrorList` is removed; `Response#errors` gives the errors directly.
- Every top-level response model has `.parse(raw_body)`, as `Model::Charge` had.

### Refunds

- New requests: `Refund::Get`, `Refund::GetByExternalId`, `Refund::List` (with `page:` and `per:`), and `Refund::Create` for a refund with no charge behind it.
- `Charge::Refund` takes an `external_id`.
- `Model::Charge` has `last_refund` and `eisop_token`, and the `refund_executed` and `refund_rejected` states of a `Refund::Create`.

### Clients and raw card data

- New requests: `Client::Create`, `Client::Update`, `Client::Get`, `Client::List` (with `page:` and `per:`), `Client::Authorize`, `Client::CheckCard`, `Client::CreateCardPage` and `Token::CheckCard`.
- The `card` of `Charge::Create`, `Charge::Init`, `Charge::RegisterSecureWebPage`, `Refund::Create`, `Client::Create` and `Client::Update` takes raw card data as a `Model::CardData`, for PCI DSS certified merchants, as well as a token id. `CardData#inspect` masks the number and leaves out the CVV. Its type is now `String | Model::CardData`, so Sorbet code that reads `body.card` as a String needs a cast.
- `EspagoClient::Sandbox::CardToken` creates a sandbox card token for a test card with the merchant's public key, accepted or rejected by `scenario:`.

## [0.5.0] - 2026-12-17

- `Request::Base#response?` tells whether a response is attached, without raising. It is false before `#call`, and also after a `#call` that raised before the response was read, when `#sent?` is already true.

## [0.4.0] - 2026-12-17

- **Breaking:** `Request::Base#call` returns the request instead of the response, and attaches the response as `request.response`. Replace `request.call` with `request.call.response` where the response is used.
- A request is sent at most once: a second `#call` raises `EspagoClient::Error`, and so does `#response` before `#call`. `#sent?` is true from the moment `#call` starts.

## [0.3.0] - 2026-12-17

- `EspagoClient::Sandbox::ApplePayToken` and `EspagoClient::Sandbox::GooglePayToken` get encrypted wallet tokens for a test card from Espago's sandbox payload generator. A required `scenario:` names one of the generator's presets, such as `:elavon_success`, `:elavon_rejected` or `:elavon_pan_only`, for Elavon, Elavon EISOP and Six. `to_s` gives the token Base64-encoded, ready for `CreateCharge`. The tokens work only in Espago's sandbox.

## [0.2.0] - 2026-12-17

- `CreateCharge` and `InitCharge` take `google_pay` and `apple_pay` as the wallet's encrypted token, Base64-encoded into a String, as well as the decrypted payload as a Hash, which only a PCI DSS certified merchant may hold.

## [0.1.0] - 2026-12-17

- `EspagoClient::Env` holds the base URL, credentials and timeouts, and reuses one Faraday connection for every request.
- `EspagoClient::Request::Base` builds a request body with shale-builder, sends it with `#call` and returns a typed `EspagoClient::Response`.
- `EspagoClient::Response` classifies every reply as exactly one of `success?`, `failure?` or `uncertain?`, and keeps the raw body.
- Request classes for the seven v1 operations: `CreateCharge`, `InitCharge`, `GetCharge`, `RefundCharge`, `ReverseCharge`, `RegisterSecureWebPage` and `DeleteClient`.
- `EspagoClient::Model::Charge` models every documented charge field, with a predicate for each state plus `pending?` and `declined?`.
- `EspagoClient::BackRequest` parses the charge that Espago posts to the app's back request URL.
- `Type::Amount` writes amounts as two-decimal strings, `Type::EpochTime` reads Unix timestamps, and `Type::Json` forwards wallet payloads unchanged.
- RBI files in `rbi/` give apps typed accessors for every body and model.
