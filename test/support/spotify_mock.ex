defmodule SpotifyWrapper.SpotifyMock do
  def search_artist("existing_artist") do
    {:ok,
     %{
       "artists" => %{
         "items" => [
           %{
             "id" => "spotify_artist_id",
             "name" => "Existing Artist",
             "external_urls" => %{"spotify" => "https://open.spotify.com/artist/123"},
             "followers" => %{"total" => 5000},
             "genres" => ["pop", "rock"],
             "images" => [
               %{"url" => "https://example.com/image.jpg", "height" => 640, "width" => 640}
             ],
             "popularity" => 85
           }
         ]
       }
     }}
  end

  def search_artist("nonexistent_artist") do
    {:ok,
     %{
       "artists" => %{
         "items" => []
       }
     }}
  end

  def search_artist(_), do: {:error, {:network_error, "Network timeout"}}

  def get_artist_albums("spotify_artist_id") do
    {:ok,
     %{
       "items" => [
         %{
           "id" => "album_id_1",
           "name" => "Album 1",
           "album_type" => "album",
           "release_date" => "2023-01-01",
           "total_tracks" => 10,
           "external_urls" => %{"spotify" => "https://open.spotify.com/album/1"},
           "images" => [
             %{"url" => "https://example.com/album1.jpg", "height" => 640, "width" => 640}
           ]
         },
         %{
           "id" => "album_id_2",
           "name" => "Album 2",
           "album_type" => "single",
           "release_date" => "2023-06-01",
           "total_tracks" => 1,
           "external_urls" => %{"spotify" => "https://open.spotify.com/album/2"},
           "images" => [
             %{"url" => "https://example.com/album2.jpg", "height" => 640, "width" => 640}
           ]
         }
       ]
     }}
  end

  def get_artist_albums(_), do: {:error, {:network_error, "Network timeout"}}
end
