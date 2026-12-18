# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ConnectionTest < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :state, Shale::Type::String, doc: 'passed or failed.'
      attribute :warnings, ConnectionWarning, collection: true, doc: 'Why the test failed, such as wrong credentials.'

      #: -> bool
      def passed? = state == 'passed'

      #: -> bool
      def failed? = state == 'failed'
    end
  end
end
