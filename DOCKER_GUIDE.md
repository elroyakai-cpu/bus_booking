# Bus Booking System - Docker Setup & Deployment Guide

## Quick Start

### Prerequisites
- Docker installed ([Download](https://www.docker.com/products/docker-desktop))
- Docker Compose installed (comes with Docker Desktop)
- Git (optional, for version control)

### 1. Clone or Extract the Project
```bash
cd bus_booking
```

### 2. Configure Environment Variables
```bash
# Copy the example env file
cp .env.example .env

# Edit .env with your actual values
# Change these critical values:
# - MYSQL_ROOT_PASSWORD
# - MYSQL_PASSWORD
# - SECRET_KEY (generate a strong one)
```

### 3. Build and Start Services
```bash
# Build and start all containers
docker-compose up -d

# View logs
docker-compose logs -f

# View logs for specific service
docker-compose logs -f app
docker-compose logs -f mysql
```

### 4. Initialize Database
```bash
# The database scripts run automatically on first startup
# But if you need to manually initialize:
docker-compose exec mysql mysql -u root -p$MYSQL_ROOT_PASSWORD < db_setup.sql
```

### 5. Access the Application
- **Web App**: http://localhost or http://localhost:5000
- **phpMyAdmin** (if added): http://localhost:8080
- **MySQL**: localhost:3306

## Common Docker Commands

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# Rebuild images
docker-compose build --no-cache

# View running containers
docker-compose ps

# Execute command in container
docker-compose exec app python -m pytest
docker-compose exec mysql mysql -u root -p bus_booking

# View container logs
docker-compose logs -f app
docker-compose logs mysql

# Remove everything (including volumes)
docker-compose down -v

# View resource usage
docker stats
```

## Production Deployment

### Using Docker Hub

1. **Build and tag image**:
```bash
docker build -t yourusername/bus-booking:1.0 .
```

2. **Push to Docker Hub**:
```bash
docker login
docker push yourusername/bus-booking:1.0
```

3. **Pull on production server**:
```bash
docker pull yourusername/bus-booking:1.0
docker-compose up -d
```

### Using Docker Swarm

```bash
docker swarm init
docker stack deploy -c docker-compose.yml bus_booking
```

### Using Kubernetes

```bash
# Create Kubernetes manifests from docker-compose
kompose convert -f docker-compose.yml -o k8s/

# Deploy to cluster
kubectl apply -f k8s/
```

## Environment Variables

See `.env.example` for all available options. Key variables:

- `FLASK_ENV`: Set to `production` for production
- `SECRET_KEY`: Change to a random secure string
- `MYSQL_PASSWORD`: Change to a strong password
- `MYSQL_ROOT_PASSWORD`: Change to a strong password

## Security Best Practices

1. **Change all default passwords** in `.env`
2. **Use secrets management** for sensitive data
3. **Enable HTTPS** with SSL certificates
4. **Regular backups** of MySQL volumes
5. **Update base images** regularly
6. **Use non-root user** (app runs as appuser)
7. **Network isolation** with Docker networks
8. **Resource limits** (add to docker-compose.yml if needed)

## Backup and Restore

### Backup Database
```bash
docker-compose exec mysql mysqldump -u bus_user -p bus_booking > backup.sql
```

### Restore Database
```bash
docker-compose exec -T mysql mysql -u bus_user -p bus_booking < backup.sql
```

### Backup Volumes
```bash
docker run --rm -v bus_booking_mysql_data:/data -v $(pwd):/backup \
  alpine tar czf /backup/mysql_backup.tar.gz -C /data .
```

## Troubleshooting

### Application won't start
```bash
docker-compose logs app
docker-compose ps
```

### Database connection issues
```bash
docker-compose exec mysql mysql -u root -p -e "SHOW DATABASES;"
docker-compose exec app python -c "from app import create_app; app = create_app()"
```

### Port already in use
```bash
# Change port in docker-compose.yml:
# ports:
#   - "8000:5000"  # Use 8000 instead of 5000
```

### Rebuild without cache
```bash
docker-compose build --no-cache
docker-compose up -d
```

## File Structure

```
bus_booking/
├── Dockerfile                 # App container configuration
├── docker-compose.yml        # Multi-container orchestration
├── .env.example             # Example environment variables
├── .dockerignore            # Files to exclude from Docker image
├── app.py                   # Flask application factory
├── requirements.txt         # Python dependencies
├── db_setup.sql            # Database schema
├── db_user_setup.sql       # Database user setup
├── db_seed.sql             # Sample data
├── nginx.conf              # Nginx reverse proxy config
├── config.py               # Application configuration
├── wsgi.py                 # WSGI entry point
├── blueprints/             # Flask blueprints
├── templates/              # HTML templates
├── static/                 # Static files (CSS, JS, images)
└── utils/                  # Utility modules
```

## Next Steps

1. Test locally with `docker-compose up`
2. Configure `.env` with production values
3. Push to Docker Hub or private registry
4. Deploy to production server
5. Set up automated backups
6. Monitor container health and logs

## Support

For issues or questions, check:
- Docker logs: `docker-compose logs`
- Application errors: Check Flask debug output
- Database issues: Check MySQL container logs
