# Verification before delivery
- JavaScript syntax checked.
- All eight HTML pages and their relative links/assets checked.
- Mocked-client tests: authorized login, rate save, photo upload and database registration, sign out, non-admin denial, public rate read and secret API-key rejection.
- SQL is prepared for Supabase; the actual project has not been created or connected. Live authentication, RLS, upload and public reads must be verified after connection, before release.

Configured revision: URL and publishable key set; configuration and archive checked locally. Actual live login, writes, public reads and RLS remain to be tested after deployment.
