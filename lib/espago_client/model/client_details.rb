# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # The fields of a client that Espago creates when the customer submits a card page.
    class ClientDetails < Shale::Mapper
      include Shale::Builder

      attribute :description, Shale::Type::String
      attribute :email, Shale::Type::String
    end
  end
end
