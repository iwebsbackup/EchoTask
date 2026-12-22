/// Static UI-phase data. Replace with Firebase (Auth + RTDB) in the functional phase.

class Employee {
  const Employee(this.name, this.role, this.dept, this.avatar);
  final String name;
  final String role;
  final String dept;
  final String avatar;
}

class Assets {
  Assets._();
  static const logo = 'assets/images/Logo.png';
  static const elena = 'assets/avatars/elena.jpg';
  static const marcus = 'assets/avatars/marcus.jpg';
  static const priya = 'assets/avatars/priya.jpg';
  static const david = 'assets/avatars/david.jpg';
  static const sarah = 'assets/avatars/sarah.jpg';
}

const currentUser = Employee(
  'Elena Rostova',
  'Senior Operations Lead',
  'Operations',
  Assets.elena,
);

const marcus = Employee(
  'Marcus Vance',
  'Logistics Manager',
  'Operations',
  Assets.marcus,
);
const priya = Employee('Priya Nair', 'Product Lead', 'Product', Assets.priya);
const david = Employee(
  'David Chen',
  'Engineering Lead',
  'Engineering',
  Assets.david,
);
const sarah = Employee(
  'Sarah Jenkins',
  'Finance Director',
  'Finance',
  Assets.sarah,
);

const directory = <Employee>[marcus, priya, david, sarah];

/// A task row as shown in Inbox / Dashboard / My Tasks / Search.
class MockTask {
  const MockTask({
    required this.id,
    required this.person,
    this.avatar,
    required this.priority,
    required this.status,
    required this.duration,
    this.note = '',
    this.due = '',
    this.stamp = '',
    this.unread = false,
    this.category = 'assigned',
  });
  final String id;
  final String person;
  final String? avatar;
  final String priority;
  final String status;
  final String duration;
  final String note;
  final String due;
  final String stamp;
  final bool unread;
  final String category;
}

const inboxTasks = <MockTask>[
  MockTask(
    id: 'TSK-4092',
    person: 'Marcus Vance',
    avatar: Assets.marcus,
    priority: 'Urgent',
    status: 'New',
    duration: '01:18',
    note: 'Confirm Q4 warehouse audit checklist with logistics lead before 3:00 PM.',
    due: 'Due Today, 3:00 PM',
    stamp: 'Today 09:42 AM',
    unread: true,
  ),
  MockTask(
    id: 'TSK-4089',
    person: 'Priya Nair',
    avatar: Assets.priya,
    priority: 'High',
    status: 'In Progress',
    duration: '00:46',
    note: 'Review updated client onboarding SLA terms and approve release.',
    due: 'Due Dec 22',
    stamp: 'Yesterday 02:15 PM',
  ),
  MockTask(
    id: 'TSK-4085',
    person: 'Sarah Jenkins',
    avatar: Assets.sarah,
    priority: 'Medium',
    status: 'Acknowledged',
    duration: '01:04',
    note: 'Reconcile Q4 travel expense receipts for the operations team.',
    due: 'Due Dec 24',
    stamp: 'Dec 19, 11:10 AM',
  ),
];

const myTasks = <MockTask>[
  MockTask(
    id: 'TSK-4092',
    person: 'From Marcus Vance',
    priority: 'Urgent',
    status: 'In Progress',
    duration: '01:18',
    due: 'Due Today · Updated 10m ago',
    category: 'assigned',
  ),
  MockTask(
    id: 'TSK-4088',
    person: 'Delegated to David Chen',
    priority: 'High',
    status: 'Forwarded',
    duration: '02:05',
    note: 'Tracking: David marked In Progress (2h ago)',
    due: 'Due Dec 23',
    category: 'forwarded',
  ),
  MockTask(
    id: 'TSK-4079',
    person: 'Assigned to Priya Nair',
    priority: 'Medium',
    status: 'Completed',
    duration: '00:54',
    due: 'Completed Dec 19',
    category: 'created',
  ),
];

const searchTasks = <MockTask>[
  MockTask(
    id: 'TSK-4092',
    person: 'Sarah Jenkins → Marcus Vance → Elena Rostova',
    priority: 'Urgent',
    status: 'In Progress',
    duration: '01:18',
    note: 'Confirm Q4 warehouse audit checklist with logistics lead before 3:00 PM.',
    due: 'Dec 20',
  ),
  MockTask(
    id: 'TSK-4061',
    person: 'Elena Rostova → Marcus Vance',
    priority: 'Medium',
    status: 'Completed',
    duration: '00:39',
    note: 'Schedule warehouse forklift safety inspection for January.',
    due: 'Dec 14',
  ),
];
