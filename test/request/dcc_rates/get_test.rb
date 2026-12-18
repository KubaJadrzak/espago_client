# typed: true
# frozen_string_literal: true

require 'test_helper'

class DccRatesGetTest < Minitest::Test
  include TestSupport

  def test_gets_the_rates
    stub_request(:get, "#{BASE_URL}/api/dcc/rates").to_return(status: 200, body: fixture('dcc_rates'))

    request = EspagoClient::Request::DccRates::Get.new(env: build_env)
    rates = request.call.response.body #: as !nil

    assert_nil request.body
    assert_equal %w[PLN 985 000], [rates.currency_name, rates.currency_code, rates.mark_up_percentage]
    assert_equal '2020-06-05T02:55:00.000+02:00', rates.timestamp
    assert_equal '0.242668', rates.rates&.fetch('EUR')
  end
end
