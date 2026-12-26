enum UserRole {
  student,
  hostelOwner,
}

extension UserRoleLabel on UserRole {
  String get label => this == UserRole.hostelOwner ? 'Hostel Owner' : 'Student';
}
