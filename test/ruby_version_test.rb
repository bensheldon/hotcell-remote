# frozen_string_literal: true

require "test_helper"

class RubyVersionTest < ActiveSupport::TestCase
  ROOT = File.expand_path("..", __dir__)

  test "the example uses the same development Ruby as the gem" do
    expected = File.read(File.join(ROOT, ".ruby-version")).strip

    assert_equal expected, File.read(File.join(ROOT, "examples/rails_app/.ruby-version")).strip
    %w[examples/rails_app/Dockerfile examples/rails_app/hotcell/Dockerfile].each do |dockerfile|
      assert_equal expected, File.read(File.join(ROOT, dockerfile))[/^ARG RUBY_VERSION=(\S+)$/, 1], dockerfile
    end
  end
end
