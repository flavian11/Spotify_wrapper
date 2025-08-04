import Config

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :spotify_wrapper, SpotifyWrapper.Repo,
  username: System.get_env("DATABASE_USER") || "postgres",
  password: System.get_env("DATABASE_PASSWORD") || "postgres",
  hostname: System.get_env("DATABASE_HOST") || "localhost",
  database: "spotify_wrapper_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

config :spotify_wrapper, :spotify_client, SpotifyClientMock

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :spotify_wrapper, SpotifyWrapperWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "68RU1ebzhEbdfqmWI3Oo72Xdc6F3K5gV+jfSHNtd0TRb1hbG38i0EheehxDJ5dgZ",
  server: false

# In test we don't send emails
config :spotify_wrapper, SpotifyWrapper.Mailer, adapter: Swoosh.Adapters.Test

# Disable swoosh api client as it is only required for production adapters
config :swoosh, :api_client, false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime
