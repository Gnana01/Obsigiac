# Obsigiac API Documentation

## Base URL
- Localhost: `http://localhost:3000/api`
- Physical Device (Example): `http://192.168.x.x:3000/api`

## Authentication

### Register User
*   **Endpoint:** `/auth/register`
*   **Method:** `POST`
*   **Headers:** `Content-Type: application/json`
*   **Body:**
    ```json
    {
      "username": "user1",
      "email": "user1@example.com",
      "password": "password123"
    }
    ```
*   **Success Response (200):**
    ```json
    {
      "user": "651a2b3c4d5e6f..."
    }
    ```

### Login User
*   **Endpoint:** `/auth/login`
*   **Method:** `POST`
*   **Headers:** `Content-Type: application/json`
*   **Body:**
    ```json
    {
      "email": "user1@example.com",
      "password": "password123"
    }
    ```
*   **Success Response (200):**
    {
      "token": "eyJhbGciOiJI...",
      "username": "user1",
      "email": "user1@example.com"
    }
    ```

### Google Login
*   **Endpoint:** `/auth/google`
*   **Method:** `POST`
*   **Headers:** `Content-Type: application/json`
*   **Body:**
    ```json
    {
      "email": "user@gmail.com",
      "name": "User Name",
      "googleId": "123456"
    }
    ```
*   **Success Response (200):** Same as Login.

### Facebook Login
*   **Endpoint:** `/auth/facebook`
*   **Method:** `POST`
*   **Headers:** `Content-Type: application/json`
*   **Body:**
    ```json
    {
      "email": "user@facebook.com",
      "name": "User Name",
      "facebookId": "123456"
    }
    ```
*   **Success Response (200):** Same as Login.

## Tasks
**Authentication Required:** Pass the token in the header:
`auth-token: <your_jwt_token>`

### Get All Tasks
*   **Endpoint:** `/tasks`
*   **Method:** `GET`
*   **Success Response (200):**
    ```json
    [
      {
        "_id": "651a2b...",
        "title": "Buy groceries",
        "isCompleted": false,
        "user_id": "651a2b...",
        "createdAt": "2023-10-01T12:00:00.000Z"
      }
    ]
    ```

### Create Task
*   **Endpoint:** `/tasks`
*   **Method:** `POST`
*   **Body:**
    ```json
    {
      "title": "Finish Assignment",
      "isCompleted": false
    }
    ```
*   **Success Response (200):** Returns the created task object.

### Update Task
*   **Endpoint:** `/tasks/:id`
*   **Method:** `PUT`
*   **Body:**
    ```json
    {
      "title": "Finish Assignment (Updated)",
      "isCompleted": true
    }
    ```
*   **Success Response (200):** `{"acknowledged": true, "modifiedCount": 1, ...}`

### Delete Task
*   **Endpoint:** `/tasks/:id`
*   **Method:** `DELETE`
*   **Success Response (200):** `{"acknowledged": true, "deletedCount": 1}`
