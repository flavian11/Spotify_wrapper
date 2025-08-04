defmodule SpotifyWrapper.ArtistsTest do
  use SpotifyWrapper.DataCase
  alias SpotifyWrapper.Artists
  alias SpotifyWrapper.Schemas.{Artist, Album}

  import Mox
  setup :verify_on_exit!

  describe "get_or_create_artist_with_albums/1" do
    test "returns existing artist with albums from database" do
      artist = insert(:artist, name: "Existing Artist", spotify_id: "existing_id")
      album1 = insert(:album, artist: artist, name: "Album 1")
      album2 = insert(:album, artist: artist, name: "Album 2")

      assert {:ok, %{artist: returned_artist, albums: albums}} =
               Artists.get_or_create_artist_with_albums("Existing Artist")

      assert returned_artist.id == artist.id
      assert length(albums) == 2
      album_names = Enum.map(albums, & &1.name)
      assert "Album 1" in album_names
      assert "Album 2" in album_names
    end

    test "case insensitive artist search" do
      artist = insert(:artist, name: "Test Artist")
      insert(:album, artist: artist)

      assert {:ok, _} = Artists.get_or_create_artist_with_albums("test artist")
      assert {:ok, _} = Artists.get_or_create_artist_with_albums("TEST ARTIST")
      assert {:ok, _} = Artists.get_or_create_artist_with_albums("Test Artist")
    end
  end
end
