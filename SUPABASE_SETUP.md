# Supabase Manual Setup Guide for JusticeConnect

Follow these steps precisely to configure the Supabase project for the JusticeConnect application.

### Step 1
Create a new project from the [Supabase Dashboard](https://supabase.com/dashboard).

### Step 2
Once the project is ready, navigate to the **SQL Editor** from the left-hand menu.

### Step 3
Open the `supabase_schema.sql` file provided in the Flutter project directory. Copy its entire contents and paste it into the SQL Editor. Click **Run** to execute the SQL. This will create all required tables, constraints, triggers, and Row Level Security (RLS) policies.

### Step 4
Navigate to the **Table Editor** and verify that all 12 tables have been created:
- `users`
- `lawyer_profile`
- `cases`
- `hearings`
- `documents`
- `appointments`
- `payments`
- `chat_messages`
- `ai_query`
- `notifications`
- `feedback`
- `complaints`

### Step 5
Navigate to **Authentication → Users** to ensure the authentication module is active.

### Step 6
Configure email authentication:
- Go to **Authentication → Providers**.
- Ensure **Email** is enabled.
- For development purposes, you may want to disable "Confirm email" to test signups more easily, though it's recommended for production.

### Step 7
Check **Storage**:
- Go to **Storage**.
- Click **New Bucket**.
- Name it exactly: `case-documents`
- **Do not** make it public.
- You must create storage policies to allow authenticated users to upload and read documents. Under **Policies**, add policies to allow users to `SELECT`, `INSERT`, and `DELETE` where the bucket is `case-documents` and the user is authenticated.

### Step 8
Go to **Project Settings → API**.
Copy the **Project URL**.

### Step 9
On the same page, copy the **anon / public** key.

### Step 10
Open the Flutter application code.
Navigate to `lib/config/supabase_config.dart`.
Replace the placeholder values with your actual URL and Anon Key:

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  // ...
}
```

### Step 11
Open a terminal in the project root and run:
```bash
flutter pub get
```

### Step 12
Run the application:
```bash
flutter run
```
