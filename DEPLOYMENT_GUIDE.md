# Deployment Guide - Bogreol API

This guide provides step-by-step instructions for deploying the Bookshelf API.

## Prerequisites

### Required Software
- **Java Development Kit (JDK) 17 or higher**
  ```bash
  java -version
  # Should show version 17 or higher
  ```

- **Maven 3.6+**
  ```bash
  mvn -version
  ```

- **PostgreSQL 12+**
  ```bash
  psql --version
  ```

## Local Development Setup

### Step 1: Database Setup

1. **Start PostgreSQL Service**
   ```bash
   # On Linux/Mac
   sudo service postgresql start
   
   # On Mac with Homebrew
   brew services start postgresql
   
   # On Windows
   # Start PostgreSQL from Services or pgAdmin
   ```

2. **Create Database**
   ```bash
   # Connect to PostgreSQL
   psql -U postgres
   
   # Create database
   CREATE DATABASE bookshelf;
   
   # Exit
   \q
   ```

3. **Or use the provided SQL script**
   ```bash
   psql -U postgres -f database-setup.sql
   ```

### Step 2: Configure Database Connection

Edit `src/main/resources/META-INF/persistence.xml`:

```xml
<property name="jakarta.persistence.jdbc.url" value="jdbc:postgresql://localhost:5432/bookshelf"/>
<property name="jakarta.persistence.jdbc.user" value="YOUR_DB_USER"/>
<property name="jakarta.persistence.jdbc.password" value="YOUR_DB_PASSWORD"/>
```

### Step 3: Build the Project

```bash
# Clean and compile
mvn clean compile

# Run tests (if available)
mvn test

# Package into JAR
mvn clean package
```

This will create `target/app.jar`

### Step 4: Run the Application

```bash
java -jar target/app.jar
```

The API will start on `http://localhost:7070`

### Step 5: Verify Installation

```bash
# Test server is running
curl http://localhost:7070/

# Test API registration
curl -X POST http://localhost:7070/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test123"}'
```

## Production Deployment

### Environment Variables

Create a `.env` file or set environment variables:

```bash
export SERVER_PORT=7070
export DB_HOST=your-db-host
export DB_PORT=5432
export DB_NAME=bookshelf
export DB_USER=your-db-user
export DB_PASSWORD=your-db-password
export JWT_SECRET=your-256-bit-secret-key-change-this-in-production
```

### Update Code for Environment Variables

Before production deployment, update these files:

**JwtUtil.java:**
```java
private static final String SECRET_KEY = System.getenv("JWT_SECRET");
```

**persistence.xml:**
```xml
<property name="jakarta.persistence.jdbc.url" 
          value="${env.DB_URL:jdbc:postgresql://localhost:5432/bookshelf}"/>
<property name="jakarta.persistence.jdbc.user" value="${env.DB_USER:postgres}"/>
<property name="jakarta.persistence.jdbc.password" value="${env.DB_PASSWORD}"/>
```

### Security Hardening

1. **Change JWT Secret**
   - Generate a strong 256-bit secret key
   - Store in environment variables, not in code

2. **Database Security**
   - Use strong database passwords
   - Restrict database access to application server only
   - Use SSL/TLS for database connections

3. **HTTPS/TLS**
   - Configure reverse proxy (Nginx/Apache) with SSL
   - Or configure Javalin with SSL certificate

4. **Additional Security**
   - Implement rate limiting
   - Add CORS configuration if needed
   - Set up logging and monitoring
   - Regular security updates

### Deployment Options

#### Option 1: Traditional Server (VPS/Dedicated)

1. **Setup Server**
   ```bash
   # Install Java
   sudo apt update
   sudo apt install openjdk-17-jdk
   
   # Install PostgreSQL
   sudo apt install postgresql postgresql-contrib
   ```

2. **Upload Application**
   ```bash
   scp target/app.jar user@server:/opt/bookshelf/
   ```

