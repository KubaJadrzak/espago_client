# frozen_string_literal: true

require_relative 'lib/espago_client/version'

Gem::Specification.new do |spec|
  spec.name = 'espago_client'
  spec.version = EspagoClient::VERSION
  spec.authors = ['Kuba Jadrzak']
  spec.email = ['kuba.jadrzak@gmail.com']

  spec.summary = 'Typed Ruby client for the Espago payment gateway API'
  spec.description = 'Builds Espago API requests as typed Shale objects, sends them with Faraday, ' \
                     'and parses responses and back requests into typed models.'
  spec.homepage = 'https://github.com/KubaJadrzak/espago_client'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.3'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir['lib/**/*.rb', 'rbi/**/*.rbi', 'CHANGELOG.md', 'LICENSE.txt', 'README.md']
  spec.require_paths = ['lib']

  spec.add_dependency 'faraday', '~> 2.0'
  spec.add_dependency 'shale', '~> 1.3'
  spec.add_dependency 'shale-builder', '~> 0.11'
  spec.add_dependency 'sorbet-runtime', '~> 0.6'
end
