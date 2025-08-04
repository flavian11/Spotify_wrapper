defmodule SpotifyWrapper.Schemas.AlbumTest do
  use SpotifyWrapper.DataCase
  alias SpotifyWrapper.Schemas.Album

  describe "changeset/2" do
    test "with valid attributes" do
      artist = insert(:artist)

      attrs = %{
        name: "Test Album",
        spotify_id: "unique_album_id",
        artist_id: artist.id,
        album_type: "album",
        release_date: "2023-01-01",
        total_tracks: 12,
        external_urls: %{"spotify" => "https://open.spotify.com/album/123"},
        images: [%{"url" => "https://example.com/album.jpg", "height" => 640, "width" => 640}]
      }

      changeset = Album.changeset(%Album{}, attrs)
      assert changeset.valid?
    end

    test "requires name" do
      artist = insert(:artist)
      attrs = %{spotify_id: "unique_id", artist_id: artist.id}
      changeset = Album.changeset(%Album{}, attrs)

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).name
    end

    test "requires spotify_id" do
      artist = insert(:artist)
      attrs = %{name: "Test Album", artist_id: artist.id}
      changeset = Album.changeset(%Album{}, attrs)

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).spotify_id
    end

    test "requires artist_id" do
      attrs = %{name: "Test Album", spotify_id: "unique_id"}
      changeset = Album.changeset(%Album{}, attrs)

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).artist_id
    end

    test "validates spotify_id uniqueness" do
      album = insert(:album, spotify_id: "duplicate_album_id")

      attrs = %{
        name: "Another Album",
        spotify_id: "duplicate_album_id",
        release_date: "2023-06-01",
        artist_id: album.artist_id
      }

      changeset = Album.changeset(%Album{}, attrs)

      assert {:error, changeset} = Repo.insert(changeset)
      assert "has already been taken" in errors_on(changeset).spotify_id
    end
  end
end
