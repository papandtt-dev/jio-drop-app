# Mita Homestay V1.4 — configured website

The existing Flying Steps Kitchen Supabase project is shared with Mita Homestay. Your screenshots indicate that Mita's database setup and admin authorization SQL ran successfully and that the gallery bucket was created. The project URL and publishable key are now in cloud-config.js. Do not change global Auth settings or delete, reset, or migrate the other business's data. Live functionality is not yet tested.

## Upload to your existing GitHub repository

Open https://github.com/papandtt-dev/mita-homestay and choose Add file > Upload files. Upload the contents of the mita-homestay folder to the repository root (not the enclosing folder). If config.js or any property photos have been customized in the repository, preserve them. Do not upload the Mita_Admin_Setup folder. Commit to main and wait for GitHub Pages deployment.

If V1.3 is already live, you need only upload admin.html, admin.css, admin.js, cloud-config.js, cloud.js, public-cloud.js, index.html, rooms.html, gallery.html, styles.css, vendor/ and optionally README.md. If on an older version, also upload the updated experience.html, assets/experience/ and other changed public pages while preserving your customized contact information and pictures.

## Test the administrator page

Open https://papandtt-dev.github.io/mita-homestay/admin.html and sign in with your already authorized Supabase Auth account and existing password. Never disclose passwords or secret/service-role keys. Verify that you can save a nightly rate, refresh and see it on Home and Rooms, then upload a public test property photo and see it on Gallery in a private browsing window. Remove the test photo if appropriate. Sign out and confirm editing is unavailable. If there is a separate non-admin test account, confirm it is denied.

Only intentionally public pictures belong in the gallery. The storage bucket should restrict files to 6 MB and JPEG/PNG/WebP. The booking flow remains an enquiry; it does not collect payments or confirm bookings. Review property details, rates and contact information before accepting bookings.

The setup.sql file is included as a reference only; do not rerun it unnecessarily. Do not change project-wide sign-up or authentication settings for this shared project.
