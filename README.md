# Orchid AIoT

IoT monitoring and control system for Phalaenopsis orchids.

## Architecture

```
project/
├── lib/           # Flutter mobile app
├── server/        # FastAPI backend
├── docker-compose.yml
└── mosquitto/     # MQTT broker config
```

## Quick Start (Docker)

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f backend

# Run IoT simulator (optional)
docker-compose --profile simulator up -d
```

## Services

| Service | Port | Description |
|---------|------|-------------|
| Backend | 8000 | FastAPI REST API + Socket.IO |
| PostgreSQL | 5432 | Relational database |
| InfluxDB | 8086 | Time-series database |
| Mosquitto | 1883 | MQTT broker |

## Flutter App

```bash
# Run with local backend
flutter run -d chrome --dart-define=API_URL=http://localhost:8000

# Run with production backend
flutter run --dart-define=API_URL=https://api.example.com
```

## API Endpoints

- `GET /api/sensors/latest` - Latest sensor readings
- `POST /api/actuators/control` - Control actuators
- `GET /health` - System health check

## Environment Variables

Backend (in docker-compose.yml):
- `DATABASE_URL` - PostgreSQL connection string
- `INFLUXDB_URL`, `INFLUXDB_TOKEN` - InfluxDB config
- `MQTT_HOST`, `MQTT_PORT` - MQTT broker
