# Spotify Wrapper

An Elixir/Phoenix API that fetches artist information and their albums from the Spotify API, with database caching.

## 🚀 Features

- Artist search via Spotify API
- Automatic album retrieval for artists
- Database caching of data
- Robust error handling
- Simple REST API

## 📋 Prerequisites

Before getting started, make sure you have installed:

- **Elixir** (version 1.14 or higher)
- **Erlang/OTP** (version 25 or higher)
- **PostgreSQL** (version 12 or higher)

### Check installed versions

```bash
elixir --version
psql --version
```

## 🔧 Configuration

### 1. Clone the project

```bash
git clone <https://github.com/flavian11/Spotify_wrapper.git>
cd spotify_wrapper
```

### 2. Spotify Configuration

1. Create an application on [Spotify Developer Dashboard](https://developer.spotify.com/dashboard)
2. Get your `Client ID` and `Client Secret`
3. Copy the env file:

```bash
cp .env.example .env
```

4. Edit `.env` and add your Spotify credentials:

### 3. Database Configuration

1. Create a PostgreSQL user (optional):

```sql
CREATE USER spotify_wrapper WITH PASSWORD 'postgres';
CREATE DATABASE spotify_wrapper_dev OWNER spotify_wrapper;
```

2. Check the configuration in `.env`:

## 🛠️ Installation and Launch

### 1. Install dependencies

```bash
# Elixir dependencies
mix deps.get
```

### 2. Setup database

```bash
# Create database
mix ecto.create

# Run migrations
mix ecto.migrate
```

### 3. Start the server

```bash
# In development mode
mix phx.server

# Or with interactive shell
iex -S mix phx.server
```

The server will be accessible at: http://localhost:4000

## 📡 API Usage

### Get artist albums

```bash
GET /api/artists/{artist_name}/albums
```

**Example:**

```bash
curl "http://localhost:4000/api/artists/Coldplay/albums"
```

**Response:**

```json
{
  "artist": "Coldplay",
  "albums": [
    {
      "name": "Music of the Spheres",
      "release_date": "2021-10-15"
    },
    {
      "name": "Everyday Life",
      "release_date": "2019-11-22"
    }
  ]
}
```

### Error Handling

The API returns different error types with appropriate HTTP status codes:

- `404` - Artist not found on Spotify
- `401` - Spotify authentication error
- `422` - Validation error (database data)
- `500` - Internal server error
- `503` - Service unavailable (network)

## 🧪 Testing

### Test Configuration

Before running tests, install test dependencies:

```bash
mix deps.get
```

Make sure these dependencies are in your `mix.exs`:

```elixir
defp deps do
  [
    # ... other dependencies
    {:ex_machina, "~> 2.7", only: :test},
    {:mox, "~> 1.0", only: :test}
  ]
end
```

### Running Tests

```bash
# Run all tests
mix test

# Tests with code coverage
mix test --cover

# Tests in watch mode (automatic rerun)
mix test.watch

# Tests with detailed output
mix test --trace

# Parallel tests (faster)
mix test --max-cases 4
```

### Tests by Category

```bash
# Schema tests only
mix test test/spotify_wrapper/schemas/

# Controller tests only
mix test test/spotify_wrapper_web/controllers/

# Spotify client tests
mix test test/spotify_wrapper/artists_test.exs
```

## 🔍 Database

### Structure

The project uses two main tables:

- `artists` - Store artist information
- `albums` - Store albums with reference to artist

### Useful Commands

```bash
# Reset database
mix ecto.reset

# Rollback last migration
mix ecto.rollback

# Migration status
mix ecto.migrations
```

## 📝 Logs and Debugging

Logs are configured at `:debug` level in development. You can adjust the level in `config/dev.exs`:

```elixir
config :logger, level: :info  # or :debug, :warn, :error
```

## 🚨 Common Issues Resolution

### PostgreSQL Connection Error

```bash
# Check that PostgreSQL is started
sudo service postgresql start  # Linux
brew services start postgresql  # macOS
```

### "Port already in use" Error

```bash
# Find process using port 4000
lsof -i :4000

# Kill the process
kill -9 <PID>
```

### Spotify Credentials Error

Check that your `client_id` and `client_secret` are correctly configured in `.env`.

### Compilation Errors

```bash
# Clean and recompile
mix clean
mix compile
```

## 🏗️ Project Architecture

```
lib/
├── spotify_wrapper/           # Business logic
│   ├── artists.ex            # Artists context
│   ├── schemas/              # Ecto schemas
│   └── spotify_client.ex     # Spotify API client
├── spotify_wrapper_web/      # Web interface
│   ├── controllers/          # Phoenix controllers
│   ├── router.ex            # Routing
│   └── endpoint.ex          # HTTP entry point
config/                       # Configuration
priv/repo/migrations/         # Database migrations
test/                        # Tests
```

## 🤝 Contributing

1. Fork the project
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

For any questions or issues, feel free to open an issue on the repository.
