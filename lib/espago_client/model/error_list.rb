# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ErrorList < Shale::Mapper
      include Shale::Builder

      attribute :errors, Model::Error, collection: true
    end
  end
end
