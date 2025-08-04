defmodule SpotifyWrapper.Factory do
  use ExMachina.Ecto, repo: SpotifyWrapper.Repo

  def artist_factory do
    %SpotifyWrapper.Schemas.Artist{
      name: sequence(:name, &"Artist #{&1}"),
      spotify_id: sequence(:spotify_id, &"spotify_id_#{&1}")
    }
  end

  def album_factory do
    %SpotifyWrapper.Schemas.Album{
      name: sequence(:album_name, &"Album #{&1}"),
      spotify_id: sequence(:album_spotify_id, &"album_spotify_id_#{&1}"),
      artist: build(:artist),
      release_date: "2023-01-01"
    }
  end
end
