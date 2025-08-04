defmodule SpotifyWrapper.Schemas.Artist do
  use Ecto.Schema
  import Ecto.Changeset

  schema "artists" do
    field :name, :string
    field :spotify_id, :string

    has_many :albums, SpotifyWrapper.Schemas.Album

    timestamps()
  end

  def changeset(artist, attrs) do
    artist
    |> cast(attrs, [:name, :spotify_id])
    |> validate_required([:name, :spotify_id])
    |> unique_constraint(:spotify_id)
  end
end
