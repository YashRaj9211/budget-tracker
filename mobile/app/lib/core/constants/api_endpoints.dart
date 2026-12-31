/// Every API path, from the Go routers (`backend/router/*.go`).
abstract final class ApiEndpoints {
  static const String publicPrefix = '/api/_public/v1';
  static const String privatePrefix = '/api/_private/v1';

  // Auth (public).
  static const String login = '$publicPrefix/users/login';
  static const String requestLoginCode = '$publicPrefix/users/request-otp';
  static const String verifyLoginCode = '$publicPrefix/users/verify-otp';
  static const String usernameAvailable =
      '$publicPrefix/users/username-available';
  static const String requestSignupCode =
      '$publicPrefix/users/signup/request-otp';
  static const String signup = '$publicPrefix/users/signup';
  static const String refreshToken = '$publicPrefix/users/refresh';

  // Private.
  static const String categories = '$privatePrefix/categories';
  static const String labelsSync = '$privatePrefix/labels/sync';
  static const String expenses = '$privatePrefix/expenses';
  static String expense(String id) => '$expenses/$id';
  static String expenseBudget(String id) => '$expenses/$id/budget';
  static String settleSplit(String splitId) => '$expenses/settle/$splitId';
  static const String splitOverview = '$privatePrefix/split/overview';
  static const String groups = '$privatePrefix/groups';
  static String groupMember(String groupId, String userId) =>
      '$groups/$groupId/members/$userId';
  static String toggleSimplify(String groupId) =>
      '$groups/$groupId/toggle-simplify';
  static String leaveGroup(String groupId) => '$groups/$groupId/leave';
  static String group(String groupId) => '$groups/$groupId';
  static const String friends = '$privatePrefix/friends';
  static const String friendships = '$privatePrefix/friendships';
  static const String sendFriendRequest = '$friendships/send';
  static String acceptFriendRequest(String senderId) =>
      '$friendships/accept/$senderId';
  static String rejectFriendRequest(String senderId) =>
      '$friendships/reject/$senderId';
  static const String budgets = '$privatePrefix/budgets';
  static String budget(String id) => '$budgets/$id';
  static const String analytics = '$privatePrefix/dashboard/analytics';
  static const String webSocket = '$privatePrefix/ws';

  // Query parameter names.
  static const String usernameParam = 'username';
  static const String monthsParam = 'months';
}
