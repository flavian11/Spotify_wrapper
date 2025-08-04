defmodule SpotifyWrapper.Repo do
  use Ecto.Repo,
    otp_app: :spotify_wrapper,
    adapter: Ecto.Adapters.Postgres
end
