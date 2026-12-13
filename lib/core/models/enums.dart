enum UserRole { customer, technician }

enum ServiceType { electricity, plumbing, carpentry, appliances, ac, painting }

enum RequestStatus {
  pending('pending'),
  offered('offered'),
  onTheWay('on_the_way'),
  arrived('arrived'),
  inProgress('in_progress'),
  completed('completed'),
  cancelled('cancelled');

  const RequestStatus(this.value);
  final String value;

  static RequestStatus fromValue(String v) =>
      values.firstWhere((e) => e.value == v);
}