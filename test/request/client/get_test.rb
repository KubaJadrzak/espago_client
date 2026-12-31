# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientGetTest < Minitest::Test
  #: -> void
  def test_gets_the_client_with_its_sca_payment
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/clients/cli_9d05-phkJnJOajc0')
      .to_return(status: 200, body: File.read('test/fixtures/client_with_sca_payment.json'))

    request = EspagoClient::Request::Client::Get.new(env:, client_id: 'cli_9d05-phkJnJOajc0')
    response = request.call.response

    assert_nil request.body
    assert_requested :get, 'https://sandbox.espago.com/api/clients/cli_9d05-phkJnJOajc0'
    assert_instance_of EspagoClient::Response::Client, response

    client = response.body #: as !nil
    payments = client.sca_payment #: as !nil
    payment = payments.first #: as !nil

    assert_nil client.email
    assert_equal 'pay_9d0qcbd9wGrf4WtM', payment.payment_id
    assert_equal BigDecimal('39.99'), payment.amount
    assert_equal 'cli_9d05-phkJnJOajc0', payment.client_id
    assert_equal Time.at(1_765_831_446), payment.updated_at
  end

  #: -> void
  def test_refuses_an_empty_client_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::Get.new(env:, client_id: '') }
  end
end
