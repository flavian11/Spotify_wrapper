defmodule SpotifyWrapper.Schemas.ArtistTest do
  use SpotifyWrapper.DataCase
  alias SpotifyWrapper.Schemas.Artist

  describe "changeset/2" do
    test "with valid attributes" do
      attrs = %{
        name: "Test Artist",
        spotify_id: "unique_spotify_id",
        external_urls: %{"spotify" => "https://open.spotify.com/artist/123"},
        followers: %{"total" => 1000},
        genres: ["rock", "pop"],
        images: [%{"url" => "https://example.com/image.jpg", "height" => 640, "width" => 640}],
        popularity: 80
      }

      changeset = Artist.changeset(%Artist{}, attrs)
      assert changeset.valid?
    end

    test "requires name" do
      attrs = %{spotify_id: "unique_spotify_id"}
      changeset = Artist.changeset(%Artist{}, attrs)

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).name
    end

    test "requires spotify_id" do
      attrs = %{name: "Test Artist"}
      changeset = Artist.changeset(%Artist{}, attrs)

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).spotify_id
    end

    test "validates spotify_id uniqueness" do
      artist = insert(:artist, spotify_id: "duplicate_id")

      attrs = %{name: "Another Artist", spotify_id: "duplicate_id"}
      changeset = Artist.changeset(%Artist{}, attrs)

      assert {:error, changeset} = Repo.insert(changeset)
      assert "has already been taken" in errors_on(changeset).spotify_id
    end
  end
end
