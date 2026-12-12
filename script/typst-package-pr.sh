#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: typst-package-pr.sh [options]

Prepare a Typst official packages PR for the version in typst.toml.

Options:
  --dry-run                 Generate and validate package files without git push or PR creation.
  --create-pr               Create the GitHub PR after pushing the branch.
  --create-pr-only          Create the GitHub PR from an existing pushed branch and pr-body.md.
  --pr-reviewed             Required with --create-pr or --create-pr-only after human review.
  --allow-dirty             Allow a dirty source repo. Use only for intentional local validation.
  --force-workdir           Remove an existing temporary workdir before starting.
  --workdir <path>          Workdir to use. Defaults to /tmp/typst-packages-<name>-<version>.
  --fork <repo-url>         Fork remote. Defaults to git@github.com:golixp/typst-official-packages-repo.git.
  --fork-owner <owner>      GitHub owner for PR head. Defaults to golixp.
  --upstream <repo-url>     Upstream remote. Defaults to git@github.com:typst/packages.
  --change-summary <text>   Human-readable update summary for the PR body.
  --ai-tool-model <text>    AI disclosure text, including tool and exact model.
  -h, --help                Show this help.

Default behavior prepares, validates, commits, and pushes the PR branch, then prints
the PR title and body. After human review, use --create-pr-only --pr-reviewed to
open the PR without regenerating the release commit.
EOF
}

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PACKAGE_ID="$(bash script/publish.sh --package-id)"
PACKAGE_NAME="${PACKAGE_ID%/*}"
PACKAGE_VERSION="${PACKAGE_ID#*/}"

DRY_RUN=0
CREATE_PR=0
CREATE_PR_ONLY=0
PR_REVIEWED=0
ALLOW_DIRTY=0
FORCE_WORKDIR=0
FORK_REPO="git@github.com:golixp/typst-official-packages-repo.git"
FORK_OWNER="golixp"
UPSTREAM_REPO="git@github.com:typst/packages"
WORKDIR="/tmp/typst-packages-${PACKAGE_NAME}-${PACKAGE_VERSION}"
CHANGE_SUMMARY=""
AI_TOOL_MODEL="OpenAI Codex, model confirmed by the current release session"

fail() { echo "error: $*" >&2; exit 1; }

while (( $# )); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --create-pr) CREATE_PR=1 ;;
    --create-pr-only) CREATE_PR_ONLY=1 ;;
    --pr-reviewed) PR_REVIEWED=1 ;;
    --allow-dirty) ALLOW_DIRTY=1 ;;
    --force-workdir) FORCE_WORKDIR=1 ;;
    --workdir|--fork|--fork-owner|--upstream|--change-summary|--ai-tool-model)
      [[ -n "${2:-}" ]] || fail "$1 requires a value"
      case "$1" in
        --workdir) WORKDIR="$2" ;;
        --fork) FORK_REPO="$2" ;;
        --fork-owner) FORK_OWNER="$2" ;;
        --upstream) UPSTREAM_REPO="$2" ;;
        --change-summary) CHANGE_SUMMARY="$2" ;;
        --ai-tool-model) AI_TOOL_MODEL="$2" ;;
      esac
      shift
      ;;
    -h|--help) usage; exit 0 ;;
    *) fail "unknown argument $1" ;;
  esac
  shift
done

if (( CREATE_PR || CREATE_PR_ONLY )); then
  (( ! (CREATE_PR && CREATE_PR_ONLY) )) || fail "use either --create-pr or --create-pr-only"
  (( ! DRY_RUN )) || fail "--dry-run does not support PR creation"
  (( PR_REVIEWED )) || fail "PR creation requires --pr-reviewed after human review of the PR body"
  command -v gh >/dev/null || fail "gh is required for PR creation"
fi

BRANCH="v${PACKAGE_VERSION}"
PACKAGE_PATH="packages/preview/${PACKAGE_ID}"
PR_TITLE="${PACKAGE_NAME}:${PACKAGE_VERSION}"
PR_BODY_FILE="${WORKDIR}/pr-body.md"