3. **Create Systemd Service**
   
   Create `/etc/systemd/system/bookshelf.service`:
   ```ini
   [Unit]
   Description=Bookshelf API Service
   After=network.target postgresql.service
   
   [Service]
   Type=simple
   User=bookshelf
   WorkingDirectory=/opt/bookshelf
   ExecStart=/usr/bin/java -jar /opt/bookshelf/app.jar
   Restart=on-failure
   RestartSec=10
   
   Environment="DB_HOST=localhost"
   Environment="DB_PORT=5432"
   Environment="DB_NAME=bookshelf"
   Environment="DB_USER=bookshelf_user"
   Environment="DB_PASSWORD=secure_password"
   Environment="JWT_SECRET=your-secret-key"
   
   [Install]
   WantedBy=multi-user.target
   ```

4. **Start Service**
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable bookshelf
   sudo systemctl start bookshelf
   sudo systemctl status bookshelf
   ```

5. **Setup Nginx Reverse Proxy**
   
   Create `/etc/nginx/sites-available/bookshelf`:
   ```nginx
   server {
       listen 80;
       server_name api.yourdomain.com;
       
       location / {
           proxy_pass http://localhost:7070;
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
           proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
           proxy_set_header X-Forwarded-Proto $scheme;
       }
   }
   ```
   
   Enable and reload:
   ```bash
   sudo ln -s /etc/nginx/sites-available/bookshelf /etc/nginx/sites-enabled/
   sudo nginx -t
   sudo systemctl reload nginx
   ```

6. **Setup SSL with Let's Encrypt**
   ```bash
   sudo apt install certbot python3-certbot-nginx
   sudo certbot --nginx -d api.yourdomain.com
   ```

#### Option 2: Docker Deployment

1. **Create Dockerfile**
   
   Create `Dockerfile` in project root:
   ```dockerfile
   FROM eclipse-temurin:17-jdk-alpine
   
   WORKDIR /app
   
   COPY target/app.jar app.jar
   
   EXPOSE 7070
   
   ENV DB_HOST=localhost
   ENV DB_PORT=5432
   ENV DB_NAME=bookshelf
   ENV DB_USER=postgres
   ENV DB_PASSWORD=postgres
   ENV JWT_SECRET=change-this-secret-key
   
   ENTRYPOINT ["java", "-jar", "app.jar"]
   ```

2. **Create docker-compose.yml**
   ```yaml
   version: '3.8'
   
   services:
     postgres:
       image: postgres:15-alpine
       environment:
         POSTGRES_DB: bookshelf
         POSTGRES_USER: bookshelf
         POSTGRES_PASSWORD: secure_password
       ports:
         - "5432:5432"
       volumes:
         - postgres_data:/var/lib/postgresql/data
       networks:
         - bookshelf-network
     
     api:
       build: .
       ports:
         - "7070:7070"
       environment:
         DB_HOST: postgres
         DB_PORT: 5432
         DB_NAME: bookshelf
         DB_USER: bookshelf
         DB_PASSWORD: secure_password
         JWT_SECRET: your-secret-key-here
       depends_on:
         - postgres
       networks:
         - bookshelf-network
   
   volumes:
     postgres_data:
   
   networks:
     bookshelf-network:
       driver: bridge
   ```

3. **Deploy with Docker**
   ```bash
   # Build
   mvn clean package
   docker-compose build
   
   # Run
   docker-compose up -d
   
   # View logs
   docker-compose logs -f
   
   # Stop
   docker-compose down
   ```

#### Option 3: Cloud Platforms

**Heroku:**
```bash
# Install Heroku CLI
# Login
heroku login

# Create app
heroku create your-bookshelf-api

# Add PostgreSQL
heroku addons:create heroku-postgresql:hobby-dev

# Set environment variables
heroku config:set JWT_SECRET=your-secret-key

# Deploy
git push heroku main

# View logs
heroku logs --tail
```

**AWS Elastic Beanstalk:**
```bash
# Install EB CLI
pip install awsebcli

# Initialize
eb init -p java-17 bookshelf-api

# Create environment
eb create bookshelf-prod

