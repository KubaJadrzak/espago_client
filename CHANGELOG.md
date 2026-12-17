## [Unreleased]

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
