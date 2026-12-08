# frozen_string_literal: true

require "openssl"

ENV["RAILS_ENV"] = "test"
require_relative "dummy/config/environment"
require "active_support/test_case"
require "minitest/autorun"
require "tempfile"

module ActiveSupport
  class TestCase
    # Yields an input holding +contents+, opened read-only, and an empty output, opened write-only, as Hot Cell's
    # client requires.
    def with_files(contents = "abc")
      Tempfile.create("input") do |input|
        input.write(contents)
        input.flush
        Tempfile.create("output") do |output|
          File.open(input.path, "rb") do |reader|
            File.open(output.path, "wb") { |writer| yield reader, writer, output.path }
          end
        end
      end
    end

    def client(cell, operation)
      Class.new(HotCell::Client) do
        hotcell cell
        operation operation
      end
    end

    # A throwaway certificate and key, as PEM, for a test server to serve HTTPS with.
    def self_signed_certificate(name = "localhost")
      key = OpenSSL::PKey::EC.generate("prime256v1")
      certificate = OpenSSL::X509::Certificate.new
      certificate.version = 2
      certificate.serial = OpenSSL::BN.rand(64)
      certificate.subject = certificate.issuer = OpenSSL::X509::Name.new([["CN", name]])
      certificate.public_key = key
      certificate.not_before = Time.now - 60
      certificate.not_after = Time.now + (10 * 365 * 24 * 60 * 60)
      extensions = OpenSSL::X509::ExtensionFactory.new(certificate, certificate)
      certificate.add_extension(extensions.create_extension("subjectAltName", "DNS:#{name}"))
      certificate.sign(key, "SHA256")
      { cert: certificate.to_pem, key: key.private_to_pem }
    end
  end
end
