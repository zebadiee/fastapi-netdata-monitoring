# FastAPI + Netdata Monitoring Solution

A complete, production-ready monitoring solution combining FastAPI with Prometheus metrics and Netdata real-time dashboard. **Works without sudo/root access** using Docker containers.

## 🎯 What This Solution Does

This project provides:

- **FastAPI Application**: A sample web application with built-in Prometheus metrics
- **Netdata Dashboard**: Real-time monitoring and visualization of application metrics
- **Automatic Setup**: Single-command deployment with verification
- **No Root Required**: Runs entirely in Docker containers without sudo access

### Key Features

✅ Real-time application monitoring  
✅ Prometheus metrics collection  
✅ Interactive Netdata dashboard  
✅ Request tracking and performance metrics  
✅ Business operation counters  
✅ Cache hit rate monitoring  
✅ Error tracking and alerting  
✅ Auto-verification and health checks  

## 📋 Prerequisites

You need Docker and Docker Compose installed on your system. **No root/sudo access required** for running the application (only for initial Docker installation).

### Install Docker

If you don't have Docker installed:

**Ubuntu/Debian:**
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

**Then log out and log back in** for group changes to take effect.

**Verify Docker is working:**
```bash
docker --version
docker compose version
docker ps
```

### System Requirements

- **Docker**: Version 20.10 or higher
- **Docker Compose**: Version 2.0 or higher (or standalone 1.29+)
- **RAM**: At least 2GB available
- **Disk**: At least 1GB free space
- **Ports**: 8000 and 19999 must be available

## 🚀 Quick Start

### Launch Everything (Single Command)

```bash
cd /home/ubuntu/fastapi_netdata_monitoring
./launch.sh
```

That's it! The launcher script will:

1. ✓ Check Docker and Docker Compose availability
2. ✓ Clean up any existing containers
3. ✓ Build the FastAPI application
4. ✓ Start both FastAPI and Netdata services
5. ✓ Verify all services are healthy
6. ✓ Generate test traffic to populate metrics
7. ✓ Display access URLs and next steps

### Expected Output

```
╔══════════════════════════════════════════════════════════╗
║                                                          ║
║     FastAPI + Netdata Monitoring Solution Launcher      ║
║                                                          ║
╚══════════════════════════════════════════════════════════╝

[INFO] Checking Docker availability...
[SUCCESS] Docker is available
[INFO] Checking Docker Compose availability...
[SUCCESS] Docker Compose (plugin) is available
[INFO] Building and starting services...
[SUCCESS] Services started successfully
...
╔══════════════════════════════════════════════════════════╗
║                                                          ║
║            🎉 Setup completed successfully! 🎉           ║
║                                                          ║
╚══════════════════════════════════════════════════════════╝
```

## 🌐 Accessing Your Services

Once launched, access your services at:

| Service | URL | Description |
|---------|-----|-------------|
| **FastAPI App** | http://localhost:8000 | Main API endpoint |
| **API Documentation** | http://localhost:8000/docs | Interactive Swagger UI |
| **Prometheus Metrics** | http://localhost:8000/metrics | Raw metrics in Prometheus format |
| **Netdata Dashboard** | http://localhost:19999 | Real-time monitoring dashboard |

### FastAPI Endpoints

- `GET /` - Root endpoint with service info
- `GET /health` - Health check endpoint
- `GET /process` - Simulate a business operation (generates metrics)
- `GET /stats` - View application statistics
- `GET /metrics` - Prometheus metrics endpoint
- `GET /docs` - Interactive API documentation

## 📊 Viewing Metrics in Netdata

1. Open http://localhost:19999 in your browser
2. In the Netdata dashboard, scroll down or use the search bar
3. Look for sections labeled **"prometheus_fastapi_app"**
4. You'll see charts for:
   - Request rates (`fastapi_requests_total`)
   - Request duration (`fastapi_request_duration_seconds`)
   - Active requests (`fastapi_active_requests`)
   - Business operations (`business_operations_total`)
   - Error counts (`fastapi_errors_total`)
   - Cache hit rates (`app_cache_hit_rate`)
   - Processed items (`app_processed_items_total`)

### Generating Test Traffic

To see metrics in action:

