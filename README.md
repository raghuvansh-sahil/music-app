# 🎵 Music Streaming App 

A full-stack music streaming mobile application which supports **user authentication (JWT)**, **song upload**, and **background music playback**.

## 🚀 Steps to Run

1. **Clone the Repository**
    ```bash
    git clone https://github.com/raghuvansh-sahil/music-app
    cd music-app
    ```

2. **Backend Setup**
    1. Navigate to the server directory:
        ```bash
        cd server
        ```
    2. Create a `.env` file inside this directory and add:
        ```
        CLOUD_NAME=<your_cloud_name>
        API_KEY=<your_api_key>
        API_SECRET=<your_api_secret>
        ```
        Replace `<your_cloud_name>`, `<your_api_key>` and `<your_api_secret>` with real values.
    3. Install dependencies:
        ```bash
        pip install -r requirements.txt
        ```
    4. Start the backend:
        ```bash
        uvicorn main:app --reload
        ```
<br>

3. **Frontend Setup**
    1. Open a new terminal and navigate to the client directory:
        ```bash
        cd client
        ```
    2. Fetch dependencies:
        ```bash
        flutter pub get
        ```
    3. Run the app on an emulator or physical device:
        ```bash
        flutter run
        ```

## 🌐 API Endpoints

### **Auth Routes**

| Route          | Method | Description                         |
| -------------- | ------ | ----------------------------------- |
| `/auth/signup` | POST   | Register a new user                 |
| `/auth/login`  | POST   | Login user                          |
| `/auth/`       | GET    | Get current authenticated user data |

### **Song Routes**

| Route                    | Method | Description                                |
| ------------------------ | ------ | ------------------------------------------ |
| `/songs/upload`          | POST   | Upload a new song                          |
| `/songs/list`            | GET    | Get all uploaded songs                     |
| `/songs/favourite`       | POST   | Favourite/unfavourite for a song           |
| `/songs/list/favourites` | GET    | Get favourite songs of current user        |