defmodule SpotifyWrapper.SpotifyClientBehaviour do
  @callback search_artist(String.t()) :: {:ok, map()} | {:error, term()}
  @callback get_artist_albums(String.t()) :: {:ok, map()} | {:error, term()}
  @callback get_access_token() :: {:ok, String.t()} | {:error, term()}
end
