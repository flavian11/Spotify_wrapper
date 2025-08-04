defmodule SpotifyWrapperWeb.ArtistControllerTest do
  use SpotifyWrapperWeb.ConnCase
  import Mox

  setup :verify_on_exit!

  describe "GET /api/artists/:name/albums" do
    test "returns albums for existing artist", %{conn: conn} do
      artist = insert(:artist, name: "Test Artist")
      album1 = insert(:album, artist: artist, name: "Album 1", release_date: "2023-01-01")
      album2 = insert(:album, artist: artist, name: "Album 2", release_date: "2023-06-01")

      conn = get(conn, ~p"/api/artists/Test Artist/albums")

      response = json_response(conn, 200)

      assert response["artist"] == "Test Artist"
      assert length(response["albums"]) == 2

      # Ignore albums order
      album_names = Enum.map(response["albums"], & &1["name"])
      assert "Album 1" in album_names
      assert "Album 2" in album_names

      album1_data = Enum.find(response["albums"], &(&1["name"] == "Album 1"))
      album2_data = Enum.find(response["albums"], &(&1["name"] == "Album 2"))

      assert album1_data["release_date"] == "2023-01-01"
      assert album2_data["release_date"] == "2023-06-01"
    end

    test "handles special characters in artist names", %{conn: conn} do
      artist = insert(:artist, name: "Café Tacvba")
      insert(:album, artist: artist, name: "Special Album")

      conn = get(conn, ~p"/api/artists/Café Tacvba/albums")

      assert %{
               "artist" => "Café Tacvba",
               "albums" => [%{"name" => "Special Album"}]
             } = json_response(conn, 200)
    end
  end
end
