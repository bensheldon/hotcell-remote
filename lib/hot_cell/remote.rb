# frozen_string_literal: true

require "hot_cell/client"
require "hot_cell/remote/version"

# Runs Hot Cell as a network service. An application registers its cells with HotCell::Remote.register, and then
# uses Hot Cell's own clients and operations. Each request travels over HTTP to the service, whose gateway
# passes it to a Hot Cell. For development and test, the same requests can run in process, with no isolation.
module HotCell
  module Remote
    class ConfigurationError < StandardError; end

    # The HTTP API. The client sends its PROTOCOL version, which the gateway doesn't check yet. It's there so a
    # future change to the API can tell which version the other side speaks.
    PROTOCOL = 1
    PROTOCOL_HEADER = "Hotcell-Remote-Protocol"
    SECRET_SCHEME = "Bearer"
    WORK_PATH = "/work"
    CONTROL_PATH = "/control"

    class << self
      # The service's URL. Every request goes there when it's set.
      attr_accessor :url

      # The shared secret that the service requires, if any.
      attr_accessor :secret

      # A PEM certificate authority that an https service's certificate must chain to, instead of the system's.
      attr_accessor :ca_cert

      # Whether an https service's certificate must be valid. Without it, the connection is encrypted but
      # accepts any certificate.
      attr_accessor :verify_tls

      # Whether requests may run in process, with no isolation, when there's no URL. The engine allows it only in
      # development and test.
      attr_accessor :inline

      # The directory of the application's operations, which load when requests first run in process.
      attr_accessor :operations_path

      # Requires every operation file under +path+, in sorted order, as a Hot Cell loads them.
      def load_operations(path)
        Dir[File.join(path, "**", "*.rb")].each { |file| require file }
      end

      # Registers a Hot Cell that the service runs, with the options that HotCell.register takes.
      def register(name, **)
        HotCell.register(name, dir: File.join("/hotcell-remote", name.to_s), transport: transport, **)
      end

      def transport
        if url.to_s.strip != ""
          require "hot_cell/remote/transports/http"
          Transports::Http.new(url, secret: secret.to_s.strip.empty? ? nil : secret, ca_cert: ca_cert.to_s.strip.empty? ? nil : ca_cert, verify_tls: verify_tls != false)
        elsif inline
          require "hot_cell/remote/transports/inline"
          Transports::Inline.new(operations_path)
        else
          raise ConfigurationError, "HotCell::Remote.url is not set; requests run in process only in development and test"
        end
      end
    end
  end
end

require "hot_cell/remote/railtie" if defined?(Rails::Railtie)
