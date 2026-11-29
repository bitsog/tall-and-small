# Owner Portal — Direct Before/After Photo Upload

The secure Owner Portal at https://tallandsmallyardwork.com/owner.html supports direct photo projects without Twilio.

## Workflow
1. Sign in as ben, chinecherem, or julia.
2. Under **Our Work — photo projects**, enter a general job title (no addresses or customer names); click **Create private job**.
3. Select one or more BEFORE pictures and click **Upload BEFORE**; select AFTER pictures and click **Upload AFTER**.
4. Uploaded pictures remain private and appear as previews in the project card.
5. At least one visible AFTER photo is required before **Publish to website** becomes available.
6. Publishing requires a confirmation; only then are copies placed in the public gallery. Projects may be renamed, and pictures hidden or restored; jobs may be archived or restored as before.

## Implementation and privacy
- Each photo is decoded in the browser, resized to a maximum dimension of 1800px, re-encoded as JPEG to remove embedded metadata such as GPS, and must be under 5 MiB.
- The `work-owner` Edge Function verifies the active Supabase Auth bearer token, confirmed owner email and server-side owner allowlist before every action.
- `create_project` creates a private, held job with `created_via='portal'`.
- `prepare_photo` returns a short-lived signed upload token scoped to a newly generated path in private bucket `yard-project-drafts`.
- The browser sends JPEG data directly to Supabase Storage using `uploadToSignedUrl`, not through the function request body. `complete_photo` verifies the stored JPEG and records its metadata. Unfinished uploads have no visible gallery record.
- `publish_project` copies confirmed, unhidden photos into `yard-project-public`, then marks the project published; on an error it attempts to remove public copies and reset metadata.
- Maximum 24 photos per project. Supported browser upload types depend on the device's decoding capabilities (including native HEIC support where available).
- `created_via` defaults to `sms` for pre-existing SMS jobs. SMS `RESUME` only sees held SMS jobs, so portal drafts don't interfere with the text workflow.
- No changes to customer review submission, review approval, or Twilio messaging configuration.

## Validation
- Database transaction test of isolated held portal/SMS jobs and two photo-type records passed; all test data rolled back.
- Still needs browser acceptance test with an authenticated owner, real images, and one controlled publication to verify the entire upload-to-gallery chain.
- No actual photos have been uploaded, SMS messages sent, or test publications created during backend development.
