enum UserStatus {
  pending,
  approved,
  rejected,
  unknown;

  static UserStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return UserStatus.pending;
      case 'approved':
        return UserStatus.approved;
      case 'rejected':
        return UserStatus.rejected;
      default:
        return UserStatus.unknown;
    }
  }

  String get displayName {
    switch (this) {
      case UserStatus.pending:
        return 'Pending';
      case UserStatus.approved:
        return 'Approved';
      case UserStatus.rejected:
        return 'Rejected';
      case UserStatus.unknown:
        return 'Unknown';
    }
  }

  bool get isApproved => this == UserStatus.approved;
  bool get isPending => this == UserStatus.pending;
  bool get isRejected => this == UserStatus.rejected;
  bool get isUnknown => this == UserStatus.unknown;
}
