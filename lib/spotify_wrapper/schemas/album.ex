defmodule SpotifyWrapper.Schemas.Album do
  use Ecto.Schema
  import Ecto.Changeset

  schema "albums" do
    field :name, :string
    field :release_date, :string
    field :spotify_id, :string

    belongs_to :artist, SpotifyWrapper.Schemas.Artist

    timestamps()
  end

  def changeset(album, attrs) do
    album
    |> cast(attrs, [:name, :release_date, :spotify_id, :artist_id])
    |> validate_required([:name, :release_date, :spotify_id, :artist_id])
    |> unique_constraint(:spotify_id)
  end
end
