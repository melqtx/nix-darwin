{ self, ... }:

{
  flake.darwinModules.hammerspoon = { config, lib, ... }: {
    imports = [
      self.darwinModules.homebrew
      self.darwinModules.home-manager
    ];
    homebrew.casks = lib.lists.singleton "hammerspoon";
    home-manager.users.${config.system.primaryUser}.imports =
      lib.lists.singleton self.homeModules.hammerspoon;
  };

  flake.homeModules.hammerspoon =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.hm.dag) entryAfter;
      inherit (lib.lists) singleton;
      inherit (lib.meta) getExe';
      inherit (lib.strings) escapeShellArg toJSON;

      statsPath = "${config.home.homeDirectory}/.local/state/input-stats.json";
      hammerspoonConfig = pkgs.writeText "hammerspoon-init.lua" /* lua */ ''
        -- Keep the CLI message port available so Home Manager can reload a
        -- changed configuration instead of leaving the old bindings active.
        require("hs.ipc")

        -- Input tracking and global shortcuts need Hammerspoon at login.
        hs.autoLaunch(true)

        local statsPath = ${toJSON statsPath}
        local flushEverySeconds = 30
        local mouseSampleSeconds = 0.2

        -- BSD mkdir has no --parents longform, only -p
        local function ensureParent(path)
          local parent = path:match("(.+)/[^/]+$")
          if parent and not hs.fs.attributes(parent) then
            hs.execute("/bin/mkdir -p '" .. parent .. "'")
          end
        end

        local function now()
          return os.date("!%Y-%m-%dT%H:%M:%SZ")
        end

        local function defaultStats()
          return {
            schema_version = 1,
            started_at = now(),
            updated_at = now(),
            totals = {
              key_presses = 0,
              left_clicks = 0,
              right_clicks = 0,
              middle_clicks = 0,
              other_clicks = 0,
              total_clicks = 0,
              scroll_events = 0,
              scroll_vertical = 0,
              scroll_horizontal = 0,
              drag_events = 0,
              drag_distance_px = 0,
              mouse_move_events = 0,
              mouse_distance_px = 0,
            },
          }
        end

        local stats = defaultStats()
        if hs.fs.attributes(statsPath) then
          stats = assert(hs.json.read(statsPath), "Cannot read input stats; leaving existing data untouched")
        end
        stats.totals = stats.totals or defaultStats().totals

        local dirty = false
        local lastMousePoint = hs.mouse.absolutePosition()
        local lastDragPoint = nil

        local function markDirty()
          dirty = true
        end

        local function flush()
          if not dirty then
            return
          end

          stats.updated_at = now()
          ensureParent(statsPath)
          hs.json.write(stats, statsPath, true, true)
          dirty = false
        end

        dirty = true
        flush()
        inputStatsFlushTimer = hs.timer.doEvery(flushEverySeconds, function()
          if inputStatsTap and not inputStatsTap:isEnabled() then
            inputStatsTap:start()
          end
          flush()
        end)

        inputStatsMouseTimer = hs.timer.doEvery(mouseSampleSeconds, function()
          local point = hs.mouse.absolutePosition()
          local dx = point.x - lastMousePoint.x
          local dy = point.y - lastMousePoint.y
          if dx ~= 0 or dy ~= 0 then
            local totals = stats.totals
            totals.mouse_move_events = totals.mouse_move_events + 1
            totals.mouse_distance_px = totals.mouse_distance_px + math.sqrt(dx * dx + dy * dy)
            lastMousePoint = point
            markDirty()
          end
        end)

        local eventTypes = hs.eventtap.event.types
        inputStatsTap = hs.eventtap.new({
          eventTypes.keyDown,
          eventTypes.leftMouseDown,
          eventTypes.rightMouseDown,
          eventTypes.otherMouseDown,
          eventTypes.scrollWheel,
          eventTypes.leftMouseDragged,
          eventTypes.rightMouseDragged,
          eventTypes.otherMouseDragged,
        }, function(event)
          local eventType = event:getType()
          local totals = stats.totals

          if eventType == eventTypes.keyDown then
            totals.key_presses = totals.key_presses + 1
          elseif eventType == eventTypes.leftMouseDown then
            totals.left_clicks = totals.left_clicks + 1
            totals.total_clicks = totals.total_clicks + 1
            lastDragPoint = hs.mouse.absolutePosition()
          elseif eventType == eventTypes.rightMouseDown then
            totals.right_clicks = totals.right_clicks + 1
            totals.total_clicks = totals.total_clicks + 1
            lastDragPoint = hs.mouse.absolutePosition()
          elseif eventType == eventTypes.otherMouseDown then
            local button = event:getProperty(hs.eventtap.event.properties.mouseEventButtonNumber)
            if button == 2 then
              totals.middle_clicks = totals.middle_clicks + 1
            else
              totals.other_clicks = totals.other_clicks + 1
            end
            totals.total_clicks = totals.total_clicks + 1
            lastDragPoint = hs.mouse.absolutePosition()
          elseif eventType == eventTypes.scrollWheel then
            totals.scroll_events = totals.scroll_events + 1
            totals.scroll_vertical = totals.scroll_vertical + math.abs(event:getProperty(hs.eventtap.event.properties.scrollWheelEventDeltaAxis1) or 0)
            totals.scroll_horizontal = totals.scroll_horizontal + math.abs(event:getProperty(hs.eventtap.event.properties.scrollWheelEventDeltaAxis2) or 0)
          else
            local point = hs.mouse.absolutePosition()
            local previousPoint = lastDragPoint or point
            local dx = point.x - previousPoint.x
            local dy = point.y - previousPoint.y
            totals.drag_events = totals.drag_events + 1
            totals.drag_distance_px = totals.drag_distance_px + math.sqrt(dx * dx + dy * dy)
            lastDragPoint = point
            lastMousePoint = point
          end

          markDirty()
          return false
        end)

        inputStatsTap:start()
        hs.shutdownCallback = flush

        -- publish stats to melqtx.com: cmd+alt+ctrl+S on demand, plus a
        -- daily auto-publish. Scheduled runs stay silent unless something
        -- actually happened (push or failure).
        local publishStatsScript = ${toJSON "${config.home.homeDirectory}/Documents/code/github/1337/bin/update-input-stats"}
        local function publishStats(interactive)
          flush()
          if interactive then
            hs.notify.new({ title = "input stats", informativeText = "publishing..." }):send()
          end
          hs.task.new("/bin/zsh", function(exitCode, stdOut, stdErr)
            local text
            if exitCode == 0 then
              text = stdOut:gsub("%s+$", "")
              if not interactive and text:find("no change") then
                return
              end
            else
              text = "failed: " .. stdErr:gsub("%s+$", "")
            end
            hs.notify.new({ title = "input stats", informativeText = text }):send()
          end, { "-lc", publishStatsScript }):start()
        end

        hs.hotkey.bind({ "cmd", "alt", "ctrl" }, "S", function()
          publishStats(true)
        end)

        publishStatsTimer = hs.timer.doAt("21:00", "1d", function()
          publishStats(false)
        end)

        -- Global terminal shortcut for Rex's native window.
        hs.hotkey.bind({ "ctrl" }, "`", function()
          local rex = hs.application.get("com.superlogical.rex")
          if rex and rex:isFrontmost() then
            rex:hide()
          else
            hs.application.launchOrFocusByBundleID("com.superlogical.rex")
          end
        end)
      '';
    in
    {
      # Hammerspoon starts as a login item and may launch before the separate
      # Nix store volume is ready. Keep init.lua on the home volume instead of
      # exposing the usual Home Manager symlink into /nix/store.
      home.activation.installHammerspoonConfig = entryAfter (singleton "linkGeneration") /* bash */ ''
        configDir=${escapeShellArg "${config.home.homeDirectory}/.hammerspoon"}
        configFile="$configDir/init.lua"

        if [[ -L "$configFile" ]] || ! /usr/bin/cmp -s "${hammerspoonConfig}" "$configFile"; then
          if [[ -v DRY_RUN ]]; then
            echo "Would install and reload Hammerspoon configuration at $configFile"
          else
            (
              /usr/bin/install -d -m 0755 "$configDir"
              stagingFile=$(/usr/bin/mktemp "$configDir/.init.lua.home-manager.XXXXXX")
              trap '/bin/rm -f "$stagingFile"' EXIT
              /usr/bin/install -m 0644 "${hammerspoonConfig}" "$stagingFile"
              /bin/mv -f "$stagingFile" "$configFile"
            )

            # Bound IPC reload time so an unresponsive app cannot block a switch.
            hsCli=/Applications/Hammerspoon.app/Contents/Frameworks/hs/hs
            if /usr/bin/pgrep -q Hammerspoon; then
              if [[ ! -x "$hsCli" ]] || ! ${getExe' pkgs.coreutils "timeout"} 3 \
                "$hsCli" -c 'hs.reload()' >/dev/null 2>&1; then
                /usr/bin/killall Hammerspoon 2>/dev/null || true
                for _ in {1..20}; do
                  /usr/bin/pgrep -q Hammerspoon || break
                  /bin/sleep 0.1
                done
                /usr/bin/open -gj -a Hammerspoon
              fi
            elif [ -d /Applications/Hammerspoon.app ]; then
              /usr/bin/open -gj -a Hammerspoon
            fi
          fi
        fi
      '';
    };
}
