## [Unreleased]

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
