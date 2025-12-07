# React Frontend for E-Commerce Microservices

This is the frontend application for the E-Commerce Microservices Platform.

## Setup

```bash
cd frontend
npm install
npm start
```

The application will start on http://localhost:3000

## Features

- User Authentication (Login/Register)
- OAuth2 Login (Google/Facebook)
- Product Browsing
- Shopping Cart
- Order Placement
- Order History
- User Profile

## Technology Stack

- React 18
- React Router v6
- Redux Toolkit
- Material-UI
- Axios

## Project Structure

```
frontend/
├── public/
├── src/
│   ├── components/     # Reusable components
│   ├── pages/          # Page components
│   ├── services/       # API services
│   ├── store/          # Redux store
│   ├── utils/          # Utility functions
│   ├── App.js
│   └── index.js
├── package.json
└── README.md
```

## API Integration

The frontend communicates with the backend through the API Gateway at `http://localhost:8080`.

All API calls include JWT authentication tokens in the Authorization header.

## Development

To start development:

```bash
npm start
```

To build for production:

```bash
npm run build
```

## Environment Variables

Create a `.env` file in the frontend directory:

```
REACT_APP_API_URL=http://localhost:8080
REACT_APP_GOOGLE_CLIENT_ID=your_google_client_id
REACT_APP_FACEBOOK_APP_ID=your_facebook_app_id
```

## Note

This is a basic frontend structure. To create a complete React application:

1. Run `npx create-react-app frontend` in the project root
2. Install additional dependencies from package.json
3. Create components, pages, and services
4. Implement routing and state management
5. Style with Material-UI

For a quick start, you can use the provided package.json and build the frontend incrementally.
