class Kumi < Formula
  desc "Headless host and CLI to control computer AI coding agents from your phone"
  homepage "https://kumi.agency"
  on_macos do
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.7/kumi-2026.12.7-macos-arm64.tar.gz"
      sha256 "26bb537db24c658126241cb77a8dd8301032084bcd5283d21c26631ba6c050ff"
    end
    on_intel do
      odie "Only Apple silicon Macs are supported"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.7/kumi-2026.12.7-linux-x86_64.tar.gz"
      sha256 "bbefcbdb540b607ed0b5831341fe6fb65517a85a8909bf26f7d9a220c08f7bd1"
    end
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.7/kumi-2026.12.7-linux-aarch64.tar.gz"
      sha256 "5bdcc2f083dea389ec0d369c7bc8a0440e4a39066794d1a019ff0a1fbad07665"
    end
  end

  def install
    bin.install "kumi"
    if OS.mac?
      (bin/"kumi-uninstall").write <<~'KUMI_UNINSTALL'
        #!/bin/sh
        # Remove all local Kumi host and macOS app state so a reinstall starts clean.
        set -u

        usage() {
          echo "Usage: kumi-uninstall [--yes] [--remove-app] [--gui] [--wait-pid <pid>]" >&2
        }

        escape_applescript() {
          printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
        }

        show_gui_ok_dialog() {
          dialog_title="$1"
          dialog_body="$2"
          dialog_icon="$3"
          esc_title="$(escape_applescript "$dialog_title")"
          esc_body="$(escape_applescript "$dialog_body")"
          osascript -e "display dialog \"$esc_body\" with title \"$esc_title\" buttons {\"OK\"} default button \"OK\" with icon $dialog_icon" >/dev/null 2>&1 || true
        }

        has_caskroom() {
          caskrooms="${KUMI_UNINSTALL_CASKROOMS:-/opt/homebrew/Caskroom/kumi-app:/usr/local/Caskroom/kumi-app}"
          remaining_casks="$caskrooms"
          while [ -n "$remaining_casks" ]; do
            case "$remaining_casks" in
              *:*)
                cask_dir="${remaining_casks%%:*}"
                remaining_casks="${remaining_casks#*:}"
                ;;
              *)
                cask_dir="$remaining_casks"
                remaining_casks=""
                ;;
            esac
            [ -n "$cask_dir" ] || continue
            if [ -e "$cask_dir" ]; then
              return 0
            fi
          done
          return 1
        }

        yes=0
        remove_app=0
        gui=0
        wait_pid=""
        while [ "$#" -gt 0 ]; do
          case "$1" in
            --yes)
              yes=1
              ;;
            --remove-app)
              remove_app=1
              ;;
            --gui)
              gui=1
              ;;
            --wait-pid)
              if [ "$#" -lt 2 ]; then
                usage
                exit 2
              fi
              case "$2" in
                ''|*[!0-9]*)
                  usage
                  exit 2
                  ;;
              esac
              wait_pid="$2"
              shift
              ;;
            *)
              usage
              exit 2
              ;;
          esac
          shift
        done

        if [ "$(uname -s)" != "Darwin" ]; then
          echo "Error: kumi-uninstall only supports macOS." >&2
          exit 2
        fi

        uid="$(id -u)"
        if [ "$uid" -eq 0 ]; then
          echo "Error: do not run kumi-uninstall as root." >&2
          exit 2
        fi

        home="${HOME:-}"
        case "$home" in
          ""|/)
            echo "Error: HOME must be set to a non-root absolute path." >&2
            exit 2
            ;;
          /*) ;;
          *)
            echo "Error: HOME must be an absolute path (got: $home)." >&2
            exit 2
            ;;
        esac

        while :; do
          case "$home" in
            /)
              echo "Error: HOME must not be /." >&2
              exit 2
              ;;
            */)
              home="${home%/}"
              ;;
            *)
              break
              ;;
          esac
        done

        if [ -n "$wait_pid" ] && [ "$wait_pid" -gt 0 ]; then
          wait_secs="${KUMI_UNINSTALL_WAIT_SECONDS:-20}"
          max_ticks="$(awk -v s="$wait_secs" 'BEGIN { t = int((s * 5) + 0.5); if (t < 0) t = 0; printf "%d", t }')"
          tick=0
          while kill -0 "$wait_pid" 2>/dev/null; do
            if [ "$tick" -ge "$max_ticks" ]; then
              echo "Error: Kumi (pid $wait_pid) did not quit within ${wait_secs}s; nothing was removed." >&2
              if [ "$gui" -eq 1 ]; then
                show_gui_ok_dialog "Uninstall Kumi" "Kumi didn't quit, so nothing was removed. Quit Kumi and try again." "stop"
              fi
              exit 2
            fi
            sleep 0.2
            tick=$((tick + 1))
          done
        fi

        if [ "$yes" -eq 0 ]; then
          if [ "$gui" -eq 1 ]; then
            confirm_body="Kumi has quit. Do you want to remove Kumi completely?

        This stops Kumi's background service, deletes its Keychain items, settings and local data, and moves Kumi.app and your ~/.kumi workspace to the Trash. Paired phones will need to pair again after you reinstall."
            esc_confirm="$(escape_applescript "$confirm_body")"
            reply="$(osascript -e "button returned of (display dialog \"$esc_confirm\" with title \"Uninstall Kumi\" buttons {\"Cancel\", \"Uninstall\"} default button \"Cancel\" cancel button \"Cancel\" with icon caution)" 2>/dev/null)" || reply=""
            if [ "$reply" != "Uninstall" ]; then
              open -b agency.kumi.mac >/dev/null 2>&1 || true
              echo "Aborted."
              exit 1
            fi
          else
            if [ ! -t 0 ]; then
              echo "Error: stdin is not a terminal; re-run with --yes to confirm." >&2
              exit 2
            fi
          cat <<EOF
        This will remove all local Kumi data and services for $home:
          - Quit Kumi.app (agency.kumi.mac)
          - Stop LaunchAgents: agency.kumi.app, agency.kumi
          - Remove $home/Library/LaunchAgents/agency.kumi.plist
          - Delete Keychain items for services: agency.kumi, agency.kumi.host
          - Delete defaults domain: agency.kumi.mac
          - Remove $home/Library/Application Support/kumi
          - Remove $home/Library/Logs/kumi
          - Remove $home/Library/Caches/agency.kumi.mac
          - Remove $home/Library/HTTPStorages/agency.kumi.mac
          - Remove $home/Library/Saved Application State/agency.kumi.mac.savedState
          - Remove $home/Library/Preferences/agency.kumi.mac.plist
          - Move $home/.kumi (database, config, logs, workspaces) to Trash (via $home/kumi-workspace-<timestamp>)
        EOF
          if [ "$remove_app" -eq 1 ]; then
            echo "  - Move Kumi.app to Trash (from ${KUMI_UNINSTALL_APPS:-/Applications/Kumi.app, $home/Applications/Kumi.app})"
          fi
          printf 'Continue? [y/N] '
          if ! IFS= read -r reply; then
            echo "Aborted."
            exit 1
          fi
          case "$reply" in
            [yY]|[yY][eE][sS]) ;;
              *)
                echo "Aborted."
                exit 1
                ;;
            esac
          fi
        fi

        failures=""
        failure_count=0
        keychain_failed=0

        record_failure() {
          msg="$1"
          echo "Failed: $msg" >&2
          failure_count=$((failure_count + 1))
          if [ -z "$failures" ]; then
            failures="  - $msg"
          else
            failures="$failures
          - $msg"
          fi
        }

        remove_path() {
          target="$1"
          if [ -e "$target" ] || [ -L "$target" ]; then
            if rm_err="$(rm -rf -- "$target" 2>&1)"; then
              echo "Removed $target"
            elif [ -n "$rm_err" ]; then
              record_failure "remove $target: $rm_err"
            else
              record_failure "remove $target"
            fi
          fi
        }

        app_running="$(osascript -e 'application id "agency.kumi.mac" is running' 2>/dev/null)" || app_running=""
        if [ "$app_running" = "true" ]; then
          osascript -e 'tell application id "agency.kumi.mac" to quit' >/dev/null 2>&1 || true
          echo "Stopped Kumi.app (agency.kumi.mac)"
        fi

        for label in agency.kumi.app agency.kumi; do
          svc_target="gui/$uid/$label"
          if launchctl print "$svc_target" >/dev/null 2>&1; then
            if bootout_err="$(launchctl bootout "$svc_target" 2>&1)"; then
              echo "Stopped LaunchAgent $label"
            elif [ -n "$bootout_err" ]; then
              record_failure "launchctl bootout $svc_target: $bootout_err"
            else
              record_failure "launchctl bootout $svc_target"
            fi
          fi
        done

        # The keeper (and the agents it holds) outlives the host: stop it after the host, only if the
        # lock file's pid really is `kumi keeper serve`.
        keeper_lock="$home/.kumi/run/keeper.lock"
        if [ -f "$keeper_lock" ]; then
          keeper_pid="$(head -n 1 "$keeper_lock" 2>/dev/null | tr -d '[:space:]')"
          case "$keeper_pid" in
            ''|*[!0-9]*) keeper_pid="" ;;
          esac
          if [ -n "$keeper_pid" ] && [ "$keeper_pid" -gt 1 ]; then
            keeper_cmd="$(ps -p "$keeper_pid" -o command= 2>/dev/null)" || keeper_cmd=""
            case "$keeper_cmd" in
              *kumi*"keeper serve"*)
                kill -TERM "$keeper_pid" 2>/dev/null || true
                ticks=0
                while kill -0 "$keeper_pid" 2>/dev/null && [ "$ticks" -lt 25 ]; do
                  sleep 0.2
                  ticks=$((ticks + 1))
                done
                if kill -0 "$keeper_pid" 2>/dev/null; then
                  kill -KILL "$keeper_pid" 2>/dev/null || true
                  echo "Killed keeper (pid $keeper_pid)"
                else
                  echo "Stopped keeper (pid $keeper_pid)"
                fi
                ;;
              *)
                echo "Skipped keeper.lock: pid $keeper_pid is not kumi keeper serve"
                ;;
            esac
          fi
        fi

        remove_path "$home/Library/LaunchAgents/agency.kumi.plist"

        for svc in agency.kumi agency.kumi.host; do
          count=0
          svc_failed=0
          while [ "$count" -lt 200 ]; do
            rc=0
            if [ -n "${KUMI_UNINSTALL_KEYCHAIN:-}" ]; then
              sec_out="$(security delete-generic-password -s "$svc" "$KUMI_UNINSTALL_KEYCHAIN" 2>&1)" || rc=$?
            else
              sec_out="$(security delete-generic-password -s "$svc" 2>&1)" || rc=$?
            fi
            if [ "$rc" -eq 0 ]; then
              count=$((count + 1))
            elif [ "$rc" -eq 44 ]; then
              break
            else
              svc_failed=1
              keychain_failed=1
              if [ -n "$sec_out" ]; then
                record_failure "delete Keychain items for $svc (exit $rc): $sec_out"
              else
                record_failure "delete Keychain items for $svc (exit $rc)"
              fi
              break
            fi
          done
          if [ "$svc_failed" -eq 0 ] && [ "$count" -ge 200 ]; then
            keychain_failed=1
            record_failure "delete Keychain items for $svc (stopped after 200 deletions)"
          elif [ "$svc_failed" -eq 0 ]; then
            echo "Deleted $count Keychain items for $svc"
          fi
        done

        if defaults delete agency.kumi.mac >/dev/null 2>&1; then
          echo "Removed defaults domain agency.kumi.mac"
        fi

        remove_path "$home/Library/Application Support/kumi"
        remove_path "$home/Library/Logs/kumi"
        remove_path "$home/Library/Caches/agency.kumi.mac"
        remove_path "$home/Library/HTTPStorages/agency.kumi.mac"
        remove_path "$home/Library/Saved Application State/agency.kumi.mac.savedState"
        remove_path "$home/Library/Preferences/agency.kumi.mac.plist"

        ws="$home/.kumi"
        if [ -e "$ws" ] || [ -L "$ws" ]; then
          ts="$(date +%Y%m%d%H%M%S)"
          base="$home/kumi-workspace-$ts"
          dest="$base"
          if [ -e "$dest" ] || [ -L "$dest" ]; then
            n=2
            while [ -e "$base-$n" ] || [ -L "$base-$n" ]; do
              n=$((n + 1))
            done
            dest="$base-$n"
          fi
          if mv_err="$(mv -- "$ws" "$dest" 2>&1)"; then
            if trash_err="$(trash -s "$dest" 2>&1)"; then
              echo "Moved $ws to Trash (you can recover workspace files from Trash)"
            elif [ -n "$trash_err" ]; then
              record_failure "move $dest to Trash (folder remains at $dest): $trash_err"
            else
              record_failure "move $dest to Trash (folder remains at $dest)"
            fi
          elif [ -n "$mv_err" ]; then
            record_failure "move $ws to $dest: $mv_err"
          else
            record_failure "move $ws to $dest"
          fi
        fi

        if [ "$remove_app" -eq 1 ]; then
          app_candidates="${KUMI_UNINSTALL_APPS:-/Applications/Kumi.app:$home/Applications/Kumi.app}"
          found_any_app=0
          remaining="$app_candidates"
          while [ -n "$remaining" ]; do
            case "$remaining" in
              *:*)
                app_path="${remaining%%:*}"
                remaining="${remaining#*:}"
                ;;
              *)
                app_path="$remaining"
                remaining=""
                ;;
            esac
            [ -n "$app_path" ] || continue
            if [ -e "$app_path" ] || [ -L "$app_path" ]; then
              found_any_app=1
              plist_path="$app_path/Contents/Info.plist"
              bundle_id="$(plutil -extract CFBundleIdentifier raw -o - "$plist_path" 2>/dev/null)" || bundle_id=""
              if [ "$bundle_id" = "agency.kumi.mac" ]; then
                if trash_err="$(trash -s "$app_path" 2>&1)"; then
                  echo "Moved $app_path to the Trash"
                elif [ -n "$trash_err" ]; then
                  record_failure "move $app_path to Trash (please drag it to the Trash manually): $trash_err"
                else
                  record_failure "move $app_path to Trash (please drag it to the Trash manually)"
                fi
              else
                echo "Skipped $app_path: not Kumi" >&2
              fi
            fi
          done
          if [ "$found_any_app" -eq 0 ]; then
            echo "Kumi.app not found in /Applications or ~/Applications"
          fi
        fi

        if [ "$failure_count" -gt 0 ]; then
          printf '\nUninstall completed with %s failure(s):\n%s\n' "$failure_count" "$failures" >&2
          if [ "$keychain_failed" -eq 1 ]; then
            hint_msg="Hint: unlock the login Keychain and re-run this script."
          else
            hint_msg="Hint: resolve the errors above and re-run this script."
          fi
          echo "$hint_msg" >&2
          if [ "$gui" -eq 1 ]; then
            result_body="Kumi was removed, but some items could not be cleaned up:
        $failures

        $hint_msg"
            if has_caskroom; then
              result_body="$result_body

        Kumi was installed with Homebrew. To finish, run this in Terminal: brew uninstall --cask kumi-app"
            fi
            show_gui_ok_dialog "Uninstall Incomplete" "$result_body" "caution"
          fi
          exit 1
        fi

        echo "Kumi local data cleanup complete."
        if [ "$gui" -eq 1 ]; then
          result_body="Kumi has been removed. You can recover the ~/.kumi workspace and Kumi.app from the Trash until you empty it."
          if has_caskroom; then
            result_body="$result_body

        Kumi was installed with Homebrew. To finish, run this in Terminal: brew uninstall --cask kumi-app"
          fi
          show_gui_ok_dialog "Kumi Removed" "$result_body" "note"
        fi
        exit 0
      KUMI_UNINSTALL
      chmod 0755, bin/"kumi-uninstall"
    end
  end

  def caveats
    <<~EOS
      Run kumi service install, then kumi agent set and kumi pair.
      On macOS, to remove all local Kumi data and Keychain items, run kumi-uninstall before brew uninstall kumi.
      On Linux, run kumi service uninstall before uninstalling.
      On a headless Mac, the service requires a desktop login (automatic login is supported).
    EOS
  end

  test do
    system bin/"kumi", "--version"
  end
end
