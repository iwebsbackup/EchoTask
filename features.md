# EchoDesk – Complete Functional Development Specification

## 1. Project Overview

EchoDesk is an internal company Voice Task Management and Delegation application.

The application allows employees to:
- Record and send voice-based tasks.
- Assign tasks to other employees.
- Forward existing voice tasks to other employees.
- Add additional instructions while forwarding.
- Track task progress.
- View complete task delegation history.
- Receive notifications and reminders.

The primary objective is to eliminate the problem of losing important voice-based task instructions in WhatsApp conversations.

## 2. Development Instructions

The UI screens have already been designed and implemented in Flutter.

Your responsibility is to convert the existing UI into a fully functional application.

### Strict Requirements

1. First analyse the entire existing Flutter project.
2. Understand the existing screen structure and navigation.
3. Preserve the existing UI design.
4. Do not redesign screens unnecessarily.
5. Do not change the existing visual identity, typography, spacing, components or layout without a technical reason.
6. Replace all mock and static data with actual Firebase data.
7. Implement real audio recording and playback.
8. Implement actual task creation, forwarding and status management.
9. Connect all buttons, navigation elements, filters and interactive components.
10. Maintain clean, reusable and scalable Flutter code.
11. Handle loading, success, error and empty states.
12. Do not use dummy data in the production application.

Every visible interactive element must perform its intended functionality.

---

# 3. Technology Stack

Use the following technologies:

| Component | Technology |
|---|---|
| Mobile Application | Flutter |
| Authentication | Firebase Authentication |
| Realtime Database | Firebase Realtime Database |
| Audio Storage | Firebase Storage |
| Push Notifications | Firebase Cloud Messaging |
| Backend Logic | Firebase Cloud Functions / Trusted Backend |
| Local Preferences | SharedPreferences |
| State Management | Existing architecture or a consistent scalable solution |

### Important

- Firebase Authentication will manage employee authentication.
- Firebase Realtime Database will manage application data.
- Firebase Storage will store voice recordings.
- FCM will handle push notifications.
- Do not store audio binary files inside Realtime Database.
- Store audio metadata and secure storage references in the database.

---

# 4. Authentication System

## Login Screen

Implement the existing login screen.

### Functionality

- Username input.
- Password input.
- Show/Hide password.
- Login button.
- Input validation.
- Loading indicator.
- Authentication error handling.

### Login Flow

1. Employee enters username and password.
2. Convert username into the corresponding company authentication identity.
3. Authenticate using Firebase Authentication.
4. Fetch employee account information from Firebase.
5. Verify that the account is active.
6. Register or update the device FCM token.
7. Navigate to Main Dashboard.

### Account Rules

- No public registration.
- No forgot password.
- Only company-created accounts can log in.
- Admin controls employee account creation.
- Inactive employees cannot access the application.
- Maintain authenticated sessions.
- Logout must invalidate the local authenticated session.

### Security Requirements

- Never store plaintext passwords in Realtime Database.
- Never hardcode production employee passwords in the Flutter application.
- Never create accounts automatically using a hardcoded employee credential list.
- Employee account provisioning must happen through a trusted admin/backend process.
- Firebase Security Rules must prevent unauthorized employee data access.

---

# 5. Employee Management

Every employee must have a unique employee ID.

### Employee Data

- employeeId
- username
- fullName
- email
- designation
- department
- profileImage
- isActive
- createdAt
- updatedAt

### Employee Directory

Implement the existing Employee Directory screen using real Firebase data.

Features:

- Fetch active employees.
- Search employees by name.
- Search by username.
- Filter by department.
- Display employee designation.
- Display profile image or avatar.
- Select employee while creating or forwarding a task.

The currently logged-in employee should not appear as a recipient for their own task assignment.

---

# 6. Voice Recording System

This is a core application feature.

Implement real audio recording in the Create Voice Task screen.

### Recording Features

- Request microphone permission.
- Start recording.
- Pause recording.
- Resume recording.
- Stop recording.
- Display recording duration.
- Display live waveform.
- Playback recorded audio.
- Pause audio playback.
- Resume playback.
- Delete recording.
- Re-record voice note.

### Recording Rules

