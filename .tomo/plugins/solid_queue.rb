defaults solid_queue_check_timeout: 15,
  solid_queue_systemd_service: "solid_queue_%{application}.service",
  solid_queue_systemd_service_path: ".config/systemd/user/%{solid_queue_systemd_service}",
  solid_queue_systemd_service_template_path: File.expand_path("systemd/solid_queue_service.erb", __dir__)

SystemdUnit = Struct.new(:name, :template, :path)

def setup_systemd
  linger_must_be_enabled!

  setup_directories
  remote.write template: service.template, to: service.path

  remote.run "systemctl --user daemon-reload"
  remote.run "systemctl", "--user", "enable", service.name
end

%i[start stop status].each do |action|
  define_method(action) do
    remote.run "systemctl", "--user", action, service.name
  end
end

def restart
  remote.run "systemctl", "--user", "restart", service.name
end

def check_active
  logger.info "Checking if the Rails command is active..."

  active = wait_until { dry_run? || assert_active! }
  remote.run("systemctl", "--user", "status", service.name)
  return if active

  logger.warn "Timed out waiting for service to respond"
end

def log
  remote.attach "journalctl", "-q", raw("--user-unit=#{service.name.shellescape}"), *settings[:run_args]
end

def tail_log
  remote.attach "journalctl -q --user-unit=#{service.name.shellescape} -f"
end

    private

def service
  SystemdUnit.new(
    settings[:solid_queue_systemd_service],
    paths.solid_queue_systemd_service_template,
    paths.solid_queue_systemd_service
  )
end

def linger_must_be_enabled!
  linger_users = remote.list_files(
    "/var/lib/systemd/linger", raise_on_error: false
  )
  return if dry_run? || linger_users.include?(remote.host.user)

  die <<~ERROR.strip
    Linger must be enabled for the #{remote.host.user} user in order for
    the service to stay running in the background via systemd. Run the following
    command as root:

      loginctl enable-linger #{remote.host.user}
  ERROR
end

def setup_directories
  files = [ service.path ].compact
  dirs = files.map { |f| f.dirname.to_s }
  remote.mkdir_p dirs.uniq
end

def wait_until
  timeout = settings[:solid_queue_check_timeout].to_i
  start = Time.now.to_i
  delay = 1

  loop do
    sleep delay
    return true if yield

    elapsed = Time.now.to_i - start
    return false if elapsed >= timeout

    delay = [ delay + 1, timeout - elapsed ].min
  end
end

def assert_active!
  return true if remote.run? "systemctl", "--user", "is-active", service.name, silent: true, raise_on_error: false

  remote.run "systemctl", "--user", "status", service.name, raise_on_error: false
  remote.run "journalctl -q -n 50 --user-unit=#{service.name.shellescape}", raise_on_error: false

  die "service failed to start (see previous systemctl and journalctl output)"
end
