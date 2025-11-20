// lib/constants.dart
// Holds app-wide fixed values for Tarena

const double minimumStake = 500; // Minimum stake allowed
const double tarenaCut = 0.20; // 20% commission per match

// Supported currency symbols (we'll link by user's country selection)
const Map<String, String> supportedCurrencies = {
  'Nigeria': '₦',
  'Ghana': '₵',
  'Kenya': 'KSh',
  'South Africa': 'R',
  'Rwanda': 'FRw',
  'Uganda': 'USh',
  'Tanzania': 'TSh',
  'Default': '₦',
};

// App brand colors (optional for now)
const int primaryColor = 0xFF1E1E2C;
const int accentColor = 0xFF00C853;
