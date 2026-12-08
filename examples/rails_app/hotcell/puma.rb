# frozen_string_literal: true

# One gateway starts one cell, so Puma runs in single mode. It serves HTTPS when TLS_CERT and TLS_KEY hold a
# certificate and key as PEM, and plain HTTP otherwise. The port comes from $PORT, which Heroku sets for each dyno.
workers 0

if ENV.fetch("TLS_CERT", "").strip.empty?
  port ENV.fetch("PORT", "8080")
else
  ssl_bind "0.0.0.0", ENV.fetch("PORT", "8080"), cert_pem: ENV.fetch("TLS_CERT"), key_pem: ENV.fetch("TLS_KEY")
end
