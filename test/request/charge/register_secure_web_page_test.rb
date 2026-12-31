# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ChargeRegisterSecureWebPageTest < Minitest::Test
  #: -> void
  def test_body_adds_kind_and_title_and_has_no_checksum
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Charge::RegisterSecureWebPage.new(env:) do |b|
      b.amount = BigDecimal('10')
      b.currency = 'PLN'
      b.kind = 'sale'
      b.title = 'pay_1'
      b.payment_methods { |pm| pm.card { |c| c.channel = 'elavon_cc' } }
    end

    assert_equal '{"amount":"10.00","currency":"PLN","payment_methods":{"card":{"channel":"elavon_cc"}},"kind":"sale","title":"pay_1"}', request.body.to_json
    refute_respond_to request.body, :checksum
  end

  #: -> void
  def test_posts_to_the_register_endpoint_and_returns_the_redirect_url
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/secure_web_page_register')
      .to_return(status: 201, body: File.read('test/fixtures/charge_secure_web_page.json'))

    request = EspagoClient::Request::Charge::RegisterSecureWebPage.new(env:) { |b| b.kind = 'sale' }
    response = request.call.response

    assert_requested :post, 'https://sandbox.espago.com/api/secure_web_page_register', body: '{"kind":"sale"}'
    assert_instance_of EspagoClient::Response::Charge, response

    charge = response.body #: as !nil

    assert_equal 'https://sandbox.espago.com/secure_web_page/pay_9d051aEMj96TCoNC', charge.redirect_url
  end
end