- Only one recording should be active per task creation session.
- Stop recording before sending.
- User must be able to review audio before submission.
- Handle microphone permission denial.
- Handle recording errors.
- Dispose recording and playback resources correctly.
- Prevent accidental loss of a recording during navigation.

### Audio Storage

Recommended format: AAC/M4A.

Audio files should be uploaded to Firebase Storage.

Suggested storage path:

`voice_tasks/{taskId}/original.m4a`

Save the following metadata:

- Audio storage path.
- Audio URL or secure reference.
- Duration.
- File size.
- MIME type.
- Uploaded timestamp.
- Original uploader ID.

Use authenticated and restricted storage access.

---

# 7. Create Voice Task

Implement the existing Create Voice Task screen.

### Step 1: Select Recipient

- Fetch active employees from Firebase.
- Display employee list.
- Search employees.
- Select one recipient.
- Prevent self-assignment.

### Step 2: Record Voice Note

Implement the complete recording functionality described above.

### Step 3: Additional Information

Fields:

- Additional Note.
- Priority.
- Due Date.

Priority options:

- Low
- Medium
- High
- Urgent

Due date is optional.

### Step 4: Send Task

When the user presses Send Voice Task:

1. Validate recipient.
2. Validate that a recording exists.
3. Stop recording if necessary.
4. Generate a unique Task ID.
5. Upload the original audio to Firebase Storage.
6. Save task information to Firebase Realtime Database.
7. Create the initial assignment record.
8. Send a push notification to the recipient.
9. Show successful submission feedback.
10. Navigate back to the appropriate screen.

### Task Creation Data

- taskId
- originalCreatorId
- originalCreatorName
- originalAudioPath
- originalAudioDuration
- initialRecipientId
- currentAssigneeId
- originalNote
- priority
- dueDate
- status
- createdAt
- updatedAt

Initial status: New.

### Important

If audio upload fails, the task must not be created as successfully submitted.

If the task database write fails after upload, handle the orphaned audio file safely.

Prevent duplicate task creation from repeated button taps.

---

# 8. Inbox

Implement the existing Inbox screen using Firebase Realtime Database.

### Fetching Tasks

Display tasks where the logged-in employee is the current assignee.

### Task Card Information

- Task ID.
- Original sender.
- Voice note duration.
- Additional note.
- Priority.
- Due date.
- Received timestamp.
- Current status.
- Unread indicator.

### Filters

- All
- New
- Acknowledged
- In Progress
- Completed
- Forwarded

### Functionality

- Realtime task updates.
- Open Task Details.
- Search and filter tasks.
- Mark task as acknowledged.
- Display unread tasks distinctly.
- Sort by latest received date.
- Display appropriate empty state.

### Unread Management

Maintain a separate read/seen state for each employee.

Opening a task should update its read state without automatically changing its work status.

---

# 9. Task Details

Implement the existing Task Details screen.

This screen must show the complete task information.

### Task Information

- Unique Task ID.
- Original creator.
- Current assignee.
- Original creation date.
- Last updated date.
- Priority.
- Due date.
- Current status.

### Original Voice Note

- Fetch audio from Firebase Storage.
- Play and pause.
- Display playback progress.
- Display audio duration.
- Support playback speed.
- Handle audio loading and errors.

### Additional Notes

Display all additional notes associated with the task.

Every note should display:

- Employee name.
- Employee ID.
- Note content.
- Date and time.
- Forwarding event reference.

### Task Actions

Implement:

1. Acknowledge.
2. Mark In Progress.
3. Mark Completed.
4. Forward Task.

### Status Rules

New → Acknowledged → In Progress → Completed.

A task can also be forwarded while it is active.

Do not allow arbitrary status changes that violate the task lifecycle.

### Completion

When the current assignee completes the task:

- Update task status.
- Record completion timestamp.
- Record completedBy employee ID.
- Update the activity timeline.
- Notify relevant employees in the delegation chain.

---

# 10. Forward Task

This is one of the most important features.

Implement the existing Forward Task screen.

### Forwarding Workflow

Example:

A → B → C → D

- A creates the original voice note and assigns it to B.
- B receives the voice note.
- B forwards the same voice note to C with an additional note.
- C receives the same original audio and previous instructions.
- C adds another additional note and forwards it to D.
- D completes the task.

