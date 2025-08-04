Mox.defmock(HTTPoisonMock, for: HTTPoison.Base)
Mox.defmock(SpotifyClientMock, for: SpotifyWrapper.SpotifyClientBehaviour)

ExUnit.start()
Ecto.Adapters.SQL.Sandbox.mode(SpotifyWrapper.Repo, :manual)
