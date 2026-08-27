class ApiEndpoints {
  static const String baseUrl = 'https://akerayapi.betechplc.com/api';
  static const String stagingBaseUrl = 'https://staging-akeray-api.betechplc.com/api';

  // Auth
  static const String login = '/auth/login';
  static const String getUserInfo = '/auth/get-user-info';
  static const String refresh = '/auth/refresh';
  static const String changePassword = '/auth/change-password';
  static const String updatePasswordApp = '/auth/update-password-app';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String logout = '/auth/logout';

  // Owners
  static const String getOwner = '/owners/get-owner';
  static const String getOwners = '/owners/get-owners';
  static const String updateOwnerProfile = '/owners/update-profile';
  static const String getOwnerSetting = '/owners/get-owner-setting';
  static const String updateOwnerSetting = '/owners/update-setting';

  // Properties & Units
  static const String getProperties = '/properties/get-properties';
  static const String getProperty = '/properties/get-property';
  static const String createProperty = '/properties/create-property';
  static const String updateProperty = '/properties/update-property';
  static const String deleteProperty = '/properties/delete-property';
  static const String getUnits = '/properties/get-units';
  static const String getUnit = '/properties/get-unit';
  static const String addUnit = '/properties/add-unit';
  static const String updateUnit = '/properties/update-unit';
  static const String removeUnit = '/properties/remove-unit';
  static const String unitFloors = '/properties/unit-floors';
  static const String unitTypes = '/properties/unit-types';

  // Tenants
  static const String getTenants = '/tenants/get-tenants';
  static const String getTenant = '/tenants/get-tenant';
  static const String createTenant = '/tenants/create-tenant';
  static const String updateTenant = '/tenants/update-tenant';
  static const String activateOrBlockTenant = '/tenants/activate-or-block-tenant';
  static const String archiveTenant = '/tenants/archive-tenant';

  // Leases
  static const String getLeases = '/leases/get-leases';
  static const String getOwnerLeases = '/leases/get-owner-leases';
  static const String getLease = '/leases/get-lease';
  static const String createLease = '/leases/create-lease';
  static const String updateLease = '/leases/update-lease';
  static const String getOccupancyRate = '/leases/get-occupancy-rate';
  static const String getExpiringLeases = '/leases/get-expiring-leases-this-month';
  static const String countVacantAndOccupied = '/leases/count-vacant-and-occupied-units';
  static const String sendUtilityFeeReminder = '/leases/send-utility-fee-reminder';
  static const String createRentIncrease = '/rent-increases/create-rent-increase';
  static const String createManagementFeeIncrease = '/management-fee-increases/create-management-fee-increase';
  static const String exportLeases = '/leases/export-leases';
  static const String exportProperties = '/properties/export-properties';
  static const String exportTenants = '/tenants/export-tenants';
  static const String exportUsers = '/users/export-users';

  // Payments & Financials
  static const String getPayments = '/payments/get-payments';
  static const String getPayment = '/payments/get-payment';
  static const String createPayment = '/payments/create-payment';
  static const String payForOwnersBillManually = '/payments/pay-for-owners-bill-manually';
  static const String payForTenantLeaseManually = '/payments/pay-for-tenant-lease-manually';
  static const String updateFsNumber = '/payments/update-fs-number';
  static const String getTotalPayments = '/payments/get-total-payments';
  static const String getCurrentMonthsPayments = '/payments/get-current-months-total-payments';

  // Requests & Maintenance
  static const String getRequests = '/requests/get-requests';
  static const String getRequest = '/requests/get-request';
  static const String createRequest = '/requests/create-request';
  static const String updateRequest = '/requests/update-request';
  static const String changeRequestStatus = '/requests/change-request-status';

  // Notifications & Activities
  static const String getActivities = '/activities/get-activities';
  static const String getNotifications = '/notifications/get-notifications';
  static const String getMyNotifications = '/notifications/get-my-notifications';
  static const String createNotification = '/notifications/create-notification';

  // Parking
  static const String getParkings = '/parking-lots/get-parkings';
  static const String getParkingActivities = '/parking-lots/get-parking-activities';

  // Sales
  static const String getSales = '/sales/get-sales';
}