### Forwarding Form

- Original Task ID.
- Original voice note player.
- Current employee.
- Recipient selection.
- Employee search.
- Additional Note.
- Forward Task button.

### Forwarding Logic

When B forwards a task to C:

1. Validate the selected recipient.
2. Validate that the task can be forwarded.
3. Preserve the original task ID.
4. Preserve the original voice recording.
5. Preserve all previous additional notes.
6. Add a new delegation event.
7. Add the new additional note.
8. Update the current assignee to C.
9. Update task status to Forwarded.
10. Notify C.
11. Update relevant task views.

### Important Rules

- Never upload the original audio again during forwarding.
- Never replace the original audio.
- Never delete previous notes.
- Never create a completely separate task for forwarding.
- Maintain one original Task ID throughout the entire chain.
- Prevent forwarding to inactive employees.
- Prevent duplicate forwarding submissions.

### Responsibility Tracking

Use Option 1: Track Only.

When B forwards a task to C:

- The task disappears from B's active assigned tasks.
- The task remains visible in B's My Tasks under Forwarded by Me.
- B can monitor its progress.
- C becomes the current responsible employee.
- B can view the complete task history.

The original creator and previous delegators can monitor the task without becoming its current assignee.

---

# 11. Task Forwarding History

Every task must maintain a permanent delegation history.

### Example

Task ID: TSK-10001

| Employee | Action |
|---|---|
| A | Created task |
| A → B | Assigned |
| B → C | Forwarded |
| C → D | Forwarded |
| D | Completed |

### Every Event Must Store

- eventId
- taskId
- fromEmployeeId
- toEmployeeId
- action
- additionalNote
- timestamp
- resultingStatus

### Timeline

Display events chronologically.

Each event should show:

- Employee name.
- Action performed.
- Recipient name.
- Additional note.
- Date and time.

History must never be overwritten when a task is forwarded.

Use server-controlled timestamps wherever possible.

---

# 12. My Tasks

Implement the existing My Tasks screen.

Three categories:

### Assigned to Me

Tasks where the logged-in employee is the current assignee.

### Forwarded by Me

Tasks previously forwarded by the logged-in employee.

Display:

- Current assignee.
- Current status.
- Last activity.
- Due date.

### Created by Me

Tasks originally created by the logged-in employee.

Display:

- Initial recipient.
- Current assignee.
- Current status.
- Complete task history.

### Filters

- All
- Pending
- In Progress
- Completed
- Overdue

All task data must come from Firebase.

---

# 13. Sent Tasks

Implement the existing Sent Tasks screen.

Display tasks originally created by the logged-in employee.

### Task Card Information

- Task ID.
- Original recipient.
- Current assignee.
- Voice note duration.
- Priority.
- Due date.
- Current status.
- Last activity.

### Functionality

- Open Task Details.
- View forwarding chain.
- Monitor progress.
- Search sent tasks.
- Filter by status.

---

# 14. Dashboard

Convert the existing dashboard into a dynamic dashboard.

### Dashboard Statistics

Fetch actual counts:

- Total Tasks Received.
- Pending Tasks.
- In Progress Tasks.
- Completed Tasks.
- Tasks Forwarded.

Statistics must be calculated for the logged-in employee.

Avoid using hardcoded numbers.

### Recent Tasks

Fetch the latest relevant tasks.

### Pending Tasks

Display active tasks assigned to the logged-in employee.

### Quick Actions

- Create Voice Task.
- View Inbox.
- View My Tasks.

### Header Actions

- Search.
- Notifications.
- Profile.

Dashboard should update when relevant Firebase data changes.

---

# 15. Task Search

Implement the existing Task Search screen.

### Search Fields

Search by:

- Task ID.
- Employee name.
- Username.
- Sender.
- Recipient.
- Additional note keywords.

### Filters

- Status.
- Priority.
- Date range.
- Employee.

### Search Scope

Employees can search tasks they are authorized to access:

- Tasks assigned to them.
- Tasks created by them.
- Tasks forwarded by them.
- Tasks in their delegation chain.

Never expose unrelated employees' private task data.

