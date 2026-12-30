Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false
  config.force_ssl = ENV["FORCE_SSL"] == "true"
  config.active_storage.service = :local
  config.log_level = :info
  config.require_master_key = false
  config.assume_ssl = ENV["FORCE_SSL"] == "true"
end
