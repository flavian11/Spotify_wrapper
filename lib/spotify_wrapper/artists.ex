defmodule SpotifyWrapper.Artists do
  @moduledoc """
  Artists and albums handling context
  """

  import Ecto.Query, warn: false
  alias SpotifyWrapper.Repo
  alias SpotifyWrapper.Schemas.{Artist, Album}
  alias SpotifyWrapper.SpotifyClient

  def get_or_create_artist_with_albums(artist_name) do
    case get_artist_by_name(artist_name) do
      nil ->
        fetch_and_store_artist(artist_name)

      artist ->
        albums = list_albums_by_artist(artist.id)
        {:ok, %{artist: artist, albums: albums}}
    end
  end

  defp get_artist_by_name(name) do
    from(a in Artist, where: ilike(a.name, ^name))
    |> Repo.one()
    |> Repo.preload(:albums)
  end

  defp fetch_and_store_artist(artist_name) do
    with {:ok, spotify_artist} <- SpotifyClient.search_artist(artist_name),
         {:ok, spotify_albums} <- SpotifyClient.get_artist_albums(spotify_artist["id"]) do
      case Repo.transaction(fn ->
             artist_attrs = %{
               name: spotify_artist["name"],
               spotify_id: spotify_artist["id"]
             }

             case create_artist(artist_attrs) do
               {:ok, artist} ->
                 albums =
                   Enum.map(spotify_albums, fn album_data ->
                     album_attrs = Map.put(album_data, :artist_id, artist.id)

                     case create_album(album_attrs) do
                       {:ok, album} ->
                         album

                       {:error, changeset} ->
                         Repo.rollback({:album_creation_failed, changeset})
                     end
                   end)

                 %{artist: artist, albums: albums}

               {:error, changeset} ->
                 Repo.rollback({:artist_creation_failed, changeset})
             end
           end) do
        {:ok, result} -> {:ok, result}
        {:error, reason} -> {:error, reason}
      end
    else
      {:error, :artist_not_found} ->
        {:error, {:spotify_error, "Artist '#{artist_name}' not found on Spotify"}}

      {:error, :missing_credentials} ->
        {:error, {:config_error, "Missing Spotify Credentials"}}

      {:error, {:auth_failed, status_code}} ->
        {:error, {:spotify_auth_error, "Spotify Auth failed (#{status_code})"}}

      {:error, {:api_error, status_code}} ->
        {:error, {:spotify_api_error, "Spotify API Error (#{status_code})"}}

      {:error, %HTTPoison.Error{reason: reason}} ->
        {:error, {:network_error, "Network Error: #{reason}"}}

      {:error, other} ->
        {:error, {:unknown_error, "Unknown Error: #{inspect(other)}"}}
    end
  end

  defp create_artist(attrs) do
    changeset = Artist.changeset(%Artist{}, attrs)

    case Repo.insert(changeset) do
      {:ok, artist} ->
        {:ok, artist}

      {:error, changeset} ->
        {:error, {:validation_error, changeset}}
    end
  end

  defp create_album(attrs) do
    changeset = Album.changeset(%Album{}, attrs)

    case Repo.insert(changeset) do
      {:ok, album} ->
        {:ok, album}

      {:error, changeset} ->
        {:error, {:validation_error, changeset}}
    end
  end

  defp list_albums_by_artist(artist_id) do
    from(a in Album,
      where: a.artist_id == ^artist_id,
      order_by: [desc: a.release_date]
    )
    |> Repo.all()
  end
end