show_pr() {
  printf 'PR title:\n%s\n\nPR body:\n' "$PR_TITLE"
  cat "$PR_BODY_FILE"
}

create_pr() {
  gh pr create \
    --repo typst/packages \
    --base main \
    --head "${FORK_OWNER}:${BRANCH}" \
    --title "$PR_TITLE" \
    --body-file "$PR_BODY_FILE"
}

if (( CREATE_PR_ONLY )); then
  [[ -f "$PR_BODY_FILE" ]] || fail "PR body file not found: $PR_BODY_FILE"
  show_pr
  create_pr
  exit 0
fi

for command in git typst; do
  command -v "$command" >/dev/null || fail "required command not found: $command"
done

SOURCE_STATUS="$(git status --porcelain)"
if [[ -n "$SOURCE_STATUS" ]]; then
  (( ALLOW_DIRTY )) || fail "source repository has uncommitted changes
$SOURCE_STATUS"
  echo "warning: source repository has uncommitted changes; continuing because --allow-dirty was provided" >&2
fi

if [[ -e "$WORKDIR" ]]; then
  (( FORCE_WORKDIR )) || fail "workdir already exists: $WORKDIR. Use --force-workdir to remove it first."
  # --force-workdir 仅用于复用之前的工作目录，避免误删任意路径。
  [[ -d "$WORKDIR/$PACKAGE_PATH" && -f "$PR_BODY_FILE" ]] || fail "not a prepared $PACKAGE_ID workdir: $WORKDIR"
  rm -rf -- "$WORKDIR"
fi

echo "Validating source package..."
typst compile example.typ - >/dev/null

if (( DRY_RUN )); then
  mkdir -p "$WORKDIR"
else
  git clone --depth 1 --no-checkout --filter=tree:0 "$FORK_REPO" "$WORKDIR"
  cd "$WORKDIR"
  git sparse-checkout init
  git sparse-checkout set "packages/preview/${PACKAGE_NAME}"
  git remote add upstream "$UPSTREAM_REPO"
  git config remote.upstream.partialclonefilter tree:0
  git fetch upstream main --depth=1
  git checkout -b "$BRANCH" upstream/main
  cd "$ROOT_DIR"
fi

bash "$ROOT_DIR/script/publish.sh" "${WORKDIR}/${PACKAGE_PATH}"

echo "Validating generated package..."
typst compile \
  --package-path "${WORKDIR}/packages" \
  "${WORKDIR}/${PACKAGE_PATH}/template/main.typ" \
  "${WORKDIR}/package-template.pdf"

cat > "$PR_BODY_FILE" <<EOF
I am submitting
- [ ] a new package
- [x] an update for a package

Description: Update \`${PACKAGE_NAME}\` to \`${PACKAGE_VERSION}\`.

${CHANGE_SUMMARY}

Validation (paths relative to a fresh checkout):
- \`typst compile example.typ - >/dev/null\`
- \`bash script/publish.sh ${PACKAGE_PATH}\` (build package and render its first page as thumbnail)
- \`typst compile --package-path packages ${PACKAGE_PATH}/template/main.typ package-template.pdf\`

AI assistance disclosure:
This package update and PR preparation were assisted by ${AI_TOOL_MODEL}.
EOF

if (( ! DRY_RUN )); then
  git -C "$WORKDIR" add "$PACKAGE_PATH"
  git -C "$WORKDIR" commit -m "$PR_TITLE"
  git -C "$WORKDIR" push origin "$BRANCH"
fi

show_pr
if (( CREATE_PR )); then
  create_pr
elif (( DRY_RUN )); then
  echo "Dry run complete; no branch was pushed and no PR can be created from this workdir."
else
  echo "After human review, create the PR with:"
  echo "  bash $ROOT_DIR/script/typst-package-pr.sh --create-pr-only --pr-reviewed --workdir $WORKDIR --fork-owner $FORK_OWNER"
fi
