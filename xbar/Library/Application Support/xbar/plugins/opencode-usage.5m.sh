#!/usr/bin/env bash
# <xbar.title>OpenCode Usage</xbar.title>
# <xbar.version>v1.0</xbar.version>
# <xbar.author.github>travis-g</xbar.author.github>
# <xbar.desc>Shows local OpenCode token usage and OpenCode Go allowance meters.</xbar.desc>
# <xbar.dependencies>bash,sqlite3,jq,curl,opencode</xbar.dependencies>

export PATH="$HOME/.opencode/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

DB="file:$HOME/.local/share/opencode/opencode.db?mode=ro"

# Format a token count as 999, 12.3K, 2.8M, or 23M.
format_tokens() {
  local n="${1:-0}"
  if (( n >= 1000000 )); then
    if (( n >= 10000000 )); then
      printf '%dM' $(( (n + 500000) / 1000000 ))
    else
      local tenths=$(( (n + 50000) / 100000 ))
      printf '%d.%dM' $(( tenths / 10 )) $(( tenths % 10 ))
    fi
  elif (( n >= 1000 )); then
    if (( n >= 100000 )); then
      printf '%dK' $(( (n + 500) / 1000 ))
    else
      local tenths=$(( (n + 50) / 100 ))
      printf '%d.%dK' $(( tenths / 10 )) $(( tenths % 10 ))
    fi
  else
    printf '%d' "$n"
  fi
}

# Convert microcents (1e-8 USD) to $1.23; show whole dollars as $12.
format_usd() {
  local microcents="${1:-0}"
  local cents=$(( (microcents + 500000) / 1000000 ))
  if (( cents % 100 == 0 )); then
    printf '$%d' $(( cents / 100 ))
  else
    printf '$%d.%02d' $(( cents / 100 )) $(( cents % 100 ))
  fi
}

# Format a reset timestamp (ms) for the rolling, weekly, or monthly window.
format_reset() {
  local resets_at="$1"
  local window="$2"
  local seconds=$(( resets_at / 1000 ))
  local ymd hm weekday month day

  read -r ymd hm weekday month day <<<"$(date -r "$seconds" "+%Y-%m-%d %H:%M %a %b %d")"

  case "$window" in
    rolling)
      if [ "$ymd" = "$(date "+%Y-%m-%d")" ]; then
        printf '%s' "$hm"
      else
        printf '%s %s' "$weekday" "$hm"
      fi
      ;;
    weekly)
      printf '%s %s' "$weekday" "$hm"
      ;;
    monthly)
      printf '%s %s' "$month" "$day"
      ;;
  esac
}

# Build one Go allowance line, with cost when the Go status request succeeded.
format_limit_line() {
  local label="$1"
  local pct="$2"
  local limited="$3"
  local resets_at="$4"
  local window="$5"
  local used_mc="$6"
  local limit_mc="$7"
  local line="${label} · ${pct}%"

  if [ -n "$used_mc" ] && [ -n "$limit_mc" ]; then
    line="$line · $(format_usd "$used_mc") / $(format_usd "$limit_mc")"
  fi
  if [ "$limited" = "true" ]; then
    line="$line · limited"
  fi
  if [ -n "$resets_at" ]; then
    line="$line · resets $(format_reset "$resets_at" "$window")"
  fi
  printf '%s' "$line"
}

# Local token stats from OpenCode's session database.
read -r TODAY_SESSIONS TODAY_TOKENS WEEK_SESSIONS WEEK_TOKENS <<<"$(
  sqlite3 "$DB" -separator ' ' "
    SELECT
      COALESCE(SUM(CASE WHEN date(time_created / 1000, 'unixepoch', 'localtime') = date('now', 'localtime') THEN 1 ELSE 0 END), 0),
      COALESCE(SUM(CASE WHEN date(time_created / 1000, 'unixepoch', 'localtime') = date('now', 'localtime') THEN tokens_input + tokens_output + tokens_reasoning ELSE 0 END), 0),
      COALESCE(SUM(CASE WHEN date(time_created / 1000, 'unixepoch', 'localtime') >= date('now', 'localtime', '-6 days') THEN 1 ELSE 0 END), 0),
      COALESCE(SUM(CASE WHEN date(time_created / 1000, 'unixepoch', 'localtime') >= date('now', 'localtime', '-6 days') THEN tokens_input + tokens_output + tokens_reasoning ELSE 0 END), 0)
    FROM session_v2;
  " 2>/dev/null
)"

TODAY_SESSIONS="${TODAY_SESSIONS:-0}"
TODAY_TOKENS="${TODAY_TOKENS:-0}"
WEEK_SESSIONS="${WEEK_SESSIONS:-0}"
WEEK_TOKENS="${WEEK_TOKENS:-0}"

# OpenCode Go allowance percentages and reset times.
GO_AVAILABLE="false"
USAGE_URL=""
MAX_PCT=""
ANY_LIMITED="false"
ROLL_PCT="?"
ROLL_LIMITED="false"
ROLL_RESET=""
WEEK_PCT="?"
WEEK_LIMITED="false"
WEEK_RESET=""
MONTH_PCT="?"
MONTH_LIMITED="false"
MONTH_RESET=""

