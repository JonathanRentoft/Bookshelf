# Quick Start Guide - Bogreol API

Get the Bookshelf API up and running in 5 minutes!

## Prerequisites
- Java 17+
- Maven
- PostgreSQL

## Setup (5 Steps)

### 1. Database Setup (1 minute)
```bash
# Create database
createdb bookshelf

# Or with psql
psql -U postgres -c "CREATE DATABASE bookshelf;"
```

### 2. Configure (30 seconds)
Edit `src/main/resources/META-INF/persistence.xml` if needed:
- Database URL: `jdbc:postgresql://localhost:5432/bookshelf`
- Username: `postgres`
- Password: `postgres`

### 3. Build (1 minute)
```bash
mvn clean package
```

### 4. Run (10 seconds)
```bash
java -jar target/app.jar
```

✅ Server starts on `http://localhost:7070`

### 5. Test (30 seconds)

**Register:**
```bash
curl -X POST http://localhost:7070/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"demo","password":"demo123"}'
```

**Login & Get Token:**
```bash
curl -X POST http://localhost:7070/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"demo","password":"demo123"}'
```

**Save the token from response!**

**Create Book:**
```bash
export TOKEN="your-jwt-token-here"

curl -X POST http://localhost:7070/api/books \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"title":"Test Book","author":"Test Author"}'
```

**Get Books:**
```bash
curl http://localhost:7070/api/books \
  -H "Authorization: Bearer $TOKEN"
```

## API Endpoints Quick Reference

### Authentication (Public)
```
POST /api/auth/register   - Register new user
POST /api/auth/login      - Login & get JWT token
```

### Books (Requires JWT)
```
GET    /api/books         - Get all user's books
GET    /api/books/{id}    - Get specific book
POST   /api/books         - Create new book
PUT    /api/books/{id}    - Update book
DELETE /api/books/{id}    - Delete book
```

## Request Format

### Register/Login
```json
{
  "username": "your_username",
  "password": "your_password"
}
```

### Create/Update Book
```json
{
  "title": "Book Title",
  "author": "Author Name"
}
```

## Authorization Header
All book endpoints require:
```
Authorization: Bearer your-jwt-token-here
```

## Response Examples

### Success - Register (201)
```json
{
  "username": "demo",
  "message": "User created"
}
```

### Success - Login (200)
```json
{
  "username": "demo",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### Success - Book Created (201)
```json
{
  "id": 1,
  "title": "Test Book",
  "author": "Test Author"
}
```

### Success - Get Books (200)
```json
[
  {
    "id": 1,
    "title": "Test Book",
    "author": "Test Author"
  }
]
```

### Error - Unauthorized (401)
```json
{
  "error": "Unauthorized - Invalid token"
}
```

### Error - Not Found (404)
```json
{
  "error": "Book not found or does not belong to user"
}
```

## Common Issues

**"Database connection failed"**
- ✅ Start PostgreSQL: `sudo service postgresql start`
- ✅ Check database exists: `psql -l`
- ✅ Verify credentials in `persistence.xml`

**"Port 7070 already in use"**
- ✅ Kill process: `lsof -i :7070` then `kill -9 PID`
- ✅ Or change port in `Main.java`

**"Maven not found"**
- ✅ Install: `sudo apt install maven` (Linux)
- ✅ Or: `brew install maven` (Mac)

**"Invalid token"**
- ✅ Make sure to include "Bearer " prefix
- ✅ Token expires after 24 hours - login again

## Project Structure
```
src/main/java/app/
├── controller/     # HTTP endpoints
├── service/        # Business logic
├── repository/     # Database access
├── entity/         # JPA entities
├── dto/            # Data transfer objects
├── security/       # JWT & authentication
└── Main.java       # Application entry point
```

## Documentation

📚 **Full Documentation:**
- `README.md` - Complete API documentation
- `API_TESTING.md` - Testing guide with examples
- `DEPLOYMENT_GUIDE.md` - Production deployment
- `PROJECT_SUMMARY.md` - Technical overview
- `database-setup.sql` - Database setup script

## Tech Stack
- **Framework:** Javalin 6.5.0
- **Database:** PostgreSQL + Hibernate
- **Auth:** JWT + BCrypt
- **Build:** Maven
- **Java:** 17

## Next Steps

1. ✅ Read `API_TESTING.md` for comprehensive testing
2. ✅ Review `README.md` for full API documentation
3. ✅ Check `DEPLOYMENT_GUIDE.md` before production
4. ✅ Build your frontend application
5. ✅ Connect to SP-3 Frontend Hub (if applicable)

## Testing Script

Save as `quick-test.sh` and run:
```bash
#!/bin/bash
BASE="http://localhost:7070/api"

echo "1. Register user..."
curl -X POST $BASE/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test"}' -w "\n\n"

echo "2. Login..."
TOKEN=$(curl -s -X POST $BASE/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"test","password":"test"}' | \
  grep -o '"token":"[^"]*' | cut -d'"' -f4)

echo "Token: $TOKEN"
echo ""

echo "3. Create book..."
curl -X POST $BASE/books \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"title":"My Book","author":"Me"}' -w "\n\n"

echo "4. Get books..."
curl $BASE/books -H "Authorization: Bearer $TOKEN" -w "\n\n"

echo "Done!"
```

## Support

For issues or questions:
1. Check the error message
2. Review relevant documentation
3. Verify database and configuration
4. Check logs for detailed error information

---

**Status**: ✅ Production Ready

Built according to Bogreol API specification with complete CRUD functionality, JWT authentication, and user isolation.
