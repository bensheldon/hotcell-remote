# frozen_string_literal: true

require "openssl"

module HotCell
  module Remote
    # The certificate and key, as PEM, that a server serves HTTPS with: TLS_CERT and TLS_KEY when they're set, such
    # as a certificate from a private certificate authority, or with TLS_SELF_SIGNED=true, a throwaway one made at
    # boot for a private network where clients only need the traffic encrypted. Nil without either, for plain HTTP.
    module TLS
      def self.certificate(env = ENV)
        if env.fetch("TLS_CERT", "").strip != "" && env.fetch("TLS_KEY", "").strip != ""
          { cert: env.fetch("TLS_CERT"), key: env.fetch("TLS_KEY") }
        elsif env["TLS_SELF_SIGNED"] == "true"
          self_signed
        end
      end

      def self.self_signed(name = "localhost")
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
end
