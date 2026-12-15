#!/bin/bash
#
# MBD Time Tracker -- permissions check. Read-only.
#
# Run it on the Mac where tracking is not working:
#
#     bash permissions-check.sh
#
# It changes nothing and needs no password. It never prints window titles, the
# files being worked on, or web addresses -- only how many recent samples had
# each of those filled in, and which apps were in front.
#
# It deliberately works out what is installed rather than assuming, because the
# build on a given Mac may not match the one this script shipped with.
#
# The report is saved to ~/mbd-tracker-check.txt and copied to the clipboard.

REPORT="$HOME/mbd-tracker-check.txt"
DATA_DIR="$HOME/Library/Application Support/MBDTimeTracker"
AGENTS_DIR="$HOME/Library/LaunchAgents"
PB="${PLISTBUDDY:-/usr/libexec/PlistBuddy}"

tidy() { sed "s|$HOME|~|g"; }
head1() { printf '\n== %s ==\n' "$*"; }
line() { printf '  %s\n' "$*" | tidy; }
have() { command -v "$1" >/dev/null 2>&1; }

# macOS will not let a background program read these folders without its own
# separate permission, and merely looking inside one from Terminal can raise a
# prompt -- so paths in them are reported, never opened.
protected_folder() {
  case "$1" in
    "$HOME/Documents/"*) echo "Documents" ;;
    "$HOME/Desktop/"*)   echo "Desktop" ;;
    "$HOME/Downloads/"*) echo "Downloads" ;;
    "$HOME/Library/Mobile Documents/"*|"$HOME/Library/CloudStorage/"*) echo "a cloud-synced folder" ;;
    /Volumes/*)          echo "an external or network drive" ;;
    *) echo "" ;;
  esac
}

modified() {
  if [ "$(uname -s)" = "Darwin" ]; then stat -f '%Sm' "$1" 2>/dev/null
  else stat -c '%y' "$1" 2>/dev/null | cut -c1-19; fi
}

PROBLEMS=()
GOOD=()
problem() { PROBLEMS+=("$*"); }
good() { GOOD+=("$*"); }

main() {
  printf 'MBD Time Tracker -- permissions check\n'
  printf '%s\n' "$(date)"
  if have sw_vers; then line "macOS $(sw_vers -productVersion 2>/dev/null) ($(uname -m))"; fi

  # ------------------------------------------------------------ agents --
  head1 "1. What starts at login"
  AGENT_PLISTS=()
  if [ -d "$AGENTS_DIR" ]; then
    while IFS= read -r name; do
      [ -n "$name" ] && AGENT_PLISTS+=("$AGENTS_DIR/$name")
    done < <(ls "$AGENTS_DIR" 2>/dev/null | grep -E '\.plist$' | grep -i -E 'timetracker|time-tracker|mbd|motionbydesign')
  fi

  OBSERVER_APP=""
  OBSERVER_PROG=""
  APPS=()
  if [ "${#AGENT_PLISTS[@]}" -eq 0 ]; then
    line "No tracker launch agents found in ~/Library/LaunchAgents."
    others="$(ls "$AGENTS_DIR" 2>/dev/null | grep -E '\.plist$' | grep -v '^com\.apple\.')"
    if [ -n "$others" ]; then
      line "What is there instead (names only):"
      printf '%s\n' "$others" | head -25 | sed 's/^/    /'
    fi
    maybe="$(ls "$HOME/Library/Application Support" 2>/dev/null | grep -i -E 'track|mbd|motion|clickup|dash')"
    if [ -n "$maybe" ]; then
      line "Folders in ~/Library/Application Support that might belong to it:"
      printf '%s\n' "$maybe" | head -10 | sed 's/^/    /'
    fi
    problem "Nothing is set to start the tracker at login. This build is not installed the way the original was -- say how it gets started (double-clicked app? Terminal command?)."
  fi

  for plist in "${AGENT_PLISTS[@]}"; do
    label="$("$PB" -c 'Print :Label' "$plist" 2>/dev/null)"
    [ -z "$label" ] && label="$(basename "$plist" .plist)"
    line "$label"

    i=0
    first=""
    while [ "$i" -lt 12 ]; do
      arg="$("$PB" -c "Print :ProgramArguments:$i" "$plist" 2>/dev/null)" || break
      [ -z "$arg" ] && break
      [ "$i" -eq 0 ] && first="$arg"
      case "$arg" in
        /*)
          where="$(protected_folder "$arg")"
          if [ -n "$where" ]; then
            line "    $arg   <-- inside $where"
            problem "\"$label\" runs from $where ($arg). macOS blocks background programs from that folder unless each one is separately allowed, which shows up as \"Operation not permitted\". The tracker has to run from ~/Library/Application Support instead."
          elif [ ! -e "$arg" ]; then
            line "    $arg   <-- MISSING"
            problem "\"$label\" points at $arg, which does not exist. The agent cannot start."
          else
            line "    $arg"
          fi
          ;;
        *) line "    $arg" ;;
      esac
      i=$((i + 1))
    done
    [ -z "$first" ] && first="$("$PB" -c 'Print :Program' "$plist" 2>/dev/null)"

    case "$first" in
      *.app/Contents/MacOS/*)
        app="${first%%/Contents/MacOS/*}"
        APPS+=("$app")
        OBSERVER_APP="$app"; OBSERVER_PROG="$first"
        ;;
      *BNObserver*|*bserver*) OBSERVER_PROG="$first"; [ -z "$OBSERVER_APP" ] && OBSERVER_APP="$first" ;;
    esac

    if have launchctl; then
      info="$(launchctl print "gui/$UID/$label" 2>&1)"
      if printf '%s' "$info" | grep -q -i 'could not find service'; then
        line "    launchd: NOT LOADED"
        problem "\"$label\" is installed but not loaded, so it is not running. If it was switched off under System Settings > General > Login Items > Allow in the Background, switch it back on; otherwise reinstall."
      else
        state="$(printf '%s\n' "$info" | awk -F'= ' '/^[[:space:]]*state = /{print $2; exit}')"
        pid="$(printf '%s\n' "$info" | awk -F'= ' '/^[[:space:]]*pid = /{print $2; exit}')"
        runs="$(printf '%s\n' "$info" | awk -F'= ' '/^[[:space:]]*runs = /{print $2; exit}')"
        lastexit="$(printf '%s\n' "$info" | awk -F'= ' '/last exit code = /{print $2; exit}')"
        line "    launchd: state=${state:-?} pid=${pid:-none} starts=${runs:-?} last exit=${lastexit:-?}"
        if [ "${state:-}" != "running" ]; then
          problem "\"$label\" is loaded but not running (state ${state:-unknown}, last exit ${lastexit:-unknown}). It is crashing or being refused at launch -- see the log lines in section 6."
        fi
      fi
      disabled="$(launchctl print-disabled "gui/$UID" 2>/dev/null | grep -F "\"$label\"")"
      case "$disabled" in
        *disabled*|*"=> true"*)
          line "    launchd: DISABLED for this user"
          problem "\"$label\" is disabled. Check System Settings > General > Login Items > Allow in the Background."
          ;;
      esac
    fi
  done

  # --------------------------------------------------------------- apps --
  head1 "2. The app that needs the permission"
  if [ -d "$DATA_DIR" ]; then
    while IFS= read -r found; do
      [ -z "$found" ] && continue
      seen=0
      for a in "${APPS[@]}"; do [ "$a" = "$found" ] && seen=1; done
      [ "$seen" -eq 0 ] && APPS+=("$found")
    done < <(find "$DATA_DIR" -maxdepth 4 -name '*.app' -type d 2>/dev/null)
  fi

  ADHOC=0
  if [ "${#APPS[@]}" -eq 0 ]; then
    line "No .app found under ~/Library/Application Support/MBDTimeTracker."
    [ -n "$OBSERVER_PROG" ] && line "The observer is a bare program: $OBSERVER_PROG"
  fi
  for app in "${APPS[@]}"; do
    if [ -n "$(protected_folder "$app")" ]; then
      line "$app  (not inspected: protected folder)"
      continue
    fi
    if [ "$app" = "$OBSERVER_APP" ]; then line "$app   <-- the one launchd starts"; else line "$app   (present, but NOT what launchd starts)"; fi
    [ -d "$app" ] || { line "    missing"; continue; }
    line "    built:       $(modified "$app/Contents/Info.plist")"
    bid="$("$PB" -c 'Print :CFBundleIdentifier' "$app/Contents/Info.plist" 2>/dev/null)"
    line "    bundle id:   ${bid:-unknown}"
    if have codesign; then
      sig="$(codesign -dv --verbose=4 "$app" 2>&1)"
      printf '%s\n' "$sig" | grep -E '^(Identifier|Signature|Authority|TeamIdentifier|CDHash)=' | sed 's/^/      /' | tidy
      printf '%s\n' "$sig" | grep -q 'not signed' && line "    NOT SIGNED AT ALL"
      req="$(codesign -d -r- "$app" 2>&1 | grep -i 'designated')"
      [ -n "$req" ] && line "    $req"
      if codesign --verify --strict "$app" >/dev/null 2>&1; then
        line "    signature:   intact"
      else
        line "    signature:   BROKEN ($(codesign --verify --strict "$app" 2>&1 | head -1))"
        [ "$app" = "$OBSERVER_APP" ] && problem "The observer app's signature is broken, so macOS will not honour any permission given to it. It needs rebuilding (reinstall)."
      fi
      if printf '%s\n' "$sig" | grep -q 'Signature=adhoc'; then
        [ "$app" = "$OBSERVER_APP" ] && ADHOC=1
      fi
    fi
    if have xattr && xattr -p com.apple.quarantine "$app" >/dev/null 2>&1; then
      line "    quarantine:  SET (downloaded and never cleared)"
      [ "$app" = "$OBSERVER_APP" ] && problem "The observer app is still quarantined, so macOS may refuse to run it in the background."
    fi
  done
  if [ "$ADHOC" -eq 1 ]; then
    line ""
    line "This app has no stable signing identity (ad-hoc). macOS ties a permission"
    line "to this exact build, so a permission granted BEFORE the \"built\" time"
    line "above belongs to an older copy and is ignored, even though the switch in"
    line "System Settings still shows as on."
  fi

  # ---------------------------------------------------------- processes --
  head1 "3. What is running right now"
  running="$(ps -axo pid=,etime=,rss=,command= 2>/dev/null \
    | grep -i -E 'MBD Time Tracker|/applet|BNObserver|MBDTimeTracker|timetracker|time-tracker' \
    | grep -v -E 'grep|permissions-check')"
  if [ -n "$running" ]; then
    printf '%s\n' "$running" | cut -c1-230 | sed 's/^/  /' | tidy
    line "(columns: process id, how long it has been up, memory in KB, command)"
  else
    line "Nothing from the tracker is running."
    problem "No tracker process is running at all."
  fi

  # -------------------------------------------------------------- spool --
  head1 "4. What the observer is actually capturing"
  SPOOL="$DATA_DIR/observer.ndjson"
  if [ ! -f "$SPOOL" ]; then
    newest="$(ls -t "$DATA_DIR"/*.ndjson 2>/dev/null | head -1)"
    [ -n "$newest" ] && SPOOL="$newest"
  fi
  if [ ! -f "$SPOOL" ]; then
    line "No activity file found in ~/Library/Application Support/MBDTimeTracker."
    problem "The observer has never written any activity. Either it has never started, or this build keeps its data somewhere else."
  else
    line "file:          $SPOOL"
    line "last written:  $(modified "$SPOOL")"
    FRESH=0
    if [ -n "$(find "$SPOOL" -mmin -3 2>/dev/null)" ]; then FRESH=1; fi
    recent="$(tail -n 120 "$SPOOL" 2>/dev/null)"
    cnt() { printf '%s\n' "$recent" | grep -c -E -- "$1"; }
    total="$(cnt '"ts"[[:space:]]*:')"
    errors="$(cnt '^[[:space:]]*\{[[:space:]]*"error"')"
    unknown="$(cnt '"app"[[:space:]]*:[[:space:]]*"unknown"')"
    locked="$(cnt '"locked"[[:space:]]*:[[:space:]]*true')"
    titled="$(cnt '"title"[[:space:]]*:[[:space:]]*"')"
    pathed="$(cnt '"documentPath"[[:space:]]*:[[:space:]]*"')"
    urled="$(cnt '"url"[[:space:]]*:[[:space:]]*"')"
    awake=$((total - locked))
    named=$((awake - unknown)); [ "$named" -lt 0 ] && named=0

    if [ "$total" -eq 0 ]; then
      line "The last 120 lines are not in the format this check understands."
      line "fields seen:   $(printf '%s\n' "$recent" | tail -1 | grep -o '"[A-Za-z_]*"[[:space:]]*:' | tr -d '": ' | tr '\n' ' ')"
      problem "The activity file is in a different format from the original build, so this check cannot judge the permissions from it. Send this report anyway."
    else
      line "last $total samples (about $((total * 5 / 60)) minutes at the usual rate):"
      line "    screen locked:            $locked"
      line "    app not identified:       $unknown"
      line "    app identified:           $named"
      line "    ...with a window title:   $titled"
      line "    ...with a file path:      $pathed"
      line "    ...with a web address:    $urled"
      line "    error lines:              $errors"
      line "apps in front (name only):"
      printf '%s\n' "$recent" | sed -n -E 's/.*"app"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' \
        | sort | uniq -c | sort -rn | head -10 | sed 's/^/    /'
      if [ "$errors" -gt 0 ]; then
        line "distinct errors:"
        printf '%s\n' "$recent" | sed -n -E 's/^[[:space:]]*\{[[:space:]]*"error"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' \
          | cut -c1-160 | sort | uniq -c | sort -rn | head -5 | sed 's/^/    /'
      fi

      if [ "$FRESH" -eq 0 ]; then
        problem "The observer is not writing: the activity file was last touched $(modified "$SPOOL"). The numbers above are old and say nothing about the permissions as they are now."
      elif [ "$awake" -lt 6 ]; then
        line "(The screen was locked for nearly all of these, so they cannot show whether the permission works. Use the Mac for a minute and run this again.)"
      elif [ $((unknown * 10)) -ge $((awake * 8)) ]; then
        problem "AUTOMATION is the missing permission. The observer cannot even ask which app is in front, which means macOS is refusing its requests to \"System Events\". Fix: System Settings > Privacy & Security > Automation > the tracker app > switch on System Events. If the tracker is not listed there, it was never asked -- remove and re-add it under Accessibility, restart it, and click Allow when prompted."
      elif [ "$titled" -eq 0 ] && [ "$pathed" -eq 0 ]; then
        if [ -n "$OBSERVER_APP" ]; then target="$OBSERVER_APP"; else target="the observer shown in section 1"; fi
        problem "ACCESSIBILITY is not taking effect. The observer sees which app is in front but gets no window titles or file paths. Fix: System Settings > Privacy & Security > Accessibility > select every tracker entry and remove it with the minus button (switching it off and on is not enough) > press plus and add exactly this: $target > then restart the observer."
      else
        good "Accessibility is working: $titled of the last $named identified samples carried a window title, $pathed a file path."
      fi
    fi
  fi

  # ------------------------------------------------------------- daemon --
  head1 "5. The review page"
  if have curl; then
    code="$(curl -s -m 4 -o /dev/null -w '%{http_code}' http://127.0.0.1:7878/ 2>/dev/null)"
    if [ "$code" = "200" ]; then
      line "http://127.0.0.1:7878/ answers."
      good "The review page is up."
    else
      line "http://127.0.0.1:7878/ does not answer (code ${code:-none})."
      if have lsof; then
        listeners="$(lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null | grep -i -E '^node|^bun|^deno' | awk '{print $1, $9}' | sort -u)"
        [ -n "$listeners" ] && { line "but these are listening:"; printf '%s\n' "$listeners" | sed 's/^/    /'; }
      fi
      problem "The review page is not answering on port 7878. The background service is not running, or this build uses a different address."
    fi
  fi

  # --------------------------------------------------------------- logs --
  head1 "6. Permission errors in the logs"
  anylog=0
  for log in "$HOME"/Library/Logs/*mbd*time*.log "$HOME"/Library/Logs/*timetracker*.log "$DATA_DIR"/*.log; do
    [ -f "$log" ] || continue
    hits="$(grep -i -E 'not permitted|permission denied|not allowed|not authori[sz]ed|assistive|EPERM|EACCES|-1743|-1719|-25211|-10004|operation not' "$log" 2>/dev/null | tail -n 6 | cut -c1-220)"
    if [ -n "$hits" ]; then
      anylog=1
      line "$log"
      printf '%s\n' "$hits" | sed 's/^/    /' | tidy
    fi
  done
  [ "$anylog" -eq 0 ] && line "None found."

  # ------------------------------------------------------------ verdict --
  head1 "RESULT"
  if [ "${#PROBLEMS[@]}" -eq 0 ]; then
    line "No problem found by this check."
  else
    n=1
    for p in "${PROBLEMS[@]}"; do
      printf '\n'
      printf '  %d. %s\n' "$n" "$p" | tidy | fold -s -w 92 | sed '2,$s/^/     /'
      n=$((n + 1))
    done
  fi
  if [ "${#GOOD[@]}" -gt 0 ]; then
    printf '\n'
    for g in "${GOOD[@]}"; do line "OK: $g"; done
  fi
  if [ "$ADHOC" -eq 1 ]; then
    printf '\n'
    line "Note: because the app is ad-hoc signed, the Accessibility and Automation"
    line "permissions will need granting again after every reinstall or update."
  fi
  if [ -n "$OBSERVER_PROG" ]; then
    printf '\n'
    line "To restart the observer after changing a permission:"
    for plist in "${AGENT_PLISTS[@]}"; do
      case "$(basename "$plist")" in *bserver*) line "    launchctl kickstart -k gui/$UID/$(basename "$plist" .plist)" ;; esac
    done
  fi
  printf '\n'
}

main 2>&1 | tee "$REPORT"

if command -v pbcopy >/dev/null 2>&1; then
  pbcopy < "$REPORT" && printf 'Copied to the clipboard -- paste it into the chat.\n'
fi
printf 'Saved to %s\n' "$REPORT" | sed "s|$HOME|~|g"
