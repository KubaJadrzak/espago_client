# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeInitTest < Minitest::Test
  #: -> void
  def test_body_takes_charge_parameters_and_payment_methods
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Charge::Init.new(env:) do |b|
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

  #: -> void
  def test_posts_to_charges_init_and_returns_the_payment_token
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges/init').to_return(status: 201, body: File.read('test/fixtures/charge_init.json'))

    request = EspagoClient::Request::Charge::Init.new(env:) { |b| b.amount = 10 }
    response = request.call.response

    assert_requested :post, 'https://sandbox.espago.com/api/charges/init', body: '{"amount":"10.00"}'
    assert_instance_of EspagoClient::Response::Charge, response
    assert_predicate response, :request_succeeded?

    charge = response.body #: as !nil

    assert_equal '0728fb72-db08-4288-9e77-c30400e868bb', charge.payment_token
  end
end
