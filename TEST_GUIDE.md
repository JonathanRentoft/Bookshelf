# Test Guide - Bogreol API

This guide explains the test suite for the Bookshelf API.

## Test Structure

### Unit Tests

#### Service Layer Tests
- **`UserServiceTest.java`** - Tests for user registration and login logic
- **`BookServiceTest.java`** - Tests for book CRUD operations

#### Security Tests
- **`JwtUtilTest.java`** - Tests for JWT token generation and validation
- **`PasswordUtilTest.java`** - Tests for BCrypt password hashing

#### Entity Tests
- **`UserTest.java`** - Tests for User entity
- **`BookTest.java`** - Tests for Book entity

#### DTO Tests
- **`DTOTest.java`** - Tests for all Data Transfer Objects

## Running Tests

### Run All Tests
```bash
mvn test
```

### Run Specific Test Class
```bash
mvn test -Dtest=UserServiceTest
```

### Run with Coverage
```bash
mvn clean test jacoco:report
```

## Test Coverage

### UserServiceTest
✅ Register new user successfully  
✅ Register with duplicate username (error case)  
✅ Login with valid credentials  
✅ Login with invalid username (error case)  
✅ Login with invalid password (error case)  

### BookServiceTest
✅ Get all books for user  
✅ Get specific book by ID  
✅ Get book not found (error case)  
✅ Create new book  
✅ Update existing book  
✅ Update non-existent book (error case)  
✅ Delete book  
✅ Delete non-existent book (error case)  

### JwtUtilTest
✅ Generate valid JWT token  
✅ Validate valid token  
✅ Validate invalid token  
✅ Extract username from token  
✅ Extract role from token  
✅ Check token validity  

### PasswordUtilTest
✅ Hash password with BCrypt  
✅ Verify correct password  
✅ Verify incorrect password  
✅ Handle special characters  
✅ Handle empty strings  

### Entity Tests
✅ User entity creation and relationships  
✅ Book entity creation and relationships  
✅ Default values and setters  

### DTO Tests
✅ All DTO constructors  
✅ All DTO getters and setters  

## Test Technologies

- **JUnit 5** - Testing framework
- **Mockito 5** - Mocking framework for unit tests
- **Maven Surefire** - Test runner

## Writing New Tests

### Example Test Pattern

```java
@Test
@DisplayName("Description of what is being tested")
void testMethodName() {
    // Arrange - Setup test data
    String input = "test";
    
    // Act - Execute the code being tested
    String result = service.doSomething(input);
    
    // Assert - Verify the results
    assertEquals("expected", result);
}
```

### Using Mockito

```java
@BeforeEach
void setUp() {
    repository = mock(Repository.class);
    service = new Service(repository);
}

@Test
void testWithMock() {
    // Setup mock behavior
    when(repository.findById(1L)).thenReturn(entity);
    
    // Execute
    var result = service.getById(1L);
    
    // Verify
    verify(repository, times(1)).findById(1L);
    assertNotNull(result);
}
```

## Test Best Practices

1. **AAA Pattern** - Arrange, Act, Assert
2. **One assertion per test** (when possible)
3. **Descriptive test names** using `@DisplayName`
4. **Test both success and error cases**
5. **Use mocks for dependencies**
6. **Keep tests independent**

## Continuous Integration

Add to your CI/CD pipeline:

```yaml
# Example GitHub Actions
- name: Run tests
  run: mvn clean test
  
- name: Generate coverage report
  run: mvn jacoco:report
```

## Test Results

After running tests, view results:
- Console output: `mvn test`
- HTML report: `target/surefire-reports/index.html`
- Coverage report: `target/site/jacoco/index.html` (if jacoco configured)

## Adding More Tests

Consider adding:
- Integration tests with real database (H2 in-memory)
- Controller/endpoint tests
- Performance tests
- Security tests

## Common Issues

**Tests fail with "Cannot resolve symbol"**
- Run `mvn clean install` to download dependencies

**Mockito errors**
- Ensure Mockito version matches JUnit 5
- Check mock initialization in `@BeforeEach`

**JPA/Hibernate errors in tests**
- Use in-memory database (H2) for integration tests
- Or use mocks for unit tests

## Next Steps

1. Run the existing tests: `mvn test`
2. Add integration tests if needed
3. Set up continuous testing in CI/CD
4. Monitor test coverage

---

**Test Status**: ✅ Comprehensive unit test suite implemented

All critical business logic and security components are tested!
