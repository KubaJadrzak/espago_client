# typed: true
# frozen_string_literal: true

require 'test_helper'

class ChargeDiscardTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/charges/pay_a34cCkUvpLgKPvDJ/discard".freeze

  def test_posts_no_body_and_parses_the_discarded_charge
    stub_request(:post, URL).to_return(status: 200, body: fixture('charge_discarded'))

    request = EspagoClient::Request::Charge::Discard.new(env: build_env, charge_id: 'pay_a34cCkUvpLgKPvDJ')
    charge = request.call.response.body #: as !nil

    assert_nil request.body
    assert_requested(:post, URL) { |sent| sent.body.nil? || sent.body.empty? }
    assert_predicate charge, :discarded?
    assert_predicate charge, :declined?
  end

  def test_a_charge_past_discarding_is_a_failure
    raw_body = '{"errors":[{"code":"charge:not_discardable","message":"Charge is not discardable","param":"charge","type":"invalid_request_error"}]}'
    stub_request(:post, URL).to_return(status: 422, body: raw_body)

    response = EspagoClient::Request::Charge::Discard.new(env: build_env, charge_id: 'pay_a34cCkUvpLgKPvDJ').call.response

    assert_predicate response, :request_failed?
    assert_equal ['charge:not_discardable'], response.api_errors.map(&:code)
  end

  def test_refuses_an_empty_charge_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Charge::Discard.new(env: build_env, charge_id: '') }
  end
end
