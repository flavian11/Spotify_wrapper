defmodule SpotifyWrapper.Repo.Migrations.CreateAlbums do
  use Ecto.Migration

  def change do
    create table(:albums) do
      add :name, :string, null: false
      add :release_date, :string, null: false
      add :spotify_id, :string, null: false
      add :artist_id, references(:artists, on_delete: :delete_all), null: false

      timestamps()
    end

    create unique_index(:albums, [:spotify_id])
    create index(:albums, [:artist_id])
    create index(:albums, [:release_date])
  end
end
