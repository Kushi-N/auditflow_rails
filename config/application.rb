require_relative "boot"
require "rails/all"
Bundler.require(*Rails.groups)
module Auditflow
  class Application < Rails::Application
    config.load_defaults 8.1
    config.autoload_lib(ignore: %w[assets tasks])
    config.time_zone = ENV.fetch("APP_TIME_ZONE", "UTC")
    config.active_job.queue_adapter = :async
  end
end
