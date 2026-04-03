class ApiEndpoints {
  static const String issues = '/issues.json';
  static String issue(int id) => '/issues/$id.json';

  static const String projects = '/projects.json';
  static String project(String idOrIdentifier) =>
      '/projects/$idOrIdentifier.json';
  static String projectMemberships(String projectId) =>
      '/projects/$projectId/memberships.json';

  static const String timeEntries = '/time_entries.json';
  static String timeEntry(int id) => '/time_entries/$id.json';

  static const String users = '/users.json';
  static String user(int id) => '/users/$id.json';
  static const String currentUser = '/users/current.json';

  static String memberships(String projectId) =>
      '/projects/$projectId/memberships.json';
  static String membership(int id) => '/memberships/$id.json';

  static const String issueStatuses = '/issue_statuses.json';
  static const String trackers = '/trackers.json';
  static const String issuePriorities = '/enumerations/issue_priorities.json';
  static const String timeEntryActivities =
      '/enumerations/time_entry_activities.json';
  static const String roles = '/roles.json';
}
