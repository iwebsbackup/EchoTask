import '../services/auth_service.dart';

class Employee {
  const Employee(this.name, this.email);
  final String name;
  final String email;
}

class Assets {
  Assets._();
  static const logo = 'assets/images/logo.png';
}

/// Fed accounts, minus admin and whoever is logged in.
List<Employee> get directory => [
  for (final u in AuthService.employeeUsernames)
    if (u != AuthService.username)
      Employee(
        '${u[0].toUpperCase()}${u.substring(1)}',
        '$u@proximatix.com',
      ),
];
