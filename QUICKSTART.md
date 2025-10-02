# Quick Start Guide

## 🚀 Launch in 3 Steps

### 1. Navigate to Project
```bash
cd /home/ubuntu/fastapi_netdata_monitoring
```

### 2. Launch Everything
```bash
./launch.sh
```

### 3. Access Services
- **FastAPI**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **Netdata**: http://localhost:19999

## 📊 View Metrics

1. Open Netdata: http://localhost:19999
2. Search for "prometheus_fastapi_app"
3. Generate traffic: Visit http://localhost:8000/process

## 🛑 Stop Services
```bash
docker compose down
```

## 🔄 Restart
```bash
docker compose restart
```

## 📝 View Logs
```bash
docker compose logs -f
```

## 💡 Test Commands

```bash
# Check health
curl http://localhost:8000/health

# Generate traffic
for i in {1..20}; do curl http://localhost:8000/process; sleep 1; done

# View stats
curl http://localhost:8000/stats | jq

# View raw metrics
curl http://localhost:8000/metrics
```

## ❓ Problems?

See the main **README.md** for detailed troubleshooting.
