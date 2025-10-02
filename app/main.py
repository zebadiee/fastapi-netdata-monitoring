"""
FastAPI Application with Prometheus Metrics Integration
"""
import time
import random
from fastapi import FastAPI, Request, Response
from prometheus_client import Counter, Histogram, Gauge, generate_latest, CONTENT_TYPE_LATEST
from prometheus_client import REGISTRY
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Create FastAPI app
app = FastAPI(
    title="FastAPI Monitoring Demo",
    description="A sample FastAPI application with Prometheus metrics for Netdata monitoring",
    version="1.0.0"
)

# Prometheus Metrics
request_count = Counter(
    'fastapi_requests_total',
    'Total number of requests',
    ['method', 'endpoint', 'status']
)

request_duration = Histogram(
    'fastapi_request_duration_seconds',
    'Request duration in seconds',
    ['method', 'endpoint']
)

active_requests = Gauge(
    'fastapi_active_requests',
    'Number of active requests'
)

business_operations = Counter(
    'business_operations_total',
    'Total number of business operations',
    ['operation_type']
)

error_count = Counter(
    'fastapi_errors_total',
    'Total number of errors',
    ['error_type']
)

# Simulated application state
app_state = {
    'total_processed': 0,
    'cache_hits': 0,
    'cache_misses': 0
}

# Gauges for application state
processed_items_gauge = Gauge('app_processed_items_total', 'Total items processed')
cache_hit_rate = Gauge('app_cache_hit_rate', 'Cache hit rate percentage')


@app.middleware("http")
async def metrics_middleware(request: Request, call_next):
    """Middleware to track request metrics"""
    active_requests.inc()
    start_time = time.time()
    
    try:
        response = await call_next(request)
        duration = time.time() - start_time
        
        # Record metrics
        request_count.labels(
            method=request.method,
            endpoint=request.url.path,
            status=response.status_code
        ).inc()
        
        request_duration.labels(
            method=request.method,
            endpoint=request.url.path
        ).observe(duration)
        
        return response
    except Exception as e:
        error_count.labels(error_type=type(e).__name__).inc()
        raise
    finally:
        active_requests.dec()


@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "FastAPI + Netdata Monitoring Solution",
        "status": "operational",
        "endpoints": {
            "metrics": "/metrics",
            "health": "/health",
            "process": "/process",
            "stats": "/stats"
        }
    }


@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "timestamp": time.time(),
        "active_requests": active_requests._value._value
    }


@app.get("/process")
async def process_request():
    """Simulate a business operation"""
    # Simulate processing time
    processing_time = random.uniform(0.1, 0.5)
    time.sleep(processing_time)
    
    # Update metrics
    business_operations.labels(operation_type='process').inc()
    app_state['total_processed'] += 1
    processed_items_gauge.set(app_state['total_processed'])
    
    # Simulate cache hit/miss
    if random.random() > 0.3:
        app_state['cache_hits'] += 1
        cache_result = 'hit'
    else:
        app_state['cache_misses'] += 1
        cache_result = 'miss'
    
    # Update cache hit rate
    total_cache_ops = app_state['cache_hits'] + app_state['cache_misses']
    if total_cache_ops > 0:
        hit_rate = (app_state['cache_hits'] / total_cache_ops) * 100
        cache_hit_rate.set(hit_rate)
    
    return {
        "status": "success",
        "processing_time": round(processing_time, 3),
        "cache": cache_result,
        "processed_count": app_state['total_processed']
    }


@app.get("/stats")
async def get_stats():
    """Get application statistics"""
    total_cache_ops = app_state['cache_hits'] + app_state['cache_misses']
    hit_rate = (app_state['cache_hits'] / total_cache_ops * 100) if total_cache_ops > 0 else 0
    
    return {
        "total_processed": app_state['total_processed'],
        "cache_stats": {
            "hits": app_state['cache_hits'],
            "misses": app_state['cache_misses'],
            "hit_rate_percent": round(hit_rate, 2)
        },
        "active_requests": active_requests._value._value
    }


@app.get("/simulate-error")
async def simulate_error():
    """Endpoint to simulate an error for testing"""
    error_count.labels(error_type='simulated').inc()
    return {"error": "This is a simulated error"}, 500


@app.get("/metrics")
async def metrics():
    """Prometheus metrics endpoint"""
    return Response(
        content=generate_latest(REGISTRY),
        media_type=CONTENT_TYPE_LATEST
    )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, log_level="info")
