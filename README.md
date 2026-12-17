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
response = request.call
```

Every response is exactly one of `success?`, `failure?` and `uncertain?`:

```ruby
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

## Development

```bash
bin/setup
bundle exec rake
```

`rake` runs RuboCop, Sorbet and Minitest, in that order. `rake rbi` regenerates the RBI files in `rbi/` after a Shale model, a body or `Charge::STATES` changes.

Tests replay VCR cassettes from `test/cassettes/`. Recording a new cassette needs Espago sandbox credentials in `ESPAGO_APP_ID` and `ESPAGO_PASSWORD`, which are filtered out of the recording.

## License

Released under the [MIT License](LICENSE.txt).
