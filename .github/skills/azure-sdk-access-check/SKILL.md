---
name: azure-sdk-access-check
license: MIT
metadata:
  version: "1.0.0"
description: Check whether a GitHub account is set up correctly for Azure SDK access (public Microsoft and Azure org membership, write access to Azure SDK repos), following https://aka.ms/azsdk/access. Use when someone asks to verify Azure SDK code-owner requirements or GitHub access for a username.
---

# Azure SDK access check

Verify that a GitHub user completed the steps at https://aka.ms/azsdk/access and meets the Azure SDK code-owner requirements.

## 1. Ask for the username

Always ask with the `ask_user` tool (freeform, no choices):

> What GitHub username should I check?

- Wait for the answer. Do **not** assume it's the account signed in to `gh` or the app.
- Trim whitespace and remove a leading `@`.
- If it isn't a valid GitHub username (1–39 chars, letters, digits, single hyphens, no leading/trailing hyphen), ask again.
- Remind the user to check their **public** GitHub account, not an EMU / ESME / Proxima account.

## 2. Preflight

Run:

```
gh auth status --hostname github.com
```

- If `gh` isn't installed: tell the user to install it from https://cli.github.com and run `gh auth login --hostname github.com`, then stop.
- If not authenticated or the token is invalid: tell the user to run `gh auth login --hostname github.com` with their public GitHub account, then stop.

## 3. Run the checks

Replace `<username>` and run each command separately, so one failure doesn't hide the others:

```
gh api "users/<username>/orgs" --paginate --jq '.[].login'
gh api "repos/Azure/azure-sdk-for-net/collaborators/<username>/permission" --jq '.permission'
gh api "repos/Azure/azure-rest-api-specs/collaborators/<username>/permission" --jq '.permission'
gh api "repos/microsoft/mcp/collaborators/<username>/permission" --jq '.permission'
```

If a command fails for any reason (non-zero exit, 401, 403, 404, network error, empty output), mark that check **Could not verify**. Never treat an API error, including a 404, as proof that membership or permission is missing.

## 4. Report

Start with: "If any line is ❌ or ⚠️, re-check the instructions at https://aka.ms/azsdk/access and try again."

**Public org membership** (case-insensitive match on the org list):

| Org       | Status                                                   |
| --------- | -------------------------------------------------------- |
| Microsoft | ✅ Public / ❌ Not publicly listed / ⚠️ Could not verify |
| Azure     | ✅ Public / ❌ Not publicly listed / ⚠️ Could not verify |

This check only sees **public** memberships, so it can't tell "not joined" apart from "joined but private". For each org that is ❌ or ⚠️, tell the user:

1. **Make sure you've joined the org.** This skill can't verify that you joined. Join here if you haven't:
   - Microsoft: https://repos.opensource.microsoft.com/orgs/Microsoft
   - Azure: https://repos.opensource.microsoft.com/orgs/Azure
2. **If you're sure you've joined**, your membership is probably private. Make it public by following GitHub's guide: https://docs.github.com/en/account-and-profile/setting-up-and-managing-your-personal-account-on-github/managing-your-membership-in-organizations/publicizing-or-hiding-organization-membership#changing-the-visibility-of-your-organization-membership — or let this skill do it for you (below).

### Optional: make membership public for them

Offer this only when **all** of these are true:

- An org is ❌ Not publicly listed (or ⚠️ Could not verify).
- The checked username is the account signed in to `gh` (compare with `gh api user --jq '.login'`, case-insensitive). GitHub only lets users publicize their **own** membership. If it's a different account, just give the links above.

Ask with `ask_user` (choices "Yes, I've joined — make it public" / "No"): "Have you already joined <Org>? If so, do you want me to make your membership public?" Only on "Yes", run for each missing org:

```
gh api --method PUT "orgs/<Org>/public_members/<username>"
```

- Success (no output, exit 0): re-run the org check to confirm, then update the report.
- 403 / 404 / other error: the user probably hasn't joined yet (send them to the join link above), SSO may need authorizing, or the token may lack the `write:org` scope (try `gh auth refresh -h github.com -s write:org` and retry once). Otherwise send them to the GitHub guide above. Never treat this failure as proof they aren't a member.

**Repository permissions** (✅ for `write` or `admin`, ❌ otherwise, ⚠️ for Could not verify):

| Repository                 | Permission |
| -------------------------- | ---------- |
| Azure/azure-sdk-for-net    | …          |
| Azure/azure-rest-api-specs | …          |
| microsoft/mcp              | …          |

Note: these three repositories are only a sample. Azure SDK team access covers all of the team's repositories.

If any repository is ❌ or ⚠️, tell the user that write access comes from joining the Azure SDK Partners team: https://aka.ms/azsdk/join/azuresdkpartners. This skill can't grant that access or join for them; they must request it themselves, then re-run this check once it's approved.

## 5. Verdict

- **✅ Valid code owner** — only if both memberships are Public **and** all three repos report `write` or `admin`.
- Otherwise **❌ Not a valid code owner**, followed by a list of what's missing and what couldn't be verified.
