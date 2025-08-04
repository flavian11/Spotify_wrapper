defmodule SpotifyWrapperWeb.ArtistController do
  use SpotifyWrapperWeb, :controller

  alias SpotifyWrapper.Artists
  require Logger

  def get_albums(conn, %{"name" => artist_name}) do
    case Artists.get_or_create_artist_with_albums(artist_name) do
      {:ok, %{artist: artist, albums: albums}} ->
        albums_data =
          Enum.map(albums, fn album ->
            %{
              name: album.name,
              release_date: album.release_date
            }
          end)

        json(conn, %{
          artist: artist.name,
          albums: albums_data
        })

      {:error, {:spotify_error, message}} ->
        conn
        |> put_status(:not_found)
        |> json(%{error: message, type: "spotify_error"})

      {:error, {:config_error, message}} ->
        conn
        |> put_status(:internal_server_error)
        |> json(%{error: message, type: "config_error"})

      {:error, {:spotify_auth_error, message}} ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: message, type: "auth_error"})

      {:error, {:spotify_api_error, message}} ->
        conn
        |> put_status(:bad_gateway)
        |> json(%{error: message, type: "api_error"})

      {:error, {:artist_creation_failed, {:validation_error, changeset}}} ->
        Logger.debug("Artist creation failed with validation error")
        errors = format_changeset_errors(changeset)

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          error: "Error during artist creation",
          details: errors,
          type: "database_error"
        })

      {:error, {:artist_creation_failed, changeset}} when is_struct(changeset, Ecto.Changeset) ->
        Logger.debug("Artist creation failed with changeset")
        errors = format_changeset_errors(changeset)

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          error: "Error during artist creation",
          details: errors,
          type: "database_error"
        })

      {:error, {:album_creation_failed, {:validation_error, changeset}}} ->
        errors = format_changeset_errors(changeset)

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          error: "Error during album creation",
          details: errors,
          type: "database_error"
        })

      {:error, {:album_creation_failed, changeset}} when is_struct(changeset, Ecto.Changeset) ->
        errors = format_changeset_errors(changeset)

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          error: "Error during album creation",
          details: errors,
          type: "database_error"
        })

      {:error, {:network_error, message}} ->
        conn
        |> put_status(:service_unavailable)
        |> json(%{error: message, type: "network_error"})

      {:error, {:unknown_error, message}} ->
        conn
        |> put_status(:internal_server_error)
        |> json(%{error: message, type: "unknown_error"})

      {:error, reason} ->
        Logger.error("Unhandled error: #{inspect(reason)}")

        conn
        |> put_status(:internal_server_error)
        |> json(%{
          error: "Internal Server Error",
          details: inspect(reason),
          type: "internal_error"
        })
    end
  end

  defp format_changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {message, opts} ->
      Regex.replace(~r"%{(\w+)}", message, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
