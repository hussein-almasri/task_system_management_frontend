class ApiEndpoints {
  ApiEndpoints._();

  static const login = 'login';
  static const currentUser = 'me';
  static const logout = 'logout';
  static const passwordEmail = 'password/email';
  static const passwordReset = 'password/reset';
  static const departments = 'departments';
  static const users = 'users';
  static const roles = 'roles';
  static const tasks = 'tasks';
  static const reports = 'reports';
  static const notifications = 'notifications';
  static const notificationsReadAll = '$notifications/read-all';
  static const healthCheck = '/up';
  static const tasksTrash = 'tasks/trash';
  static const tasksUpcoming = 'tasks/upcoming';
  static String taskRestore(int id) => '$tasks/$id/restore';
  static String taskForceArchive(int id) => '$tasks/$id/force';
  static const taskArchives = 'task-archives';
  static String taskArchive(int archive) => 'task-archives/$archive';

  static String user(int id) => '$users/$id';
  static String userStatus(int id) => '${user(id)}/status';
  static String department(int id) => '$departments/$id';
  static String task(int id) => '$tasks/$id';
  static String taskStatus(int id) => '${task(id)}/status';
  static String taskAssignments(int id) => '${task(id)}/assignments';
  static String taskAssignment(int taskId, int userId) =>
      '${taskAssignments(taskId)}/$userId';
  static String taskHistory(int id) => '${task(id)}/history';
  static String taskComments(int id) => '${task(id)}/comments';
  static String taskComment(int taskId, int commentId) =>
      '${taskComments(taskId)}/$commentId';
  static String taskAttachments(int id) => '${task(id)}/attachments';
  static String taskAttachmentDownload(int taskId, int attachmentId) =>
      '${taskAttachments(taskId)}/$attachmentId/download';
  static String notificationRead(int id) => '$notifications/$id/read';

  static const dashboardRecentActivities = 'dashboard/recent-activities';
}
