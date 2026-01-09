// Google reCAPTCHA configuration
export const RECAPTCHA_CONFIG = {
  SITE_KEY_V2: process.env.REACT_APP_RECAPTCHA_SITE_KEY || '6LfCdjksAAAAAPSlEM1IiMojuWkL22p3FYD7WCNp',
  
  THEME: 'light',
  SIZE: 'normal',
  
  CHALLENGE_TYPES: {
    TEXT: 'text',
    IMAGE: 'image'
  }
};