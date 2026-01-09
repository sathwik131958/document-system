// API configuration for different environments
const getApiBaseUrl = () => {
  if (process.env.REACT_APP_API_URL) {
    return process.env.REACT_APP_API_URL;
  }
  
  if (process.env.NODE_ENV === 'development') {
    return 'http://localhost:8080/api';
  }
  
  throw new Error('REACT_APP_API_URL environment variable is required for production');
};

export const API_CONFIG = {
  BASE_URL: getApiBaseUrl(),
};