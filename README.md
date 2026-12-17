# espago_client

A typed Ruby client for the Espago payment gateway API. It builds requests as Shale objects, sends them with Faraday, and parses responses and back requests into typed models.

## Installation

```bash
bundle add espago_client
```

## Usage

Build one `Env`, for example in an initializer, and pass it to every request. The gem has no global configuration.

```ruby
env = EspagoClient::Env.new(
  base_url: 'https://sandbox.espago.com',
  app_id:   'ms_…',
  password: '…',
)
```

A request is built with a block and sends nothing until `#call`:

```ruby
request = EspagoClient::Request::CreateCharge.new(env:) do |b|
  b.amount = BigDecimal('49.99')
  b.currency = 'PLN'
  b.description = 'pay_…'
  b.card = 'cc_…'
  b.positive_url = 'https://shop.example/payments/pay_…/success'
  b.negative_url = 'https://shop.example/payments/pay_…/rejected'
end

request.body.to_json # => the exact JSON that will be sent
request.call
```

`#call` sends the request and returns it, with Espago's reply attached as `request.response`. A request is sent at most once: a second `#call` raises `EspagoClient::Error`, and so does `request.response` before the request is sent. `request.sent?` turns true as soon as `#call` starts, and `request.response?` tells, without raising, whether a response is attached: it stays false when `#call` raised before Espago's reply was read. To send again, build a new request.

Every response is exactly one of `success?`, `failure?` and `uncertain?`:

```ruby
response = request.response

if response.success?
  charge = response.body # an EspagoClient::Model::Charge
  charge.executed?
elsif response.failure?
  response.errors.map(&:message) # Espago processed nothing
else
  response.error # :timeout, :server_error, :parse_error, ...: record it and check the charge later
end
```

`response.raw_body` keeps Espago's reply exactly as received.

### Requests

| Request class | Espago endpoint | Response body |
| --- | --- | --- |
| `Request::CreateCharge` | `POST /api/charges` | `Model::Charge` |
| `Request::InitCharge` | `POST /api/charges/init` | `Model::Charge` with `payment_token` |
| `Request::GetCharge` | `GET /api/charges/:id` | `Model::Charge` |
| `Request::RefundCharge` | `POST /api/charges/:id/refund` | `Model::Charge` |
| `Request::ReverseCharge` | `DELETE /api/charges/:id` | `Model::Charge` |
| `Request::RegisterSecureWebPage` | `POST /api/secure_web_page_register` | `Model::Charge` with `redirect_url` |
| `Request::DeleteClient` | `DELETE /api/clients/:id` | none |

Requests for an existing object take its id:

```ruby
EspagoClient::Request::GetCharge.new(env:, charge_id: 'pay_…').call
EspagoClient::Request::RefundCharge.new(env:, charge_id: 'pay_…').call # full refund
EspagoClient::Request::RefundCharge.new(env:, charge_id: 'pay_…') { |b| b.amount = BigDecimal('10.00') }.call
EspagoClient::Request::DeleteClient.new(env:, client_id: 'cli_…').call
```

### Charge states

`charge.state` is a String, so a state Espago adds later still parses. Each documented state has a predicate, such as `executed?` or `tds_redirected?`, and two group predicates sit on top: `pending?` while Espago hasn't finished, and `declined?` for `rejected`, `failed` and `resigned`. Only `executed` means the money was taken.

### Back requests

Pass the raw body that Espago posted:

```ruby
back_request = EspagoClient::BackRequest.new(request.raw_post)
back_request.body.executed?
back_request.raw_body
```

A body that isn't a charge raises `EspagoClient::ParseError`. Checking the back request's Basic auth credentials is up to the app.

### Sandbox wallet tokens

Real Google Pay and Apple Pay tokens come from the customer's device, and getting them needs merchant registration with Google or Apple. To test wallet charges without that, `EspagoClient::Sandbox` asks Espago's payload generator (`start.espago.com/en/token_generator/apple_pay` and `/google_pay`) to encrypt a test card into a wallet token. `scenario:` names one of the generator's presets, and decides how Espago will answer the charge:

```ruby
apple_pay = EspagoClient::Sandbox::ApplePayToken.new(amount: BigDecimal('49.99'), scenario: :elavon_success)
google_pay = EspagoClient::Sandbox::GooglePayToken.new(env:, scenario: :elavon_pan_only) # issued for env.app_id

EspagoClient::Request::CreateCharge.new(env:) do |b|
  b.amount = BigDecimal('49.99')
  b.currency = 'PLN'
  b.channel = 'elavon_apple_pay'
  b.apple_pay = apple_pay.to_s # the token, Base64-encoded
end
```

**These tokens work only in Espago's sandbox.** The production gateway rejects them, so never use them outside tests and demos.

| Scenario | Wallet | Charge outcome |
| --- | --- | --- |
| `:elavon_success` | Apple Pay | `executed` |
| `:elavon_rejected` | Apple Pay | `rejected` |
| `:elavon_cryptogram_success` | Google Pay | `executed` |
| `:elavon_cryptogram_rejected` | Google Pay | `rejected` |
| `:elavon_pan_only` | Google Pay | `new` with a `redirect_url`: Espago starts 3-D Secure, as for a card |

The same presets exist for accounts on Elavon EISOP and Six, with the `elavon_eisop_` and `six_` prefixes: `:six_rejected` or `:elavon_eisop_pan_only`, for example. `ApplePayToken::SCENARIOS` and `GooglePayToken::SCENARIOS` list them all, and any other symbol raises `ArgumentError`.

`new` calls the generator, and raises `EspagoClient::Sandbox::WalletTokenError` when it cannot be reached or answers without a token.

## Development

```bash
bin/setup
bundle exec rake
```

`rake` runs RuboCop, Sorbet and Minitest, in that order. `rake rbi` regenerates the RBI files in `rbi/` after a Shale model, a body or `Charge::STATES` changes.

Tests replay VCR cassettes from `test/cassettes/`. Recording a new cassette needs Espago sandbox credentials in `ESPAGO_APP_ID` and `ESPAGO_PASSWORD`, which are filtered out of the recording.

## License

Released under the [MIT License](LICENSE.txt).
