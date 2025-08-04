defmodule SpotifyWrapper.SpotifyClient do
  @moduledoc """
  Client to call spotify API
  """

  @base_url "https://api.spotify.com/v1"
  @auth_url "https://accounts.spotify.com/api/token"

  def search_artist(artist_name) do
    with {:ok, token} <- get_access_token(),
         {:ok, response} <-
           make_request("/search", %{q: artist_name, type: "artist", limit: 1}, token) do
      case response["artists"]["items"] do
        [artist | _] ->
          {:ok, artist}

        [] ->
          {:error, :artist_not_found}

        _ ->
          {:error, :unknown_error}
      end
    else
      {:error, :missing_credentials} ->
        {:error, {:config_error, "Missing Spotify Credentials"}}

      {:error, {:auth_failed, status_code}} ->
        {:error, {:spotify_auth_error, "Spotify Auth failed: (#{status_code})"}}

      {:error, {:api_error, status_code}} ->
        {:error, {:spotify_api_error, "Spotify API Error on search: (#{status_code})"}}

      {:error, %HTTPoison.Error{reason: reason}} ->
        {:error, {:network_error, "Network Error: #{reason}"}}

      {:error, other} ->
        {:error, {:search_error, "Error during artist search: #{inspect(other)}"}}
    end
  end

  def get_artist_albums(artist_id) do
    with {:ok, token} <- get_access_token(),
         {:ok, response} <-
           make_request(
             "/artists/#{artist_id}/albums",
             %{include_groups: "album", limit: 50},
             token
           ) do
      albums =
        Enum.map(response["items"], fn album ->
          %{
            name: album["name"],
            release_date: album["release_date"],
            spotify_id: album["id"]
          }
        end)

      {:ok, albums}
    else
      {:error, :missing_credentials} ->
        {:error, {:config_error, "Missing Spotify Credentials"}}

      {:error, {:auth_failed, status_code}} ->
        {:error, {:spotify_auth_error, "Spotify Auth failed: (#{status_code})"}}

      {:error, {:api_error, status_code}} ->
        {:error, {:spotify_api_error, "Spotify API Error on get albums: (#{status_code})"}}

      {:error, %HTTPoison.Error{reason: reason}} ->
        {:error, {:network_error, "Network Error on get albums: #{reason}"}}

      {:error, other} ->
        {:error, {:albums_fetch_error, "Error on get albums: #{inspect(other)}"}}
    end
  end

  defp get_access_token do
    client_id = Application.get_env(:spotify_wrapper, :spotify)[:client_id]
    client_secret = Application.get_env(:spotify_wrapper, :spotify)[:client_secret]

    with {:credentials, true} <-
           {:credentials, not is_nil(client_id) and not is_nil(client_secret)},
         credentials = Base.encode64("#{client_id}:#{client_secret}"),
         headers = [
           {"Authorization", "Basic #{credentials}"},
           {"Content-Type", "application/x-www-form-urlencoded"}
         ],
         body = "grant_type=client_credentials",
         {:ok, %HTTPoison.Response{status_code: 200, body: response_body}} <-
           HTTPoison.post(@auth_url, body, headers),
         {:ok, parsed_response} <- Jason.decode(response_body) do
      {:ok, parsed_response["access_token"]}
    else
      {:credentials, false} ->
        {:error, :missing_credentials}

      {:ok, %HTTPoison.Response{status_code: status_code, body: body}} ->
        case Jason.decode(body) do
          {:ok, %{"error_description" => description}} ->
            {:error, {:auth_failed, "#{status_code}: #{description}"}}

          _ ->
            {:error, {:auth_failed, status_code}}
        end

      {:error, %HTTPoison.Error{reason: reason}} ->
        {:error, {:network_error, "Network Error during auth: #{reason}"}}

      {:error, %Jason.DecodeError{}} ->
        {:error, {:json_decode_error, "Invalid JSON response from Spotify"}}

      {:error, other} ->
        {:error, {:auth_error, "Auth Error: #{inspect(other)}"}}
    end
  end

  defp make_request(endpoint, params, token) do
    url = @base_url <> endpoint
    query_string = URI.encode_query(params)
    full_url = "#{url}?#{query_string}"

    headers = [
      {"Authorization", "Bearer #{token}"},
      {"Content-Type", "application/json"}
    ]

    with {:ok, %HTTPoison.Response{status_code: 200, body: response_body}} <-
           HTTPoison.get(full_url, headers),
         {:ok, parsed_response} <- Jason.decode(response_body) do
      {:ok, parsed_response}
    else
      {:ok, %HTTPoison.Response{status_code: 401}} ->
        {:error, {:api_error, "Invalid or expired access token"}}

      {:ok, %HTTPoison.Response{status_code: 403}} ->
        {:error, {:api_error, "Forbidden access - check Spotify permission"}}

      {:ok, %HTTPoison.Response{status_code: 404}} ->
        {:error, {:api_error, "Resource not found"}}

      {:ok, %HTTPoison.Response{status_code: 429}} ->
        {:error, {:api_error, "Limit reach - Too much request"}}

      {:ok, %HTTPoison.Response{status_code: status_code, body: body}} ->
        case Jason.decode(body) do
          {:ok, %{"error" => %{"message" => message}}} ->
            {:error, {:api_error, "#{status_code}: #{message}"}}

          _ ->
            {:error, {:api_error, status_code}}
        end

      {:error, %HTTPoison.Error{reason: reason}} ->
        {:error, {:network_error, "Network Error: #{reason}"}}

      {:error, %Jason.DecodeError{}} ->
        {:error, {:json_decode_error, "Invalid JSON response from Spotify"}}

      {:error, other} ->
        {:error, {:request_error, "Error during request: #{inspect(other)}"}}
    end
  end
end
