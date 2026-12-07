# frozen_string_literal: true

require "test_helper"
require "hot_cell/remote/tls"

class TlsTest < ActiveSupport::TestCase
  test "serves the given certificate, a self-signed one, or none" do
    assert_equal({ cert: "cert", key: "key" }, HotCell::Remote::TLS.certificate("TLS_CERT" => "cert", "TLS_KEY" => "key", "TLS_SELF_SIGNED" => "true"))

    self_signed = HotCell::Remote::TLS.certificate("TLS_SELF_SIGNED" => "true")
    certificate = OpenSSL::X509::Certificate.new(self_signed[:cert])
    assert certificate.check_private_key(OpenSSL::PKey.read(self_signed[:key]))

    assert_nil HotCell::Remote::TLS.certificate("TLS_CERT" => "cert")
  end
end