# Deploy
eb deploy

# Configure environment variables in AWS Console
```

**Google Cloud Run:**
```bash
# Build container
gcloud builds submit --tag gcr.io/PROJECT-ID/bookshelf-api

# Deploy
gcloud run deploy bookshelf-api \
  --image gcr.io/PROJECT-ID/bookshelf-api \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

## Monitoring and Maintenance

### Health Check Endpoint

Add to `Main.java`:
```java
app.get("/health", ctx -> ctx.json(Map.of(
    "status", "UP",
    "timestamp", System.currentTimeMillis()
)));
```

### Logging

Configure logging in `src/main/resources/simplelogger.properties`:
```properties
org.slf4j.simpleLogger.defaultLogLevel=info
org.slf4j.simpleLogger.log.app=debug
org.slf4j.simpleLogger.showDateTime=true
org.slf4j.simpleLogger.dateTimeFormat=yyyy-MM-dd HH:mm:ss
```

### Database Backup

```bash
# Backup
pg_dump -U bookshelf_user bookshelf > backup_$(date +%Y%m%d).sql

# Restore
psql -U bookshelf_user bookshelf < backup_20241022.sql

# Automated daily backup (cron)
0 2 * * * pg_dump -U bookshelf_user bookshelf > /backups/bookshelf_$(date +\%Y\%m\%d).sql
```

### Performance Tuning

1. **Database Connection Pool**
   - Adjust HikariCP settings in `persistence.xml`
   - Monitor connection usage

2. **Database Indexes**
   ```sql
   CREATE INDEX idx_books_user_id ON books(user_id);
   CREATE INDEX idx_users_username ON users(username);
   ```

3. **JVM Tuning**
   ```bash
   java -Xms512m -Xmx2g -jar app.jar
   ```

## Troubleshooting

### Common Issues

**Database Connection Failed:**
- Check PostgreSQL is running
- Verify database credentials
- Check firewall rules
- Ensure database exists

**Port Already in Use:**
```bash
# Find process using port 7070
lsof -i :7070

# Kill process
kill -9 PID
```

**JWT Token Errors:**
- Verify secret key is set
- Check token expiration
- Ensure secret key is at least 256 bits

**Build Failures:**
```bash
# Clear Maven cache
mvn clean

# Update dependencies
mvn dependency:purge-local-repository

# Rebuild
mvn clean package
```

## Testing Deployment

After deployment, run these tests:

```bash
BASE_URL="http://your-domain.com/api"

# Health check (if implemented)
curl $BASE_URL/health

# Register
curl -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"test123"}'

# Login
curl -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"test123"}'
```

## Rollback Plan

1. **Keep previous version JAR**
2. **Database migrations**: Use version control
3. **Quick rollback**:
   ```bash
   sudo systemctl stop bookshelf
   sudo cp /opt/bookshelf/app.jar.backup /opt/bookshelf/app.jar
   sudo systemctl start bookshelf
   ```

## Support and Maintenance

### Regular Tasks
- [ ] Monitor logs daily
- [ ] Database backups (automated)
- [ ] Update dependencies monthly
- [ ] Review security alerts
- [ ] Performance monitoring
- [ ] Disk space monitoring

### Updates
```bash
# Pull latest code
git pull origin main

# Rebuild
mvn clean package

# Stop service
sudo systemctl stop bookshelf

# Replace JAR
sudo cp target/app.jar /opt/bookshelf/

# Start service
sudo systemctl start bookshelf
```

---

## Checklist for Production Deployment

- [ ] Database created and configured
- [ ] Environment variables set
- [ ] JWT secret changed from default
- [ ] HTTPS/SSL configured
- [ ] Firewall rules configured
- [ ] Database backups automated
- [ ] Monitoring set up
- [ ] Logging configured
- [ ] Service auto-start enabled
- [ ] Health checks working
- [ ] API tested in production
- [ ] Documentation updated
- [ ] Rollback plan ready

---

**Deployment Status**: Ready for deployment following this guide
