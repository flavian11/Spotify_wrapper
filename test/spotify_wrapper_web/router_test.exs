defmodule SpotifyWrapperWeb.RouterTest do
  use SpotifyWrapperWeb.ConnCase

  test "GET /api/artists/:name/albums route exists", %{conn: conn} do
    artist = insert(:artist, name: "Route Test Artist")
    insert(:album, artist: artist)

    conn = get(conn, ~p"/api/artists/Route Test Artist/albums")

    # Should not return 404 (route not found)
    refute conn.status == 404
  end

  test "invalid routes return 404", %{conn: conn} do
    conn = get(conn, "/api/invalid/route")
    assert conn.status == 404
  end
end
