# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeDiscardTest < Minitest::Test
  #: -> void
  def test_posts_no_body_and_parses_the_discarded_charge
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_a34cCkUvpLgKPvDJ/discard')
      .to_return(status: 200, body: File.read('test/fixtures/charge_discarded.json'))

    request = EspagoClient::Request::Charge::Discard.new(env:, charge_id: 'pay_a34cCkUvpLgKPvDJ')
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, 'https://sandbox.espago.com/api/charges/pay_a34cCkUvpLgKPvDJ/discard') { |sent| sent.body.nil? || sent.body.empty? }
    assert_instance_of EspagoClient::Response::Charge, response

    charge = response.body #: as !nil

    assert_predicate charge, :discarded?
    assert_predicate charge, :declined?
  end

  #: -> void
  def test_a_charge_past_discarding_is_a_failure
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    raw_body = '{"errors":[{"code":"charge:not_discardable","message":"Charge is not discardable","param":"charge","type":"invalid_request_error"}]}'
    stub_request(:post, 'https://sandbox.espago.com/api/charges/pay_a34cCkUvpLgKPvDJ/discard').to_return(status: 422, body: raw_body)

    response = EspagoClient::Request::Charge::Discard.new(env:, charge_id: 'pay_a34cCkUvpLgKPvDJ').call.response

    assert_predicate response, :request_failed?
    assert_equal ['charge:not_discardable'], response.api_errors.map(&:code)
  end

  #: -> void
  def test_refuses_an_empty_charge_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Discard.new(env:, charge_id: '') }
  end
end