```bash
# Generate some traffic
for i in {1..20}; do
  curl http://localhost:8000/process
  sleep 1
done

# Check statistics
curl http://localhost:8000/stats | jq
```

Or visit http://localhost:8000/process in your browser multiple times.

## 🛠️ Management Commands

### View Logs

```bash
cd /home/ubuntu/fastapi_netdata_monitoring
docker compose logs -f
```

View logs for specific service:
```bash
docker compose logs -f fastapi
docker compose logs -f netdata
```

### Stop Services

```bash
cd /home/ubuntu/fastapi_netdata_monitoring
docker compose down
```

### Restart Services

```bash
cd /home/ubuntu/fastapi_netdata_monitoring
docker compose restart
```

### Stop and Remove Everything (Including Volumes)

```bash
cd /home/ubuntu/fastapi_netdata_monitoring
docker compose down -v
```

### Check Container Status

```bash
docker ps
# or
cd /home/ubuntu/fastapi_netdata_monitoring
docker compose ps
```

### Monitor Resource Usage

```bash
docker stats
```

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                    User Browser                     │
└──────────────┬──────────────────────┬───────────────┘
               │                      │
               │ Port 8000            │ Port 19999
               │                      │
┌──────────────▼──────────────┐  ┌───▼────────────────┐
│                             │  │                    │
│   FastAPI Application       │  │  Netdata Dashboard │
│   - REST API                │  │  - Real-time UI    │
│   - Business Logic          │  │  - Metrics Charts  │
│   - Prometheus /metrics     │◄─┤  - Alerts          │
│                             │  │                    │
└─────────────────────────────┘  └────────────────────┘
         (Container)                   (Container)
               │                            │
               └────────────┬───────────────┘
                            │
                  ┌─────────▼──────────┐
                  │  Docker Network    │
                  │   (monitoring)     │
                  └────────────────────┘
```

### Components

1. **FastAPI Application Container**
   - Python 3.11-slim base image
   - FastAPI with Uvicorn ASGI server
   - Prometheus client library
   - Custom metrics and middleware
   - Exposes port 8000

2. **Netdata Container**
   - Official Netdata image
   - Configured Prometheus collector
   - Scrapes FastAPI metrics every 5 seconds
   - Exposes port 19999
   - Persists data in Docker volumes

3. **Docker Network**
   - Bridge network for container communication
   - Allows Netdata to reach FastAPI at `http://fastapi:8000`
   - Isolated from host network

## 📈 Available Metrics

The FastAPI application exposes the following Prometheus metrics:

### Request Metrics

- **`fastapi_requests_total`** (Counter)
  - Total number of requests
  - Labels: `method`, `endpoint`, `status`

- **`fastapi_request_duration_seconds`** (Histogram)
  - Request processing duration
  - Labels: `method`, `endpoint`

- **`fastapi_active_requests`** (Gauge)
  - Number of requests currently being processed

### Business Metrics

- **`business_operations_total`** (Counter)
  - Total business operations performed
  - Labels: `operation_type`

- **`app_processed_items_total`** (Gauge)
  - Total number of items processed

- **`app_cache_hit_rate`** (Gauge)
  - Cache hit rate percentage (0-100)

### Error Metrics

- **`fastapi_errors_total`** (Counter)
  - Total errors encountered
  - Labels: `error_type`

## 🐛 Troubleshooting

### Issue: "Docker daemon is not running"

**Solution:**
```bash
# Start Docker service (requires sudo)
sudo systemctl start docker

# Or on macOS with Docker Desktop, start the app
```

### Issue: "Permission denied" when running Docker

**Solution:**
```bash
# Add your user to docker group (requires sudo, one-time setup)
sudo usermod -aG docker $USER

# Log out and log back in for changes to take effect
# Then verify:
docker ps
```

### Issue: "Port already in use"

**Solution:**
```bash
# Check what's using the ports
sudo lsof -i :8000
sudo lsof -i :19999

# Stop the conflicting service or change ports in docker-compose.yml
```

### Issue: Services don't start

**Solution:**
```bash
# View detailed logs
cd /home/ubuntu/fastapi_netdata_monitoring
docker compose logs

# Try complete cleanup and restart
docker compose down -v
./launch.sh
```

### Issue: Netdata doesn't show FastAPI metrics