Implement efficient queries and pagination where necessary.

---

# 16. Notifications

Implement the existing Notifications screen.

Use Firebase Cloud Messaging for push notifications and Realtime Database for notification records.

### Notification Types

1. New task assigned.
2. Task forwarded.
3. Task acknowledged.
4. Task marked In Progress.
5. Task completed.
6. Additional note added.
7. Deadline approaching.
8. Task overdue.

### Notification Data

- notificationId
- recipientId
- taskId
- title
- message
- type
- isRead
- createdAt

### Functionality

- Receive push notifications.
- Display notification history.
- Mark notification as read.
- Open the relevant task when tapped.
- Handle foreground notifications.
- Handle background notifications.
- Handle notification tap when the application is terminated.

### Notification Recipients

- New assignment: New recipient.
- Forwarding: New recipient and relevant previous delegators.
- Completion: Original creator and previous delegators.
- Status updates: Relevant employees in the task chain.

Avoid sending duplicate notifications for the same event.

---

# 17. Employee Directory

Implement real employee directory functionality.

Features:

- Fetch active employees.
- Search employees.
- Filter by department.
- View employee profile.
- Display designation.
- Display profile image.

Use actual employee records instead of the existing static employee list.

---

# 18. Profile & Settings

Implement the existing Profile & Settings screen.

### Profile Information

Fetch actual information from Firebase:

- Full name.
- Username.
- Email.
- Designation.
- Department.
- Profile image.

### Notification Preferences

Implement:

- New & Forwarded Tasks.
- Deadline & Overdue Reminders.

Preferences must persist across app restarts.

### Audio Playback

Implement:

- Default playback speed.
- Auto-play Next Voice Note.

Persist the settings locally or remotely as appropriate.

### Logout

- Show confirmation dialog.
- Sign out from Firebase Authentication.
- Clear user-specific session data.
- Navigate to Login Screen.

---

# 19. Firebase Realtime Database Structure

Use a structured and scalable database.

Suggested structure:

## Employees

`Employees/{employeeId}`

Fields:

- username
- fullName
- email
- designation
- department
- profileImage
- isActive
- createdAt

## Tasks

`Tasks/{taskId}`

Fields:

- taskId
- originalCreatorId
- originalCreatorName
- originalAudioPath
- originalAudioDuration
- originalNote
- priority
- dueDate
- initialRecipientId
- currentAssigneeId
- status
- createdAt
- updatedAt
- completedAt
- completedBy

## Task Events

`TaskEvents/{taskId}/{eventId}`

Fields:

- eventId
- taskId
- fromEmployeeId
- toEmployeeId
- action
- additionalNote
- timestamp
- resultingStatus

## Task Inbox Index

`EmployeeTasks/{employeeId}/{taskId}`

Fields:

- relationship
- isRead
- receivedAt

Relationship values:

- assigned
- forwarded
- created
- delegated

This index should support efficient employee-specific task queries.

## Notifications

`Notifications/{employeeId}/{notificationId}`

Fields:

- notificationId
- taskId
- title
- message
- type
- isRead
- createdAt

## Device Tokens

`DeviceTokens/{employeeId}/{deviceId}`

Fields:

- fcmToken
- platform
- updatedAt

## User Settings

`UserSettings/{employeeId}`

Fields:

- newTaskNotifications
- deadlineReminders
- defaultPlaybackSpeed
- autoPlayNext

### Database Rules

- Only authenticated users can access protected data.
- Employees can only access tasks in their authorized delegation chain.
- Only the current assignee can update task execution status.
- Only authorized employees can forward tasks.
- Original task information must not be modified during forwarding.
- Task events must be append-only.
- Employees cannot modify other employees' credentials.
- Admin-only operations must be protected.
- All important writes must be validated by trusted backend logic.

---

# 20. Firebase Storage Structure

Suggested structure:

`voice_tasks/{taskId}/original.m4a`

Optional profile images:

`employee_profiles/{employeeId}/profile.jpg`

### Storage Requirements

- Authenticated access.
- Appropriate file size limits.
- Audio MIME type validation.
- Secure read/write permissions.
- No unrestricted public access.
- Original audio must remain unchanged.