USAGE_JSON="$(opencode api get /api/experimental/usage/limits 2>/dev/null)"
if [ -n "$USAGE_JSON" ]; then
  USAGE_PARSED="$(jq -r '
    (.data // {}) as $data |
    ($data.go // {}) as $go |
    [
      ($go | length > 0),
      ($data.workspace.usageURL // ""),
      ([$go.rolling.percent, $go.weekly.percent, $go.monthly.percent] | map(select(. != null)) | max // ""),
      ([$go.rolling.limited, $go.weekly.limited, $go.monthly.limited] | any // false),
      ($go.rolling.percent // "?"),
      ($go.rolling.limited // false),
      ($go.rolling.resetsAt // ""),
      ($go.weekly.percent // "?"),
      ($go.weekly.limited // false),
      ($go.weekly.resetsAt // ""),
      ($go.monthly.percent // "?"),
      ($go.monthly.limited // false),
      ($go.monthly.resetsAt // "")
    ] | @tsv
  ' <<<"$USAGE_JSON" 2>/dev/null)"
  if [ -n "$USAGE_PARSED" ]; then
    IFS=$'\t' read -r \
      GO_AVAILABLE USAGE_URL MAX_PCT ANY_LIMITED \
      ROLL_PCT ROLL_LIMITED ROLL_RESET \
      WEEK_PCT WEEK_LIMITED WEEK_RESET \
      MONTH_PCT MONTH_LIMITED MONTH_RESET \
      <<<"$USAGE_PARSED"
  fi
fi

# OpenCode Go cost meters (used and limit, in microcents).
ROLL_USED=""
ROLL_LIMIT=""
WEEK_USED=""
WEEK_LIMIT=""
MONTH_USED=""
MONTH_LIMIT=""

AUTH_JSON="$(opencode auth export 2>/dev/null)"
TOKEN=""
ORG=""
if [ -n "$AUTH_JSON" ]; then
  AUTH_PARSED="$(jq -r '
    ([.[] | select(.integrationID == "opencode" and .active == true)][0].value // {}) as $credential |
    [($credential.access // ""), ($credential.metadata.orgID // "")] | @tsv
  ' <<<"$AUTH_JSON" 2>/dev/null)"
  if [ -n "$AUTH_PARSED" ]; then
    IFS=$'\t' read -r TOKEN ORG <<<"$AUTH_PARSED"
  fi
fi

GO_STATUS_JSON=""
if [ -n "$TOKEN" ] && [ -n "$ORG" ]; then
  GO_STATUS_JSON="$(printf 'header = "Authorization: Bearer %s"\nheader = "x-org-id: %s"\n' "$TOKEN" "$ORG" | curl -sS -m 10 -K - "https://opencode.ai/console/api/go/status" 2>/dev/null)"
fi

if [ -n "$GO_STATUS_JSON" ]; then
  COST_PARSED="$(jq -r '
    .access.meters as $meters |
    [
      ($meters.fiveHour.usedMicroCents // ""),
      ($meters.fiveHour.limitMicroCents // ""),
      ($meters.week.usedMicroCents // ""),
      ($meters.week.limitMicroCents // ""),
      ($meters.month.usedMicroCents // ""),
      ($meters.month.limitMicroCents // "")
    ] | @tsv
  ' <<<"$GO_STATUS_JSON" 2>/dev/null)"
  if [ -n "$COST_PARSED" ]; then
    IFS=$'\t' read -r \
      ROLL_USED ROLL_LIMIT \
      WEEK_USED WEEK_LIMIT \
      MONTH_USED MONTH_LIMIT \
      <<<"$COST_PARSED"
  fi
fi

# Menubar line shows the tightest Go window.
if [ -n "$MAX_PCT" ]; then
  MENUBAR="✦ ${MAX_PCT}%"
  if [ "$ANY_LIMITED" = "true" ]; then
    MENUBAR="$MENUBAR | color=red"
  elif [ "$MAX_PCT" -ge 80 ]; then
    MENUBAR="$MENUBAR | color=orange"
  fi
else
  MENUBAR="✦ ?"
fi

OUT=("$MENUBAR" "---")
OUT+=("Today · $(format_tokens "$TODAY_TOKENS") tok · $TODAY_SESSIONS sess")
OUT+=("Last 7 days · $(format_tokens "$WEEK_TOKENS") tok · $WEEK_SESSIONS sess")
OUT+=("---")

if [ "$GO_AVAILABLE" = "true" ]; then
  OUT+=("$(format_limit_line "Rolling 5h" "$ROLL_PCT" "$ROLL_LIMITED" "$ROLL_RESET" rolling "$ROLL_USED" "$ROLL_LIMIT")")
  OUT+=("$(format_limit_line "Weekly" "$WEEK_PCT" "$WEEK_LIMITED" "$WEEK_RESET" weekly "$WEEK_USED" "$WEEK_LIMIT")")
  OUT+=("$(format_limit_line "Monthly" "$MONTH_PCT" "$MONTH_LIMITED" "$MONTH_RESET" monthly "$MONTH_USED" "$MONTH_LIMIT")")
else
  OUT+=("Go usage unavailable")
fi

OUT+=("---")
if [ -n "$USAGE_URL" ]; then
  OUT+=("Console activity | href=$USAGE_URL")
fi
OUT+=("Refresh | refresh=true")

printf '%s\n' "${OUT[@]}"
