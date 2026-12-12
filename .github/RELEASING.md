# Build and release setup

Both workflows generate `.release/CHANGELOG.md` before packaging. The generated file is ignored by Git; it is supplied to BigWigs Packager as a manual changelog and saved with the build artifacts. Release notes do not create a bot commit. GitHub Releases retains published release notes.

## Source version fallback

After packaging succeeds, a separate job checks out current `main` and updates only `X-PreviousVersion` in `ElvUI_ActionBarMasks/ElvUI_ActionBarMasks.toc` for an eligible stable release. A tag such as `v1.7.0` makes unpackaged checkouts display `1.7.0-git`. Packaged builds keep their full packager-generated version.

The updater accepts stable numeric tags with an optional `v` prefix. It skips prereleases, stale releases, and releases unrelated to the latest stable release reachable from `main`. It uses Git history rather than numeric version sorting. Repeated runs do not create another commit when the fallback already matches.

The source-version job runs after successful packaging even if a later announcement fails. It commits only the TOC as `chore(internal): update source fallback to TAG`, then pushes normally to `main` using `GITHUB_TOKEN`. That token does not trigger another push workflow. Main branch rules must allow the bot's push; a rejected or non-fast-forward push fails the job without rewriting branch history.

## Commit subjects

| Prefix | Release notes |
| --- | --- |
| `feat:`, `feat(scope):` | Added |
| `fix:`, `fix(scope):` | Fixed |
| `perf:`, `perf(scope):` | Improved |
| Any accepted prefix with `(internal)` scope | Omitted |
| Other prefixes or no prefix | Omitted |

Write the subject for players, for example `feat: additional customization options`, so it reads naturally beneath “Added.” Scopes and prefixes are removed from notes. `!` marks a breaking change. Merge subjects and duplicate notes are omitted. If nothing matches, notes say “Maintenance release.”

Version tags use forms such as `0.1.0`, `v0.1.0`, or `0.2.0-beta.1`. Tag builds use changes since the previous reachable version tag; branch builds use changes since the latest reachable version tag. Without a previous tag, matching commits from the full history are included. Both checkouts fetch full history.

## Package names

Both workflows set ZIP filenames and upload labels to `ElvUI_ActionBarMasks-{project-version}`. Packager's `-n` argument uses a colon to separate the filename template from the upload label template. Providing only the filename leaves the upload label at its default.

A `0.1.0` tag produces `ElvUI_ActionBarMasks-0.1.0.zip` and an `ElvUI_ActionBarMasks-0.1.0` label. Later development builds use Git's tag-distance version, such as `ElvUI_ActionBarMasks-0.1.0-3-gabcdef0`. Before any version tag exists, the version is the abbreviated commit SHA. Adding a version tag triggers the release workflow; it is a publishing action.

## GitHub configuration

- `CF_API_TOKEN` secret: CurseForge upload token. Workflows also accept the older `CF_API_KEY` secret name as a fallback.
- `WAGO_API_TOKEN` secret: Wago upload token.
- `DISCORD_COMMITS_WEBHOOK` secret: development notification webhook. If absent, notifications are skipped.
- `ANNOUNCER_BOT_TOKEN` secret: release bot token. If absent, announcements are skipped.
- `GITHUB_TOKEN`: provided by Actions; release workflow grants it `contents: write` and passes it to packager as `GH_API_TOKEN`.
- The addon TOC configures CurseForge project `581040` and Wago project `e56nY2N9`. Uploads also require the corresponding API secrets. Store upload credentials only in secrets.

Release announcements use news channel `1164433316976537620`. The bot needs permission to view the channel, send messages, embed links, and publish its messages there. The Python sender supports a standard embed and Components V2, using the same title, changelog, addon-page/community links, banner, and release date. It then publishes the posted message to following channels. Lengthy notes are shortened with a link to the full GitHub release. Development notifications keep the Repooc Reforged community banner and all pushed commit details, including internal commits; only player-facing changelogs are filtered.

