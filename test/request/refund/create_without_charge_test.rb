# typed: strict
# frozen_string_literal: true

require 'test_helper'

class RefundCreateWithoutChargeTest < Minitest::Test
  #: -> void
  def test_sends_a_card_token
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Refund::CreateWithoutCharge.new(env:) do |b|
      b.amount = BigDecimal('1')
      b.currency = 'PLN'
      b.description = 'refund_1'
      b.card = 'cc_1'
    end

    assert_equal '{"amount":"1.00","currency":"PLN","description":"refund_1","card":"cc_1"}', request.body.to_json
  end

  #: -> void
  def test_sends_raw_card_data_as_an_object
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Refund::CreateWithoutCharge.new(env:) do |b|
      b.amount = BigDecimal('1')
      b.card = EspagoClient::Model::CardData.new(
        first_name: 'John', last_name: 'Doe', number: '4012000000020006', verification_value: '123', year: 2031, month: 1,
      )
    end

    expected = {
      'amount' => '1.00',
      'card'   => { 'first_name' => 'John', 'last_name' => 'Doe', 'number' => '4012000000020006', 'verification_value' => '123', 'year' => 2031, 'month' => 1 },
    }

    assert_equal expected, JSON.parse(request.body.to_json)
  end

  #: -> void
  def test_sends_an_eisop_token
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Refund::CreateWithoutCharge.new(env:) do |b|
      b.channel = 'elavon_eisop_cc'
      b.eisop_token = EspagoClient::Model::EisopToken.new(token: 'tok_1', company: 'VI', year: 2031, month: 1)
    end

    expected = {
      'channel'     => 'elavon_eisop_cc',
      'eisop_token' => { 'token' => 'tok_1', 'company' => 'VI', 'year' => 2031, 'month' => 1 },
    }

    assert_equal expected, JSON.parse(request.body.to_json)
  end

  #: -> void
  def test_parses_the_charge_and_its_refund
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/refunds').to_return(status: 201, body: File.read('test/fixtures/charge_refund_executed.json'))

    request = EspagoClient::Request::Refund::CreateWithoutCharge.new(env:) { |b| b.amount = 1 }
    response = request.call.response

    assert_requested :post, 'https://sandbox.espago.com/api/refunds', body: '{"amount":"1.00"}'
    assert_instance_of EspagoClient::Response::ChargeRefund, response

    charge = response.body #: as !nil
    refund = charge.last_refund #: as !nil

    assert_predicate charge, :refund_executed?
    assert_equal 'rfd_tr_a349qM8U7', refund.id
    assert_equal 'executed', refund.state
    assert_equal BigDecimal('1.00'), refund.amount
    assert_equal Time.at(1_797_545_290), refund.created_at
  end

  #: -> void
  def test_returns_espagos_errors_when_it_rejects_the_refund
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    raw_body = '{"errors":[{"code":"card:blank","message":"Card is blank","param":"card","type":"invalid_request_error"}]}'
    stub_request(:post, 'https://sandbox.espago.com/api/refunds').to_return(status: 422, body: raw_body)

    request = EspagoClient::Request::Refund::CreateWithoutCharge.new(env:) { |b| b.amount = 1 }
    response = request.call.response

    assert_predicate response, :request_failed?
    assert_equal ['card:blank'], response.api_errors.map(&:code)
  end
end
