# Bogreol API - Book Collection REST API

A RESTful API service designed to help users catalog and manage their personal book collection. The API provides full CRUD functionality on a user's personal book list, secured with JWT authentication.

## Features

- User registration and authentication with JWT tokens
- Secure password hashing with BCrypt
- Full CRUD operations on books
- User-specific book collections (users can only access their own books)
- Role-based access control (USER role)
- PostgreSQL database with JPA/Hibernate
- RESTful API design

## Technology Stack

- **Framework**: Javalin 6.5.0
- **Database**: PostgreSQL with Hibernate/JPA
- **Authentication**: JWT (JSON Web Tokens)
- **Password Hashing**: BCrypt
- **Build Tool**: Maven
- **Java Version**: 17

## Prerequisites

- Java 17 or higher
- Maven 3.6+
- PostgreSQL 12+

## Database Setup

1. Install PostgreSQL and start the service

2. Create the database:
```sql
CREATE DATABASE bookshelf;
```

3. Update database credentials in `src/main/resources/META-INF/persistence.xml` if needed:
```xml
<property name="jakarta.persistence.jdbc.url" value="jdbc:postgresql://localhost:5432/bookshelf"/>
<property name="jakarta.persistence.jdbc.user" value="postgres"/>
<property name="jakarta.persistence.jdbc.password" value="postgres"/>
```

The tables will be created automatically by Hibernate on first run.

## Build and Run

1. Clone the repository

2. Build the project:
```bash
mvn clean package
```

3. Run tests (optional):
```bash
mvn test
```
See [TEST_GUIDE.md](TEST_GUIDE.md) for details about the 43 unit tests included.

4. Run the application:
```bash
java -jar target/app.jar
```

The API will start on `http://localhost:7070`

## API Endpoints

### Base URL
```
http://localhost:7070/api
```

### Authentication Endpoints (Public)

#### Register a New User
```http
POST /api/auth/register
Content-Type: application/json

{
  "username": "john_doe",
  "password": "securepassword123"
}
```

**Success Response (201 Created):**
```json
{
  "username": "john_doe",
  "message": "User created"
}
```

**Error Response (400 Bad Request):**
```json
{
  "error": "Username already exists"
}
```

#### Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "username": "john_doe",
  "password": "securepassword123"
}
```

**Success Response (200 OK):**
```json
{
  "username": "john_doe",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Error Response (401 Unauthorized):**
```json
{
  "error": "Invalid username or password"
}
```

### Book Endpoints (Secured - Requires JWT)

All book endpoints require the `Authorization` header with a valid JWT token:
```
Authorization: Bearer <your-jwt-token>
```

#### Get All Books
```http
GET /api/books
Authorization: Bearer <token>
```

**Success Response (200 OK):**
```json
[
  {
    "id": 1,
    "title": "The Great Gatsby",
    "author": "F. Scott Fitzgerald"
  },
  {
    "id": 2,
    "title": "1984",
    "author": "George Orwell"
  }
]
```

#### Get Book by ID
```http
GET /api/books/{id}
Authorization: Bearer <token>
```

**Success Response (200 OK):**
```json
{
  "id": 1,
  "title": "The Great Gatsby",
  "author": "F. Scott Fitzgerald"
}
```

**Error Response (404 Not Found):**
```json
{
  "error": "Book not found or does not belong to user"
}
```

#### Create a New Book
```http
POST /api/books
Authorization: Bearer <token>
Content-Type: application/json

{
  "title": "The Hobbit",
  "author": "J.R.R. Tolkien"
}
```

**Success Response (201 Created):**
```json
{
  "id": 3,
  "title": "The Hobbit",
  "author": "J.R.R. Tolkien"
}
```

#### Update a Book
```http
PUT /api/books/{id}
Authorization: Bearer <token>
Content-Type: application/json

{
  "title": "The Hobbit - Updated",
  "author": "J.R.R. Tolkien"
}
```

**Success Response (200 OK):**
```json
{
  "id": 3,
  "title": "The Hobbit - Updated",
  "author": "J.R.R. Tolkien"
}
```

**Error Response (404 Not Found):**
```json
{
  "error": "Book not found or does not belong to user"
}
```

#### Delete a Book
```http
DELETE /api/books/{id}
Authorization: Bearer <token>
```

**Success Response (204 No Content):**
```
(Empty response body)
```

**Error Response (404 Not Found):**
```json
{
  "error": "Book not found or does not belong to user"
}
```

## Security

- Passwords are hashed using BCrypt with a cost factor of 12
- JWT tokens expire after 24 hours
- Each user can only access and modify their own books
- The USER role is automatically assigned to all registered users

## Database Schema

### Users Table
```sql
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'USER'
);
```

### Books Table
```sql
CREATE TABLE books (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    user_id BIGINT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

## Entity Relationship Diagram

```
┌─────────────┐         ┌─────────────┐
│    USER     │         │    BOOK     │
├─────────────┤         ├─────────────┤
│ id (PK)     │         │ id (PK)     │
│ username    │──1────┼─│ title       │
│ password    │         │ author      │
│ role        │         │ user_id(FK) │
└─────────────┘         └─────────────┘
     (1)                     (Many)
```

One user can have many books. Each book belongs to exactly one user.

## Testing with cURL

### Register a user:
```bash
curl -X POST http://localhost:7070/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"password123"}'
```

### Login:
```bash
curl -X POST http://localhost:7070/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"password123"}'
```

### Create a book (replace TOKEN with your JWT):
```bash
curl -X POST http://localhost:7070/api/books \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{"title":"The Hobbit","author":"J.R.R. Tolkien"}'
```

### Get all books:
```bash
curl -X GET http://localhost:7070/api/books \
  -H "Authorization: Bearer TOKEN"
```

### Update a book:
```bash
curl -X PUT http://localhost:7070/api/books/1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{"title":"Updated Title","author":"Updated Author"}'
```

### Delete a book:
```bash
curl -X DELETE http://localhost:7070/api/books/1 \
  -H "Authorization: Bearer TOKEN"
```

## Project Structure

```
src/main/java/app/
├── controller/
│   ├── AuthController.java
│   └── BookController.java
├── dto/
│   ├── AuthResponseDTO.java
│   ├── BookDTO.java
│   ├── ErrorDTO.java
│   └── UserDTO.java
├── entity/
│   ├── Book.java
│   └── User.java
├── repository/
│   ├── BookRepository.java
│   └── UserRepository.java
├── security/
│   ├── JwtAccessManager.java
│   ├── JwtUtil.java
│   ├── PasswordUtil.java
│   └── Role.java
├── service/
│   ├── BookService.java
│   └── UserService.java
└── Main.java
```

## Configuration

### JWT Secret Key
For production use, change the JWT secret key in `src/main/java/app/security/JwtUtil.java` and store it securely (environment variable recommended):

```java
private static final String SECRET_KEY = System.getenv("JWT_SECRET_KEY");
```

### Server Port
The server port can be changed in `Main.java`:

```java
.start(7070);  // Change to your desired port
```

## Future Enhancements

- ADMIN role with ability to manage all users' data
- Book categories and tags
- Search and filter functionality
- Pagination for large book collections
- Book reading status (read, currently reading, want to read)
- Book ratings and reviews

## License

This project is open source and available for educational purposes.
