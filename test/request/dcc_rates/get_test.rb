# typed: strict
# frozen_string_literal: true

require 'test_helper'

class DccRatesGetTest < Minitest::Test
  #: -> void
  def test_gets_the_rates
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/dcc/rates').to_return(status: 200, body: File.read('test/fixtures/dcc_rates.json'))

    request = EspagoClient::Request::DccRates::Get.new(env:)
    response = request.call.response

    assert_nil request.body
    assert_instance_of EspagoClient::Request::DccRates::Get::Response, response

    rates = response.body #: as !nil

    assert_equal 'PLN', rates.currency_name
    assert_equal '985', rates.currency_code
    assert_equal '000', rates.mark_up_percentage
    assert_equal '2020-06-05T02:55:00.000+02:00', rates.timestamp
    assert_equal '0.242668', rates.rates&.fetch('EUR')
  end
end
