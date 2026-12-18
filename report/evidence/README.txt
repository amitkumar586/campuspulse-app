Evidence behind the numbers in CampusPulse_Project_Report (all runs on 4 November 2026)

backend_test_summary.txt          Maven Surefire totals per test group: 32 tests, 0 failures, 0 errors, 0 skipped.
backend-tests/                    The individual Surefire report files.
mobile_unit_tests_output.txt      Output of the 7 mobile networking unit tests (all passed).
live_integration_test_output.txt  Output of the 3 live integration scenarios, run against a throw-away in-memory
                                  backend (H2, demo data) started on port 8091, so no real database was used.
api_latency_summary.txt           Min / average / 95th percentile / max in ms for each endpoint (30 calls each).
api_latency_raw_samples.csv       The raw 30 samples per endpoint (plus the single sign-in call) behind that summary.

Latency method: 3 warm-up calls, then 30 sequential calls per endpoint with PowerShell Invoke-RestMethod
against the backend on localhost with 3 events in the database. Values include client overhead and are
indicative only.
