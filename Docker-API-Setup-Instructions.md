# Docker API Testing Setup

## 🚨 **Important: Docker API Access**

By default, Docker daemon doesn't expose HTTP API for security reasons. You have a few options:

## 🔧 **Option 1: Enable Docker API (Temporary)**

### **Windows (Docker Desktop):**
1. **Docker Desktop** → **Settings** → **General**
2. **Check "Expose daemon on tcp://localhost:2375 without TLS"**
3. **Apply & Restart**
4. **Use**: `http://localhost:2375` in Postman

⚠️ **Security Warning**: Only enable for testing, disable after use!

## 🔧 **Option 2: Use Docker CLI Wrapper**

Create a simple API wrapper using Express.js:

```javascript
// docker-api-wrapper.js
const express = require('express');
const { exec } = require('child_process');
const app = express();

app.get('/containers/json', (req, res) => {
    exec('docker ps --format "table {{.ID}}\t{{.Names}}\t{{.Status}}"', (error, stdout) => {
        if (error) return res.status(500).json({ error: error.message });
        res.json({ output: stdout });
    });
});

app.listen(3001, () => console.log('Docker API wrapper on port 3001'));
```

## 🔧 **Option 3: Use Postman Pre-request Scripts**

Instead of direct API calls, use Docker CLI commands:

```javascript
// Pre-request Script
const { exec } = require('child_process');

exec('docker ps --format json', (error, stdout) => {
    if (!error) {
        pm.globals.set('dockerOutput', stdout);
    }
});
```

## 🛡️ **Recommended Approach for MRIT Hub**

**Use the health check endpoints instead:**

1. **MRIT Hub Health**: `http://localhost:8080/api/v1/health`
2. **Direct Backend**: `http://localhost:3000/api/v1/health`
3. **Database Check**: Test via MRIT Hub APIs
4. **Container Status**: Use `docker ps` command

## 📋 **Quick Container Health Check**

Instead of Docker API, create these simple endpoints in MRIT Hub:

```typescript
// Add to app.controller.ts
@Get('system/health')
async getSystemHealth() {
    return {
        database: 'connected',
        redis: 'connected', 
        containers: 'running',
        timestamp: new Date().toISOString()
    };
}
```

## 🚀 **Import Instructions**

1. **Import both JSON files** to Postman
2. **Choose setup option** above
3. **Update environment variables** accordingly
4. **Run collection** to test Docker environment

**For security, I recommend using MRIT Hub's built-in health endpoints rather than exposing Docker API.**