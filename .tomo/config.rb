# rubocop:disable Style/FormatStringToken
plugin "git"
plugin "env"
plugin "bundler"
plugin "rails"
plugin "nodenv"
plugin "puma"
plugin "rbenv"
plugin "./plugins/pub.rb"
plugin "./plugins/solid_queue.rb"

host "devops@DOMAIN"

set application: "pub"
set deploy_to: "/var/www/%{application}"
set rbenv_ruby_version: "3.4.2"
set nodenv_node_version: "24.3.0"
set nodenv_install_yarn: true
set git_url: "git@github.com:engeen/pub.git"
set git_branch: "main"
set git_exclusions: %w[
  .tomo/
  spec/
  test/
]



set linked_dirs: %w[
  .yarn/cache
  log
  node_modules
  public/assets
  public/packs
  public/vite
  tmp/cache
  tmp/pids
  tmp/sockets
  storage
]



environment :production do
  host "devops@DOMAIN"
  set git_branch: "main"
  set env_vars: {
    RAILS_MASTER_KEY: :prompt,
    RAILS_ENV: "production",
    RUBY_YJIT_ENABLE: "1",
    BOOTSNAP_CACHE_DIR: "tmp/bootsnap-cache",
    DATABASE_NAME: "pub_production",
    QUEUE_DATABASE_NAME: "pub_production_queue",
    CABLE_DATABASE_NAME: "pub_production_cable",
    CACHE_DATABASE_NAME: "pub_production_cache",
    POSTGRES_USER: "pub",
    POSTGRES_PASSWORD: :prompt,
    POSTGRES_HOST: "127.0.0.1",
    POSTGRES_PORT: 5432,
    WEB_CONCURRENCY: 6,
    RAILS_MAX_THREADS: 8,
    JOB_CONCURRENCY: 4
  }
end




setup do
  run "env:setup"
  run "core:setup_directories"
  run "git:config"
  run "git:clone"
  run "git:create_release"
  run "core:symlink_shared"
  run "nodenv:install"
  run "rbenv:install"
  run "bundler:upgrade_bundler"
  run "bundler:config"
  run "bundler:install"
  run "rails:db_schema_load"
  run "rails:db_seed"
  run "puma:setup_systemd"
  run "solid_queue:setup_systemd"
end

deploy do
  run "env:update"
  run "git:create_release"
  run "core:symlink_shared"
  run "core:write_release_json"
  run "bundler:install"
  run "rails:db_migrate"
  run "core:symlink_current"
  run "rails:assets_precompile"
  run "puma:restart"
  run "puma:check_active"
  run "solid_queue:restart"
  run "solid_queue:check_active"
  run "core:clean_releases"
  run "bundler:clean"
  run "core:log_revision"
end
