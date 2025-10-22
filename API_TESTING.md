# API Testing Guide

This guide provides step-by-step instructions for testing the Bookshelf API endpoints.

## Prerequisites

- The API server must be running on `http://localhost:7070`
- PostgreSQL database must be running and configured

## Testing Flow

### 1. Register a New User

```bash
curl -X POST http://localhost:7070/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "alice",
    "password": "securepass123"
  }'
```

**Expected Response (201 Created):**
```json
{
  "username": "alice",
  "message": "User created"
}
```

### 2. Login to Get JWT Token

```bash
curl -X POST http://localhost:7070/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "alice",
    "password": "securepass123"
  }'
```

**Expected Response (200 OK):**
```json
{
  "username": "alice",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJhbGljZSIsInJvbGUiOiJVU0VSIiwiaWF0IjoxNzE2MjM5MDIyLCJleHAiOjE3MTYzMjU0MjJ9.abc123..."
}
```

**Save the token for subsequent requests!**

### 3. Create Books

Export the token as an environment variable for convenience:
```bash
export TOKEN="your-jwt-token-here"
```

Create first book:
```bash
curl -X POST http://localhost:7070/api/books \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "title": "The Hobbit",
    "author": "J.R.R. Tolkien"
  }'
```

Create second book:
```bash
curl -X POST http://localhost:7070/api/books \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "title": "Harry Potter and the Philosophers Stone",
    "author": "J.K. Rowling"
  }'
```

Create third book:
```bash
curl -X POST http://localhost:7070/api/books \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "title": "The Great Gatsby",
    "author": "F. Scott Fitzgerald"
  }'
```

**Expected Response for each (201 Created):**
```json
{
  "id": 1,
  "title": "The Hobbit",
  "author": "J.R.R. Tolkien"
}
```

### 4. Get All Books

```bash
curl -X GET http://localhost:7070/api/books \
  -H "Authorization: Bearer $TOKEN"
```

**Expected Response (200 OK):**
```json
[
  {
    "id": 1,
    "title": "The Hobbit",
    "author": "J.R.R. Tolkien"
  },
  {
    "id": 2,
    "title": "Harry Potter and the Philosophers Stone",
    "author": "J.K. Rowling"
  },
  {
    "id": 3,
    "title": "The Great Gatsby",
    "author": "F. Scott Fitzgerald"
  }
]
```

### 5. Get Specific Book by ID

```bash
curl -X GET http://localhost:7070/api/books/1 \
  -H "Authorization: Bearer $TOKEN"
```

**Expected Response (200 OK):**
```json
{
  "id": 1,
  "title": "The Hobbit",
  "author": "J.R.R. Tolkien"
}
```

### 6. Update a Book

```bash
curl -X PUT http://localhost:7070/api/books/1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "title": "The Hobbit: An Unexpected Journey",
    "author": "J.R.R. Tolkien"
  }'
```

**Expected Response (200 OK):**
```json
{
  "id": 1,
  "title": "The Hobbit: An Unexpected Journey",
  "author": "J.R.R. Tolkien"
}
```

### 7. Delete a Book

```bash
curl -X DELETE http://localhost:7070/api/books/3 \
  -H "Authorization: Bearer $TOKEN"
```

**Expected Response (204 No Content):**
```
(Empty response)
```

Verify deletion by getting all books:
```bash
curl -X GET http://localhost:7070/api/books \
  -H "Authorization: Bearer $TOKEN"
```

### 8. Test Error Cases

#### Test with Invalid Token:
```bash
curl -X GET http://localhost:7070/api/books \
  -H "Authorization: Bearer invalid-token"
```

**Expected Response (401 Unauthorized):**
```json
{
  "error": "Unauthorized - Invalid token"
}
```

#### Test Without Token:
```bash
curl -X GET http://localhost:7070/api/books
```

**Expected Response (401 Unauthorized):**
```json
{
  "error": "Unauthorized - No token provided"
}
```

#### Test Getting Non-Existent Book:
```bash
curl -X GET http://localhost:7070/api/books/9999 \
  -H "Authorization: Bearer $TOKEN"
```

**Expected Response (404 Not Found):**
```json
{
  "error": "Book not found or does not belong to user"
}
```

#### Test Duplicate Username Registration:
```bash
curl -X POST http://localhost:7070/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "alice",
    "password": "anotherpass"
  }'
```

**Expected Response (400 Bad Request):**
```json
{
  "error": "Username already exists"
}
```

#### Test Invalid Login Credentials:
```bash
curl -X POST http://localhost:7070/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "alice",
    "password": "wrongpassword"
  }'
```

**Expected Response (401 Unauthorized):**
```json
{
  "error": "Invalid username or password"
}
```

## Testing User Isolation

### 1. Create Second User

```bash
curl -X POST http://localhost:7070/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "bob",
    "password": "bobspassword"
  }'
```

### 2. Login as Second User

```bash
curl -X POST http://localhost:7070/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "bob",
    "password": "bobspassword"
  }'
```

Save Bob's token:
```bash
export TOKEN_BOB="bobs-jwt-token-here"
```

### 3. Verify Bob Has No Books

```bash
curl -X GET http://localhost:7070/api/books \
  -H "Authorization: Bearer $TOKEN_BOB"
```

**Expected Response (200 OK):**
```json
[]
```

### 4. Bob Creates His Own Book

```bash
curl -X POST http://localhost:7070/api/books \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN_BOB" \
  -d '{
    "title": "Bobs Book",
    "author": "Bob Author"
  }'
```

### 5. Verify Bob Cannot Access Alice's Books

Try to access Alice's book (ID: 1) with Bob's token:
```bash
curl -X GET http://localhost:7070/api/books/1 \
  -H "Authorization: Bearer $TOKEN_BOB"
```

**Expected Response (404 Not Found):**
```json
{
  "error": "Book not found or does not belong to user"
}
```

## Using Postman

Import the following collection to test with Postman:

1. Create a new collection called "Bookshelf API"
2. Add environment variables:
   - `baseUrl`: `http://localhost:7070`
   - `token`: (will be set after login)

3. Import the requests above or use the Postman collection format

## Automated Test Script

Save this as `test-api.sh`:

```bash
#!/bin/bash

BASE_URL="http://localhost:7070/api"

echo "1. Register user..."
curl -X POST $BASE_URL/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"test123"}' \
  -w "\nStatus: %{http_code}\n\n"

echo "2. Login..."
RESPONSE=$(curl -s -X POST $BASE_URL/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"test123"}')

TOKEN=$(echo $RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)
echo "Token: $TOKEN"
echo ""

echo "3. Create book..."
curl -X POST $BASE_URL/books \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"title":"Test Book","author":"Test Author"}' \
  -w "\nStatus: %{http_code}\n\n"

echo "4. Get all books..."
curl -X GET $BASE_URL/books \
  -H "Authorization: Bearer $TOKEN" \
  -w "\nStatus: %{http_code}\n\n"

echo "Tests complete!"
```

Make it executable:
```bash
chmod +x test-api.sh
./test-api.sh
```

## Status Codes Reference

- `200 OK`: Request successful
- `201 Created`: Resource created successfully
- `204 No Content`: Request successful, no content to return
- `400 Bad Request`: Invalid request data
- `401 Unauthorized`: Authentication required or failed
- `403 Forbidden`: Insufficient permissions
- `404 Not Found`: Resource not found
- `500 Internal Server Error`: Server error
