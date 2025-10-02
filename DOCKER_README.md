# Docker Setup for Lidium v111 Server

This Docker setup replicates the functionality of the `launch.bat` file to run the Lidium MapleStory v111 server emulator in a containerized environment.

## Prerequisites

- Docker
- Docker Compose

## Quick Start

1. **Build and run the complete setup:**

   ```bash
   docker-compose up --build
   ```

2. **Run in detached mode:**
   ```bash
   docker-compose up -d --build
   ```

## What the Docker Setup Does

The Docker configuration replicates the `launch.bat` functionality:

### Original launch.bat:

```batch
@echo off
@title v111 Server Console
set CLASSPATH=.;dist\lidium.jar;lib\*
java -server -Dnet.sf.odinms.wzpath=wz\ server.Start
pause
```

### Docker equivalent:

- Sets up Java 17 environment (meets Java 16+ requirement)
- Creates the same CLASSPATH configuration
- Runs with the same JVM arguments
- Includes MySQL database setup
- Handles container networking

## Services

### MySQL Database (`mysql`)

- **Image:** mysql:8.0
- **Database:** Lidium
- **Root Password:** rootpassword
- **Port:** 3306
- **Initialization:** Automatically loads `sql/aio/lidium.sql`

### Lidium Server (`lidium_server`)

- **Build:** Uses local Dockerfile
- **Ports:**
  - 8484 (Login server)
  - 7575 (Channel server)
  - 8585 (World server)
- **Dependencies:** Waits for MySQL to be healthy

## Configuration Files

The setup uses these configuration files:

- `db.docker.properties` - Database configuration for Docker
- `channel.properties` - Channel server settings
- `worldGMS.properties` - World server settings
- `recvopsGMS.properties` - Receive operations
- `sendopsGMS.properties` - Send operations
- `logging.properties` - Logging configuration

## Commands

### Start the server:

```bash
docker-compose up --build
```

### Stop the server:

```bash
docker-compose down
```

### View logs:

```bash
docker-compose logs -f lidium_server
```

### Rebuild after changes:

```bash
docker-compose down
docker-compose up --build
```

### Access MySQL directly:

```bash
docker exec -it lidium_mysql mysql -u root -p
# Password: rootpassword
```

## Troubleshooting

1. **Port conflicts:** Make sure ports 3306, 7575, 8484, and 8585 are not in use
2. **Database connection issues:** Check that MySQL container is healthy
3. **Build issues:** Ensure all required files are present in the project directory

## File Structure

The Docker setup expects this file structure:

```
/
├── Dockerfile
├── docker-compose.yml
├── db.docker.properties
├── launch.bat (original)
├── lib/
│   ├── lidium.jar
│   └── [other jar files]
├── sql/
│   └── aio/
│       └── lidium.sql
├── wz/
└── [configuration files]
```

## Environment Variables

You can customize the database connection by modifying the environment variables in `docker-compose.yml`:

- `DB_HOST`
- `DB_PORT`
- `DB_NAME`
- `DB_USER`
- `DB_PASSWORD`

