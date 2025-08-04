defmodule SpotifyWrapper.Mocks do
  # Define all mocks here
  Mox.defmock(HTTPoisonMock, for: HTTPoison.Base)
  Mox.defmock(SpotifyClientMock, for: SpotifyWrapper.SpotifyClientBehaviour)
end
