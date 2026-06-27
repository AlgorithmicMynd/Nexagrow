/// AWS configuration — pass values at build time via --dart-define or CI secrets.
/// NOTE: Flutter Amplify uses lib/amplifyconfiguration.dart for most settings.
/// Use this class for custom API URLs and Razorpay keys.
class AppConfig {
  /// AWS Cognito User Pool ID (e.g. us-east-1_XXXXXXXXX)
  static const cognitoUserPoolId = String.fromEnvironment(
    'COGNITO_USER_POOL_ID',
    defaultValue: 'us-east-1_XXXXXXXXX',
  );

  /// AWS Cognito App Client ID
  static const cognitoClientId = String.fromEnvironment(
    'COGNITO_CLIENT_ID',
    defaultValue: 'your-cognito-client-id',
  );

  /// AWS Cognito hosted-UI domain (e.g. https://nexagrow.auth.us-east-1.amazoncognito.com)
  static const cognitoDomain = String.fromEnvironment(
    'COGNITO_DOMAIN',
    defaultValue: 'https://your-domain.auth.us-east-1.amazoncognito.com',
  );

  /// AWS Region
  static const awsRegion = String.fromEnvironment(
    'AWS_REGION',
    defaultValue: 'us-east-1',
  );

  /// Razorpay publishable key
  static const razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_test_xxxxxxxxxxxx',
  );

  /// Base URL of the deployed Next.js API (AWS Amplify / custom domain)
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://your-nexagrow-domain.com',
  );

  static const appName = 'Nexa Grow Farms';
  static const appVersion = '1.0.0';
  static const freeShippingThreshold = 1000.0;
  static const shippingCost = 59.0;
}