### Announcement format

Set the GitHub Actions repository variable `DISCORD_RELEASE_FORMAT` to `embed` or `v2`. If unset, standard `embed` is used. Change it back to `embed` to revert future announcements without editing code. V2 uses a green container, text sections, link buttons, separators, and the community banner. It cannot use the traditional `content` or `embeds` fields.

The send step builds and posts the selected format directly; no preview JSON file or dry-run is required. For an optional local preview, use `--format embed --dry-run` or `--format v2 --dry-run` and redirect the output to a JSON file for importing into message.style. The workflow does not generate or upload these previews.

V2 publishing still needs a live end-to-end test. There is no automatic resend in another format if publishing fails, because the first message may already exist. Switching formats applies to future messages; it does not convert existing Discord posts.

If posting succeeds but publishing fails, the script reports the posted message ID. Publish that message manually or run `python .github/scripts/announce_release.py --message-id MESSAGE_ID` with the same bot/channel environment variables to retry publishing without sending a duplicate announcement. Rerunning the entire release job can post again.

Addon support links to https://discord.com/channels/1162274244487561216/1259294228563890217. The existing Netlify hook is retained as an optional `DEPLOY_REPOOC_ORG` secret. A missing hook skips the website refresh; a failed refresh is reported without blocking the Discord announcement. Historical root `CHANGELOG.md` is preserved; only generated `.release/CHANGELOG.md` is used for new packages and release notes.

## Local checks

Run `python .github/scripts/test_changelog.py` for isolated Git history tests. Run `python .github/scripts/changelog.py --output .release/CHANGELOG.md` (create `.release` first) to preview development notes without packaging, uploading, or sending Discord messages. Workflows and uploads still require an actual Actions run after secrets are configured.

Run `python .github/scripts/test_announce_release.py` for embed and mocked send/publish tests. To inspect the JSON payload without a token or network calls, set `GITHUB_REF_NAME` and `GITHUB_REPOSITORY`, then run `python .github/scripts/announce_release.py --dry-run --changelog PATH_TO_CHANGELOG`.

Run `python .github/scripts/test_update_source_version.py` for isolated Git-history tests of stable fallback updates, stale jobs, branch reachability, prereleases, and TOC preservation. The release workflow runs the updater with `python .github/scripts/update_source_version.py --tag TAG`; the script edits the local TOC when eligible but does not commit or push by itself.

## Development commit messages

Branch builds use the addon-owned `.github/scripts/announce_commits.py` sender
with the existing `DISCORD_COMMITS_WEBHOOK` secret. These are ordinary webhook
messages: they are never published or crossposted and need no announcement bot.
Release publishing remains controlled by the separate release workflow.

`DISCORD_COMMITS_FORMAT` is a repository variable: `v2` (default) or `embed`.
Components V2 uses a branded container with addon/branch information, linked
commit titles, authors, short body excerpts, compare/build links, and a community
banner on the final part. Both formats use the same commit groups. All pushed
commit entries are included, including internal commits; long text is shortened
with links to full commits. The sender splits at five commits or the text budget,
whichever comes first, so large pushes do not exceed Discord's message limits.

HTTP failures fail the notification step. Rate-limit responses receive bounded
retries using Discord's retry delay; uncertain sends are not automatically retried.
Successful message IDs appear in logs and the Actions step summary. After a
partial failure, inspect Discord and resume using the original push event and
`--start-part N` from the error. Rerunning the whole job can duplicate earlier parts.
No automatic format fallback resends an uncertain message.

Run `python .github/scripts/test_announce_commits.py` for offline payload and
mocked-delivery tests. To preview payload JSON without secrets or network calls:

```sh
python .github/scripts/announce_commits.py --event push-event.json --addon-name "ActionBar Masks" --dry-run
```

Add `--format embed` to inspect the alternate layout. Tests and dry runs never
send messages. Live webhook rendering still requires an actual branch build.