**Troubleshooting steps:**

1. **Verify FastAPI metrics endpoint:**
   ```bash
   curl http://localhost:8000/metrics
   # Should show Prometheus format metrics
   ```

2. **Check Netdata can reach FastAPI:**
   ```bash
   docker exec netdata_monitor curl http://fastapi:8000/metrics
   # Should show metrics from inside Netdata container
   ```

3. **Check Netdata Prometheus collector logs:**
   ```bash
   docker logs netdata_monitor 2>&1 | grep -i prometheus
   ```

4. **Verify configuration is mounted:**
   ```bash
   docker exec netdata_monitor cat /etc/netdata/go.d/prometheus.conf
   ```

5. **Wait a bit longer** - Netdata can take 1-2 minutes to start collecting

### Issue: Container keeps restarting

**Solution:**
```bash
# Check container logs
docker logs fastapi_app
docker logs netdata_monitor

# Check if health checks are passing
docker compose ps
```

### Issue: Out of disk space

**Solution:**
```bash
# Clean up Docker resources
docker system prune -a --volumes

# Warning: This removes all unused Docker resources
```

## 🔒 Security Notes

- This setup is designed for **development/testing** environments
- For production:
  - Add authentication to Netdata dashboard
  - Use HTTPS/TLS
  - Implement rate limiting
  - Add proper firewall rules
  - Use secrets management for credentials
  - Regular security updates

## 🧪 Testing the Setup

### Automated Test Script

```bash
# Test all endpoints
curl http://localhost:8000/
curl http://localhost:8000/health
curl http://localhost:8000/stats

# Generate load
for i in {1..50}; do
  curl -s http://localhost:8000/process > /dev/null
done

# Check metrics
curl http://localhost:8000/metrics | grep fastapi_requests_total

# Verify Netdata is collecting
sleep 30
curl -s http://localhost:19999 | grep -q "netdata" && echo "✓ Netdata is working"
```

## 📁 Project Structure

```
fastapi_netdata_monitoring/
├── app/
│   ├── main.py              # FastAPI application with metrics
│   ├── requirements.txt     # Python dependencies
│   └── Dockerfile           # FastAPI container definition
├── netdata_config/
│   └── go.d/
│       └── prometheus.conf  # Netdata Prometheus collector config
├── docker-compose.yml       # Multi-container orchestration
├── launch.sh               # Automated launcher script
├── .env.example            # Environment variables template
├── .gitignore              # Git ignore file
└── README.md               # This file
```

## 🔧 Customization

### Add More Metrics

Edit `app/main.py` and add new Prometheus metrics:

```python
from prometheus_client import Counter, Gauge, Histogram

# Example: Add a new counter
my_custom_metric = Counter(
    'my_custom_metric_total',
    'Description of my metric',
    ['label1', 'label2']
)

# Use it in your endpoint
@app.get("/my-endpoint")
async def my_endpoint():
    my_custom_metric.labels(label1='value1', label2='value2').inc()
    return {"status": "ok"}
```

### Change Ports

Edit `docker-compose.yml`:

```yaml
services:
  fastapi:
    ports:
      - "8080:8000"  # Change host port
  netdata:
    ports:
      - "20000:19999"  # Change host port
```

### Adjust Netdata Collection Interval

Edit `netdata_config/go.d/prometheus.conf`:

```yaml
jobs:
  - name: fastapi_app
    url: http://fastapi:8000/metrics
    update_every: 10  # Change from 5 to 10 seconds
```

## 🤝 Contributing

This is a template project. Feel free to:

- Add more FastAPI endpoints
- Implement additional metrics
- Enhance Netdata dashboards
- Add alerting rules
- Integrate with other monitoring tools

## 📝 License

This project is provided as-is for educational and development purposes.

## 🆘 Support

For issues related to:
- **Docker**: https://docs.docker.com/
- **FastAPI**: https://fastapi.tiangolo.com/
- **Netdata**: https://learn.netdata.cloud/
- **Prometheus**: https://prometheus.io/docs/

## 🎓 Learning Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Prometheus Best Practices](https://prometheus.io/docs/practices/naming/)
- [Netdata Documentation](https://learn.netdata.cloud/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)

---

**Made with ❤️ for monitoring enthusiasts**
