# Runtime orientation plugin

This folder holds the **Android native** source for `plugin.orientation`, which calls `Activity.setRequestedOrientation()` from Lua. **iOS is not implemented here** because it requires a separate Xcode static library.

**Files in this repo**

| Path | Role |
|------|------|
| `native_plugin_orientation/android/.../LuaLoader.java` | Android plugin entry (`plugin.orientation.LuaLoader`) |
| `native_plugin_orientation/android/build-plugin.ps1` | Local build helper for `plugin.orientation.jar` |
| `native_plugin_orientation/android/metadata.lua` | Android plugin metadata for packaging |
| `plugins/plugin.orientation.lua` | Simulator / no-JAR stub: `orientation.set()` is a no-op |
| `build.settings` (comment) | Example `plugins` entry (commented until JAR is wired) |

---

## Quick checklist (what you must do)

1. Install **Solar2D** and **Solar2D Native** so you have the Android project template at `Native/Project Template/App/android`.
2. Build the plugin JAR from this repo:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\native_plugin_orientation\android\build-plugin.ps1 `
     -Solar2DAndroidDir "C:\Path\To\Solar2D\Native\Project Template\App\android" `
     -CreateTgz
   ```

   This produces:

   - `native_plugin_orientation/android/build/plugin.orientation.jar`
   - `native_plugin_orientation/android/build/android.tgz` (optional self-hosted package)

3. Install the plugin into the local Solar2D plugin repository:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\native_plugin_orientation\install-local-plugin.ps1
   ```

   By default this installs to:

   `"%APPDATA%\Solar2DPlugins\com.testrotationauto\plugin.orientation\android\data.tgz"`

4. Install the plugin using **one** workflow Solar2D supports: project-local plugin layout, **`%APPDATA%\Solar2DPlugins\...`**, or a **self-hosted `.tgz`**. See [Self-Hosted Plugins](https://docs.coronalabs.com/native/hostedPlugin.html).
5. In your game’s **`build.settings`**, add:

   ```lua
   plugins = {
     ["plugin.orientation"] = { publisherId = "com.testrotationauto" },
   },
   ```

6. In Lua:

   ```lua
   local orientation = require("plugin.orientation")
   orientation.set("landscape")         -- fixed landscape (primary)
   orientation.set("landscapeSensor")   -- either landscape, follows sensor
   orientation.set("portrait")
   orientation.set("sensor")            -- full sensor
   orientation.set("user")              -- user / system default
   ```

7. Keep app **`orientation.supported`** in `build.settings` consistent with what you request at runtime.

**Simulator:** use the stub in `plugins/plugin.orientation.lua` or configure `supportedPlatforms` so builds do not expect a missing native binary. If `require` fails, check Solar2D docs for your Simulator plugin path.

**iOS:** requires a **`.a`** plugin in the Solar2D Native **iOS** template (Objective‑C/Swift), not this Java code.

---

## Detailed steps

### 1. Prerequisites

- [Solar2D](https://solar2d.com/)
- **Solar2D Native** (Native folder with **App** project template)
- **Android Studio** (Gradle) to compile the plugin JAR

### 2. Build the Android plugin JAR

Use the helper script in this repo:

```powershell
powershell -ExecutionPolicy Bypass -File .\native_plugin_orientation\android\build-plugin.ps1 `
  -Solar2DAndroidDir "C:\Path\To\Solar2D\Native\Project Template\App\android" `
  -CreateTgz
```

What the script does:

- finds all `.jar` files inside the Solar2D Native Android template;
- compiles `LuaLoader.java` against those libraries;
- builds `plugin.orientation.jar`;
- copies `metadata.lua`;
- optionally creates `android.tgz` for self-hosted plugin testing.

The class **`plugin.orientation.LuaLoader`** must match `require("plugin.orientation")`.

If you prefer Android Studio, you can also open the Native template project and build the `plugin` module there. Solar2D’s Android docs show the `plugin` module and an example `exportPluginJar` task.

### 3. Install into Solar2DPlugins for local testing

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\native_plugin_orientation\install-local-plugin.ps1
```

This copies `android.tgz` into:

`%APPDATA%\Solar2DPlugins\com.testrotationauto\plugin.orientation\android\data.tgz`

That location is checked before remote plugin sources, which makes it the simplest way to test the plugin locally.

### 4. Add the JAR to the game project

Choose one:

- **A.** Local plugins directory — mirror [marketplace / packaging](https://www.solar2dplugins.com/asset-packaging-guidelines) (`android/` + `metadata.lua` if required).
- **B.** Windows: `%APPDATA%\Solar2DPlugins\<publisherId>\plugin.orientation\android\data.tgz`
- **C.** Hosted URL in `supportedPlatforms` ([Self-Hosted Plugins](https://docs.coronalabs.com/native/hostedPlugin.html)).

### 5. `build.settings`

Enable the `plugins` table as in the checklist above.

### 6. Lua API

Mode strings are mapped in **`LuaLoader.mapMode()`** (Android `ActivityInfo` constants), including:  
`landscape`, `landscapeLeft` / `landscapeReverse`, `landscapeRight`, `landscapeSensor`, `portrait`, `portraitUpsideDown` / `portraitReverse`, `portraitSensor`, `sensor`, `fullSensor`, `user`, `unspecified`, etc.

### 7. Orientation policy

`orientation.default` and `orientation.supported` in **`build.settings`** should align with runtime locks; odd combinations can misbehave on some devices.

---

## AI / repo vs. you

| Task | Who |
|------|-----|
| Java `LuaLoader`, build script, Lua stub, this doc | In repo |
| Install Native, provide template path, device test | You |
| `publisherId`, `build.settings`, device testing | You |
| iOS `.a` plugin | Separate Xcode work |

---

## iOS note (not in this folder)

On iOS, runtime orientation is usually done by updating **supported interface orientations** on the root view controller and calling **`setNeedsUpdateOfSupportedInterfaceOrientations()`** (iOS 16+). Implement that in a **static library** from the Solar2D Native **iOS** plugin template.

---

## References

- [Solar2D Native — Plugins](https://docs.coronalabs.com/native/plugin/index.html)
- [Self-Hosted Plugins](https://docs.coronalabs.com/native/hostedPlugin.html)
- [Solar2D Native — Android](https://docs.coronalabs.com/native/android/index.html)
