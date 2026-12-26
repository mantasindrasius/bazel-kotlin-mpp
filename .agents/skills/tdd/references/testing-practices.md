---
description:
---

For testing practices, anti-patterns, and test composition guidelines,
see the profile's test-style section (`.agents/profile/tooling.md` § _Test style_)

Every test you write or rewrite is **fluent**: load the
[`fluent-tests`](../../fluent-tests/SKILL.md) skill before the first one, and meet the bar in
[`testing/references/fluent-style.md`](../../testing/references/fluent-style.md) — even when the
suite you add to is not fluent. Do not rewrite that suite's other tests in the same change.
