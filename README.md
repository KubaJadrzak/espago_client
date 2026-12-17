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
request = EspagoClient::Request::Charge::Create.new(env:) do |b|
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

`response.raw_body` keeps Espago's reply exactly as received. `response.errors` reads every error format Espago uses into `Model::Error` objects: a list of errors (bare or under `errors`), messages keyed by parameter, and a single `error` message.

### Requests

| Request class | Espago endpoint | Response body |
| --- | --- | --- |
| `Request::Charge::Create` | `POST /api/charges` | `Model::Charge` |
| `Request::Charge::Init` | `POST /api/charges/init` | `Model::Charge` with `payment_token` |
| `Request::Charge::RegisterSecureWebPage` | `POST /api/secure_web_page_register` | `Model::Charge` with `redirect_url` |
| `Request::Charge::Get` | `GET /api/charges/:id` | `Model::Charge` |
| `Request::Charge::GetByExternalId` | `GET /api/charges/external_id/:external_id` | `Model::Charge` |
| `Request::Charge::List` | `GET /api/charges` | `Model::ChargeList` |
| `Request::Charge::Complete` | `POST /api/charges/:id/complete` | `Model::Charge` |
| `Request::Charge::Discard` | `POST /api/charges/:id/discard` | `Model::Charge` |
| `Request::Charge::DecideDcc` | `POST /api/charges/:id/dcc_decision` | `Model::Charge` |
| `Request::Charge::Refund` | `POST /api/charges/:id/refund` | `Model::Charge` with `last_refund` |
| `Request::Charge::Reverse` | `DELETE /api/charges/:id` | `Model::Charge` |
| `Request::Refund::Get` | `GET /api/charges/:charge_id/refunds/:id` | `Model::Refund` |
| `Request::Refund::GetByExternalId` | `GET /api/charges/:charge_id/refunds/external_id/:external_id` | `Model::Refund` |
| `Request::Refund::List` | `GET /api/charges/:charge_id/refunds` | `Model::RefundList` |
| `Request::Refund::Create` | `POST /api/refunds` | `Model::Charge` with `last_refund` |
| `Request::Client::Create` | `POST /api/clients` | `Model::Client` |
| `Request::Client::Update` | `PUT /api/clients/:id` | `Model::Client` |
| `Request::Client::Get` | `GET /api/clients/:id` | `Model::Client` |
| `Request::Client::List` | `GET /api/clients` | `Model::ClientList` |
| `Request::Client::Authorize` | `POST /api/clients/:id/authorize` | `Model::Client` |
| `Request::Client::CheckCard` | `POST /api/clients/:id/check_type` | `Model::Client` |
| `Request::Client::CreateCardPage` | `POST /api/clients/card_page` | `Model::ClientCardPage` |
| `Request::Client::Delete` | `DELETE /api/clients/:id` | none |
| `Request::Token::CheckCard` | `POST /api/tokens/:id/check_type` | `Model::Token` |
| `Request::GetDccRates` | `GET /api/dcc/rates` | `Model::DccRates` |
| `Request::TestConnection` | `POST /api/test` | `Model::ConnectionTest` |

Requests for an existing object take its id:

```ruby
EspagoClient::Request::Charge::Get.new(env:, charge_id: 'pay_…').call
EspagoClient::Request::Charge::Complete.new(env:, charge_id: 'pay_…').call # captures the whole preauthorization
EspagoClient::Request::Charge::Refund.new(env:, charge_id: 'pay_…').call # full refund
EspagoClient::Request::Charge::Refund.new(env:, charge_id: 'pay_…') do |b|
  b.amount = BigDecimal('10.00')
  b.external_id = 'refund_…' # to fetch it later with Request::Refund::GetByExternalId
end.call
EspagoClient::Request::Client::Delete.new(env:, client_id: 'cli_…').call
```

List requests take `page:` and `per:`, and Espago puts 25 items on a page unless `per:` says otherwise. `Charge::List` also filters by `client:`. The list's `count` covers every page together:

```ruby
list = EspagoClient::Request::Charge::List.new(env:, page: 2, per: 50, client: 'cli_…').call.response.body
list.count
list.charges
```

`Client::CheckCard` and `Token::CheckCard` work only after Espago support enables card type checks for the merchant account. Otherwise Espago answers 403 with `access:denied`.

### Raw card data

The `card` of `Charge::Create`, `Charge::Init`, `Charge::RegisterSecureWebPage`, `Refund::Create`, `Client::Create` and `Client::Update` takes a card token (`cc_…`), as most merchants send it. A PCI DSS certified merchant may send the card itself as a `Model::CardData` instead:

```ruby
EspagoClient::Request::Client::Create.new(env:) do |b|
  b.description = 'customer 42'
  b.card = EspagoClient::Model::CardData.new(
    first_name: 'John', last_name: 'Doe', number: '4012…', verification_value: '…', year: 2031, month: 1,
  )
end
```

Espago needs all six fields, including in `Client::Update`, where it replaces the whole card even when one field changes. `CardData#inspect` shows only the last four digits of the number and leaves out the CVV, so `p request.body` is safe to log. `request.body.to_json` is not: it is the JSON sent to Espago and carries the full card, so never log it.

### Charge states

`charge.state` is a String, so a state Espago adds later still parses. Each documented state has a predicate, such as `executed?` or `tds_redirected?`, and two group predicates sit on top: `pending?` while Espago hasn't finished, and `declined?` for `rejected`, `failed`, `resigned` and `discarded`. Only `executed` means the money was taken. A standalone refund from `Refund::Create` ends in `refund_executed` or `refund_rejected`, which belong to neither group.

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

EspagoClient::Request::Charge::Create.new(env:) do |b|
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

### Sandbox card tokens

In production, card tokens come from Espago.js or the iFrame in the customer's browser. `EspagoClient::Sandbox::CardToken` creates one from the server instead, for a test card, using the merchant's public key:

```ruby
token = EspagoClient::Sandbox::CardToken.new(public_key: 'pk_…', scenario: :accepted)
token.to_s  # => "cc_…"
token.token # => the Model::Token, with its card
```

`:accepted` (the default) gives a card that the sandbox accepts, and `:rejected` one that it rejects. `new` raises `EspagoClient::Sandbox::CardTokenError` when the sandbox cannot be reached or answers without a token. Like the wallet tokens, these work only in the sandbox.

## Development

```bash
bin/setup
bundle exec rake
```

`rake` runs RuboCop, Sorbet and Minitest, in that order. `rake rbi` regenerates the RBI files in `rbi/` after a Shale model, a body or `Model::Charge::STATES` changes.

Tests stub Espago with WebMock and answer with the JSON files in `test/fixtures/`, which are real sandbox responses. Take a new fixture from the sandbox rather than from the documentation's examples, and leave out the `service` field, which holds the merchant's app id.

## License

Released under the [MIT License](LICENSE.txt).
