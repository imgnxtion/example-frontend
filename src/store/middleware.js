import jwt from "jsonwebtoken";

// JWT validation middleware
const jwtAuthMiddleware = () => (next) => (action) => {
  if (action.requiresAuth) {
    const token = localStorage.getItem("iMGNxJwtToken"); // Retrieve token from localStorage (or other storage)

    if (!token) {
      console.error("No JWT token found. Authentication required.");
      return next({ type: "AUTH_ERROR" }); // Dispatch an action or handle it as needed
    }

    try {
      // Validate and decode JWT using jsonwebtoken
      // TODO: Make sure to use a proper secret key or public key for JWT validation
      const decoded = jwt.verify(token, process.env.JWT_DECODE_SECURITY_KEY);

      if (!decoded) {
        throw new Error("Failed to decode JWT token.");
      }

      // Optionally attach decoded information (e.g., user info) to the action
      action.headers = {
        ...action.headers,
        Authorization: `Bearer ${token}`,
      };
    } catch (err) {
      console.error("Invalid or expired JWT token.", err);
      return next({ type: "AUTH_ERROR" }); // Handle expired or invalid token error
    }
  }

  return next(action);
};

// Export middleware
export const middleware = [loggerMiddleware, jwtAuthMiddleware];
