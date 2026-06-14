class AppStrings {
  AppStrings._();

  // --- App ---
  static const appName        = 'OutReady';
  static const appTagline     = 'Know before you go.';

  // --- Auth ---
  static const login          = 'Log In';
  static const register       = 'Create Account';
  static const email          = 'Email';
  static const password       = 'Password';
  static const name           = 'Full Name';
  static const age            = 'Age';
  static const forgotPassword = 'Forgot password?';
  static const noAccount      = "Don't have an account? ";
  static const hasAccount     = 'Already have an account? ';
  static const signInGoogle   = 'Continue with Google';
  static const logout         = 'Log Out';

  // --- Navigation ---
  static const navDashboard   = 'Home';
  static const navConditions  = 'Conditions';
  static const navAdvisor     = 'AI Advisor';
  static const navHistory     = 'History';
  static const navProfile     = 'Profile';

  // --- Dashboard ---
  static const activityScore  = 'Activity Score';
  static const todayOutlook   = "Today's Outlook";
  static const liveReadings   = 'Live Readings';

  // --- Conditions ---
  static const temperature    = 'Temperature';
  static const humidity       = 'Humidity';
  static const pressure       = 'Pressure';
  static const lightLevel     = 'Light Level';
  static const airQuality     = 'Air Quality';
  static const pm25           = 'PM2.5';
  static const connected      = 'Connected';
  static const disconnected   = 'Disconnected';
  static const connecting     = 'Connecting...';

  // --- Advisor ---
  static const advisorTitle   = 'AI Advisor';
  static const advisorHint    = 'Ask me anything about outdoor conditions...';
  static const advisorWelcome =
      'Hello! I can help you decide if conditions are right '
      'for running or any outdoor activity. '
      'Ask me anything!';

  // --- History ---
  static const historyTitle   = 'Activity History';
  static const noHistory      = 'No history recorded yet.';
  static const week           = 'Week';
  static const month          = 'Month';

  // --- Profile ---
  static const profileTitle   = 'My Profile';
  static const fitnessLevel   = 'Fitness Level';
  static const healthNotes    = 'Health Conditions';
  static const notifications  = 'Push Notifications';
  static const beginner       = 'Beginner';
  static const intermediate   = 'Intermediate';
  static const advanced       = 'Advanced';

  // --- Errors ---
  static const errorConnection   = 'Could not connect to OutReady device.';
  static const errorGeneric      = 'Something went wrong. Please try again.';
  static const errorInvalidEmail = 'Please enter a valid email address.';
  static const errorWeakPassword = 'Password must be at least 6 characters.';
  static const errorEmptyField   = 'This field cannot be empty.';
}