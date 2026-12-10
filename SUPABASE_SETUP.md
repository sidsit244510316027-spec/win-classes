# Supabase notes library

The public notes page is a static website. GitHub hosts the HTML, CSS, and JavaScript; Supabase stores the PDF files in Storage and the published note metadata in the `public.notes` table. The page reads published notes from Supabase and constructs each public Storage download URL from its `storage_path`.

## Set up the Supabase project

1. In the Supabase SQL Editor, run [`supabase-setup.sql`](./supabase-setup.sql). It creates the expected `public.notes` and `public.note_admins` tables, configures row-level security, and inserts or updates metadata for the ten chapter PDFs. It does not upload, replace, or delete Storage objects.
2. The chapter metadata uses bucket-relative paths `chapter-01.pdf` through `chapter-10.pdf`. Confirm those exact objects already exist in **Storage → notes**; upload them there if they do not.
3. Add an administrator only after their Supabase Auth user exists. The final commented SQL in `supabase-setup.sql` shows how to authorize a user by email. No administrator is authorized by default.
4. Confirm the project URL and publishable key in [`supabase-config.js`](./supabase-config.js) match **Project Settings → API**. These are public browser configuration; never put a `service_role` or secret key in this repository.
5. Publish the static website over HTTPS. The page displays rows where `is_published` is true.

The `notes` Storage bucket is public because the website constructs public-object URLs. Consequently, every object in that bucket is downloadable by anyone who knows its URL, regardless of whether a matching metadata row is published. Store only materials intended to be public there. Storage uploads, edits, and deletes through authenticated APIs are restricted by RLS to users listed in `public.note_admins`; do not expose a service-role key. The 500 MiB bucket limit may be lower than your project's actual storage or plan limits.
