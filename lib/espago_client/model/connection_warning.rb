# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ConnectionWarning < Shale::Mapper
      include Shale::Builder

      attribute :title, Shale::Type::String
      attribute :message, Shale::Type::String
    end
  end
end