Forwarding must reuse the existing audio reference.

---

# 21. Realtime Synchronization

Use Firebase Realtime Database listeners where appropriate.

Synchronize:

- Inbox tasks.
- Task status.
- Current assignee.
- Forwarding history.
- Additional notes.
- Notifications.
- Dashboard statistics.

When another employee forwards or completes a task, the relevant employee screens should reflect the updated information without requiring manual refresh.

Remove unnecessary listeners when screens are disposed.

---

# 22. Error Handling

Handle the following situations:

- No internet connection.
- Authentication failure.
- Inactive employee.
- Microphone permission denied.
- Recording failure.
- Audio upload failure.
- Audio playback failure.
- Firebase database failure.
- Notification permission denied.
- Invalid recipient.
- Task already forwarded.
- Task already completed.
- Unauthorized task access.

Display clear and user-friendly messages.

Do not silently fail.

---

# 23. Performance & Code Quality

- Use reusable services and widgets.
- Separate UI, models, repositories and business logic.
- Avoid putting Firebase operations directly inside UI widgets.
- Use proper asynchronous handling.
- Dispose audio controllers and Firebase listeners.
- Avoid unnecessary database reads.
- Use pagination for large task histories.
- Use server timestamps.
- Handle duplicate requests.
- Implement proper security rules.
- Maintain null safety.
- Keep code modular and maintainable.

Suggested architecture:

`lib/`

- `data/`
- `models/`
- `repositories/`
- `services/`
- `providers/` or `controllers/`
- `screens/`
- `widgets/`
- `theme/`
- `utils/`

---

# 24. Development Implementation Order

Implement the functionality in the following order.

### Phase 1 – Foundation

- Review existing Flutter project.
- Create employee and task models.
- Implement Firebase database services.
- Implement secure authentication.
- Implement employee fetching.
- Implement Firebase Security Rules.

### Phase 2 – Audio

- Microphone permissions.
- Audio recording.
- Pause and resume.
- Audio playback.
- Firebase Storage integration.

### Phase 3 – Task Management

- Create Voice Task.
- Inbox.
- Task Details.
- Acknowledge Task.
- Update Task Status.

### Phase 4 – Delegation

- Forward Task.
- Additional Notes.
- Task Events.
- Forwarding History.
- Responsibility Tracking.

### Phase 5 – Dashboard & Discovery

- Dashboard statistics.
- My Tasks.
- Sent Tasks.
- Task Search.
- Employee Directory.

### Phase 6 – Notifications & Settings

- FCM integration.
- Notification history.
- Task notifications.
- Deadline reminders.
- Profile.
- User preferences.
- Logout.

### Phase 7 – Testing

- Test authentication.
- Test audio recording and upload.
- Test task creation.
- Test forwarding across multiple employees.
- Test complete delegation history.
- Test status synchronization.
- Test notifications.
- Test unauthorized access.
- Test offline and failure scenarios.

---

# 25. Final Acceptance Criteria

The application will be considered functional only when the following complete workflow works:

1. Employee A logs in using company credentials.
2. Employee A opens Create Voice Task.
3. Employee A selects Employee B.
4. Employee A records a voice note.
5. Employee A adds an additional note and selects priority.
6. Employee A sends the task.
7. Employee B receives a push notification.
8. Employee B sees the task in Inbox.
9. Employee B plays the original voice note.
10. Employee B acknowledges the task.
11. Employee B marks it In Progress.
12. Employee B forwards the same voice note to Employee C.
13. Employee B adds an additional note.
14. Employee C receives the task and can see the complete previous instructions.
15. Employee C forwards it to Employee D.
16. Employee D completes the task.
17. Employee A, B and C can see the updated completion status.
18. The complete A → B → C → D delegation history remains available.
19. The original voice recording remains unchanged.
20. All relevant dashboard counts and task lists update correctly.

## Final Instruction

Do not stop after connecting Firebase Authentication or making a few buttons functional.

The objective is to deliver a complete working internal company application.

Preserve the existing EchoDesk UI and implement all business logic behind it.

Prioritize data integrity, task accountability, audio reliability, security and smooth employee workflows.

Do not mark any feature as completed until it has been implemented and tested successfully.