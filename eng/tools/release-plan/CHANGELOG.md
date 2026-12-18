# Changelog

## Unreleased

### Fixed

- Create a fresh release plan for a same-version SDK patch when matching plans are Finished, and reuse any matching unfinished plan. Finished-plan replacement requires azsdk CLI 0.6.61 or later.
- Select a pull request only when it is merged and its merge commit SHA matches the triggering commit, rather than using the first associated pull request.
