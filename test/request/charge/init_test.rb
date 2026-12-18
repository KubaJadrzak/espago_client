# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeInitTest < Minitest::Test
  include TestSupport

  def test_body_takes_charge_parameters_and_payment_methods
    request = EspagoClient::Request::Charge::Init.new(env: build_env) do |b|
      b.amount = 10
      b.currency = 'PLN'
      b.cof = 'storing'
      b.payment_methods do |pm|
        pm.card { |c| c.channel = 'elavon_cc' }
        pm.blik { |c| c.channel = 'p24_blik' }
      end
    end

    assert_equal '{"amount":"10.00","currency":"PLN","cof":"storing","payment_methods":{"card":{"channel":"elavon_cc"},"blik":{"channel":"p24_blik"}}}', request.body.to_json
  end

  def test_posts_to_charges_init_and_returns_the_payment_token
    stub_request(:post, "#{BASE_URL}/api/charges/init").to_return(status: 201, body: fixture('charge_init'))

    request = EspagoClient::Request::Charge::Init.new(env: build_env) { |b| b.amount = 10 }
    response = request.call.response

    assert_requested :post, "#{BASE_URL}/api/charges/init", body: '{"amount":"10.00"}'
    assert_predicate response, :request_succeeded?

    charge = response.body #: as !nil

    assert_equal '0728fb72-db08-4288-9e77-c30400e868bb', charge.payment_token
  end
end
