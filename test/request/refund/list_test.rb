# typed: true
# frozen_string_literal: true

require 'test_helper'

class RefundListTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/charges/pay_a34Q8HZM87PRyrEC/refunds".freeze

  def test_sends_the_page_and_per_as_query
    stub_request(:get, URL).with(query: { page: '1', per: '5' }).to_return(status: 200, body: fixture('refund_list'))

    request = EspagoClient::Request::Refund::List.new(env: build_env, charge_id: 'pay_a34Q8HZM87PRyrEC', page: 1, per: 5)
    request.call

    assert_nil request.body
    assert_requested :get, URL, query: { page: '1', per: '5' }
  end

  def test_parses_the_count_and_the_refunds
    stub_request(:get, URL).to_return(status: 200, body: fixture('refund_list'))

    list = EspagoClient::Request::Refund::List.new(env: build_env, charge_id: 'pay_a34Q8HZM87PRyrEC').call.response.body #: as !nil
    refunds = list.refunds || []

    assert_equal 2, list.count
    assert_equal [BigDecimal('1.00'), BigDecimal('0.50')], refunds.map(&:amount)
  end

  def test_refuses_an_empty_charge_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Refund::List.new(env: build_env, charge_id: '') }
  end
end
