#!/usr/bin/env bash
set -euo pipefail

# Optional helper to sync a local QA ticket markdown file to GitHub Issues via gh CLI.
# Usage:
#   sync_github_issue.sh create  <ticket.md> [--repo owner/name]
#   sync_github_issue.sh comment <issue-number> <message> [--repo owner/name]
#   sync_github_issue.sh close   <issue-number> <verification-comment> [--repo owner/name]

usage() {
  echo "Usage:"
  echo "  $0 create  <ticket.md> [--repo owner/name]"
  echo "  $0 comment <issue-number> <message> [--repo owner/name]"
  echo "  $0 close   <issue-number> <verification-comment> [--repo owner/name]"
  exit 1
}

[ $# -ge 2 ] || usage

ACTION="$1"
shift

if ! command -v gh >/dev/null 2>&1; then
  echo "Error: GitHub CLI ('gh') is not installed." >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Error: 'gh' is not authenticated. Run 'gh auth login' first." >&2
  exit 1
fi

REPO_ARGS=()
ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --repo|-R)
      [ $# -ge 2 ] || usage
      REPO_ARGS=(-R "$2")
      shift 2
      ;;
    *)
      ARGS+=("$1")
      shift
      ;;
  esac
done

case "$ACTION" in
  create)
    [ ${#ARGS[@]} -ge 1 ] || usage
    TICKET_FILE="${ARGS[0]}"
    [ -f "$TICKET_FILE" ] || { echo "Error: Ticket file not found: $TICKET_FILE" >&2; exit 1; }

    TITLE="$(grep -m1 '^# ' "$TICKET_FILE" | sed 's/^# //')"
    [ -n "$TITLE" ] || TITLE="$(basename "$TICKET_FILE" .md)"

    LABEL="bug"
    if grep -qi 'Type.*UI/UX\|Type.*Enhancement' "$TICKET_FILE"; then
      LABEL="enhancement"
    fi

    echo "Creating GitHub issue: [$TITLE] (label: $LABEL)..."
    gh issue create "${REPO_ARGS[@]}" --title "$TITLE" --body-file "$TICKET_FILE" --label "$LABEL" || \
      gh issue create "${REPO_ARGS[@]}" --title "$TITLE" --body-file "$TICKET_FILE"
    ;;

  comment)
    [ ${#ARGS[@]} -ge 2 ] || usage
    ISSUE_NUM="${ARGS[0]}"
    MESSAGE="${ARGS[1]}"
    gh issue comment "${REPO_ARGS[@]}" "$ISSUE_NUM" --body "$MESSAGE"
    ;;

  close)
    [ ${#ARGS[@]} -ge 2 ] || usage
    ISSUE_NUM="${ARGS[0]}"
    COMMENT="${ARGS[1]}"
    gh issue close "${REPO_ARGS[@]}" "$ISSUE_NUM" --comment "$COMMENT"
    ;;

  *)
    usage
    ;;
esac
