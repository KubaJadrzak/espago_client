# typed: strict
# frozen_string_literal: true

require 'test_helper'

class RefundListTest < Minitest::Test
  #: -> void
  def test_sends_the_page_and_per_as_query
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_a34Q8HZM87PRyrEC/refunds')
      .with(query: { page: '1', per: '5' })
      .to_return(status: 200, body: File.read('test/fixtures/refund_list.json'))

    request = EspagoClient::Request::Refund::List.new(env:, charge_id: 'pay_a34Q8HZM87PRyrEC', page: 1, per: 5)
    request.call

    assert_nil request.body
    assert_requested :get, 'https://sandbox.espago.com/api/charges/pay_a34Q8HZM87PRyrEC/refunds', query: { page: '1', per: '5' }
  end

  #: -> void
  def test_parses_the_count_and_the_refunds
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_a34Q8HZM87PRyrEC/refunds')
      .to_return(status: 200, body: File.read('test/fixtures/refund_list.json'))

    response = EspagoClient::Request::Refund::List.new(env:, charge_id: 'pay_a34Q8HZM87PRyrEC').call.response

    assert_instance_of EspagoClient::Request::Refund::List::Response, response

    list = response.body #: as !nil
    refunds = list.refunds #: as !nil

    assert_equal 2, list.count
    assert_equal [BigDecimal('1.00'), BigDecimal('0.50')], refunds.map(&:amount)
  end

  #: -> void
  def test_refuses_an_empty_charge_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::List.new(env:, charge_id: '') }
  end
end
