# Missing inputs and model fallback

`MissingInputFallbackTests` exercises only synthetic aggregate records: absent
measurements, explicit measured zero, partial coverage, serialization and the
same deterministic brief used by `LocalWellnessCoach` when models are unavailable.
No model or Apple service is invoked by these tests. Run `swift test` with the
existing Swift package, or the repository's macOS core-test CI job.

HealthKit queries preserve absent samples as nil; a completed authorization
request is not proof of readable measurements or a way to identify read denial.
Scoring leaves absent goals nil and tracks available-goal coverage separately.
The Screen Time extension now displays an absent daily segment as Unavailable,
without fabricating a zero or update timestamp. A real segment with zero
duration remains a measured zero. Refresh checks current Screen Time approval
before reading cached snapshots. A failed refresh clears in-memory readings and
uses the no-data brief rather than presenting retained values as current access.
Stored history and permissions are not changed.

The daily fallback renderer is in WellnessCore so its real implementation can be
tested without FoundationModels. No-data summaries bypass model/remote attempts;
available summaries retain a usable observation, coverage-review action and
caution. This verifies deterministic software behavior, not medical guidance.

This WSL checkout has no discovered Swift toolchain or Apple SDK. Unit-test
execution is delegated to the existing macOS CI path; native HealthKit denial,
Screen Time rendering, entitlement behavior and iPhone use remain unverified.
The feature-branch CI path runs the synthetic Swift suite and gateway tests only;
it does not start an iOS app or model.
