# Don't Fall Bro — development plan

## Goal and direction

Build an original two-player tandem-bike obstacle game in Craftland, inspired by the shared-control challenge of Try To Drive. Use custom Blender art and a distinctive rooftop-to-sky construction course. Prioritize responsive cooperation, readable obstacles, satisfying movement, and quick recovery after mistakes.

The user has authorized planning and implementation. Routine implementation decisions do not require renewed approval. Preserve existing working content and integrate through the official project workflow.

## Current status

- Planning: complete; implementation milestones and acceptance criteria below.
- Blender executable located at `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`.
- Official FC workflow, game-mode skill, and asset-check skill reviewed.
- Editor assets, existing scene architecture, and runtime capabilities have not been inspected: Craftland MCP tools are unavailable in this active session.
- Setup diagnosis: `craftland-ai-kit/setup.ps1` configures Kiro and Antigravity, but not Codex.
- Added `craftland-studio` to Codex using the URL from the editor-generated `.vscode/mcp.json`. The prior user configuration was backed up. Verified that the entry is enabled and its URL matches the editor configuration.
- Connection configuration is verified; live editor connectivity and tool availability are not yet verified. Reload the host MCP connection before asset work.
- No game assets or FC scripts have been changed; no build or playtest has run.

## 0. Inspect the project and prove engine capabilities

1. Connect to Craftland MCP and read `instructions://index` before any other editor resource or tool.
2. Inspect existing scenes, scripts, registered resources, controls, and project settings through the required workflows. Record a baseline build and preserve working gameplay.
3. Verify supported model and animation import formats, scale/axis conventions, materials, skeleton requirements, collision configuration, and practical asset limits.
4. Verify player seating/attachment, custom animation playback, input ownership, vehicle movement, ground detection, camera control, and multiplayer synchronization using actual MCP schemas and FC headers.
5. Build a minimal import/animation probe through the supported editor pipeline before authoring production art. Establish which Blender export settings survive import.

Exit criteria: documented evidence for the usable bike, rider, and multiplayer approach; a successful baseline build and minimal import test. Do not claim full feature support based only on Blender previews.

If a critical feature is unsupported, record the limitation and a concrete alternative for user review before changing the promised experience. In particular, do not silently substitute static riders for animated players.

## 1. Playable cooperative prototype

Scope: one pair of players, one bike, a start platform, a straight, a slope, two turns, a narrow bridge, one checkpoint, a fall zone, and a finish.

- Player A: throttle and brake. Player B: left/right steering.
- Teach each role with short prompts and clearly labelled controls.
- Prefer stable arcade movement with tunable acceleration, braking, speed-dependent steering, slope response, and controlled recovery. Select the implementation only after capability verification.
- Maintain one authoritative bike state using the engine's supported networking mechanism; validate role ownership and reject stale/unauthorized input.
- Clear held inputs on disconnect, role changes, reset, and round end.
- Use an explicit session flow: waiting, ready/countdown, riding, recovering, finished.
- Reset both riders and the bike together to the last valid checkpoint. Restore pose, velocity, camera, and inputs consistently.
- Keep authoritative collision and movement separate from cosmetic wheel/pedal/rider motion where the engine permits.

Exit criteria: two real clients can complete the course; steering and throttle belong to the correct players; both clients agree on bike position, checkpoint, recovery, and finish. Repeated falls and reconnects do not duplicate bikes, strand riders, or retain inputs.

## 2. Blender bike and animation

Art direction: a stylized sport tandem with a teal frame, orange highlights, dark tires, visible mechanical parts, and a strong silhouette. Keep the riding surface and obstacles visually readable on a phone.

Authoring targets, subject to the import probe:

- Separate wheel, front steering assembly, crank/pedal, and frame transforms with correct pivots.
- Two clearly positioned rider seats and hand/foot contact targets.
- Clean object naming, applied scale, consistent export orientation, efficient UVs, restrained material count, and collision geometry suited to gameplay.
- Use a rider skeleton compatible with verified Craftland requirements; validate retargeting before producing the full animation set.
- Animation set: seated idle, pedalling, coasting, steering/leaning, braking, and landing reaction. Add mounting and falling only after core states work.
- Drive wheel spin from travel speed and pedalling from the selected movement model. Preserve loop continuity and prevent obvious hand/foot sliding.
- Verify whether runtime IK is supported. If not, author baked contact poses within the verified animation pipeline.
- Keep source `.blend` files and export instructions reproducible. Import, register, and attach all game assets through Craftland Studio. Confirm the permitted authoring-to-editor path before creating assets.

Exit criteria: the imported bike matches the intended scale and materials; steering and wheel pivots work; both riders remain aligned throughout motion; animation transitions work on both clients. A Blender render alone is not completion.

## 3. Course and visual identity

Build one polished route with three escalating sections:

1. Rooftop workshop: generous platforms, a gentle ramp, and wide turns teach coordination.
2. Construction climb: scaffold bridges, containers, crane structures, and tighter corners introduce timing and braking.
3. Sky crossing: exposed paths and a final combined challenge lead to a clear finish platform.

Use a modular Blender kit: platform pieces, ramps, bridge segments, supports, guardrails, warning markers, and landmark props. Give hazards distinct silhouettes and visible approach space. Keep decoration outside collision-critical paths.

Introduce one mechanic at a time. Place checkpoints before major difficulty increases. Moving obstacles require a successful multiplayer collision/synchronization test before inclusion.

Exit criteria: both players can identify the route, anticipate hazards, and recover quickly; the camera reveals the next decision; decoration does not hide platform edges or cause unexpected collisions.

## 4. Presentation and tuning

- Camera: readable follow framing, stable motion, and tested behavior on slopes, corners, falls, and reset.
- HUD: role label, minimal control prompts, checkpoint feedback, run time, and restart/finish flow.
- Feedback: visible braking/landing cues and concise checkpoint/finish effects. Add sound only after the playable core is verified.
- Tune momentum and steering with actual two-player runs. Avoid high-speed twitchiness and unpredictable loss of control.
- Establish measured frame-time, memory, geometry, material, and texture budgets on a representative target device. Set numerical budgets from those measurements and verified engine limits.
- Inspect the full route for unnecessary colliders, excessive materials, overdraw, and distant detail that can be simplified.

Exit criteria: the chosen target devices meet the agreed performance target across the full route; controls and text fit their displays; presentation remains readable during the hardest section.

## 5. Validation and delivery

Required gameplay checks:

- Two-player join, role assignment, countdown, and completion.
- Simultaneous throttle/steering, braking on slopes, and release of held inputs.
- Falls, inverted/stuck bike recovery, repeated checkpoint resets, and duplicate trigger entry.
- Disconnect/rejoin during riding and recovery; finishing or leaving during a pending reset.
- Multiple full restart cycles without leftover entities, timers, or event subscriptions.
- Both clients observe consistent movement, animation, checkpoint state, and finish results.
- Camera and HUD usability on target screen sizes; performance through every course section.

Engineering requirements:

- Verify APIs, signatures, imports, and generated symbols through `fc-symbol-lookup`.
- Register supported assets through editor registration tools and use generated `ERes*` symbols.
- Keep generated libraries read-only and preserve existing architecture.
- Run full `fccompile.exe -i Assets -agent <actual-model-id> -session <stable-session-id>` after FC edits, following `fc-lint-fix`.
- After editor changes, run MCP `game-build` and `game-console-get-logs`; verify persisted scene state and attachments.
- Record compiler path, exit status, build results, playtest evidence, and unresolved limitations.

Delivery: playable Craftland project, permitted Blender sources and exports, asset/import notes, control instructions, tuning notes, and a validation report. Publishing is a separate step unless explicitly requested.

## Immediate next action

Reload the configured Craftland MCP connection in the host. Confirm that its tools are available, read `instructions://index`, and begin milestone 0. Do not start production modeling or promise custom rider integration until the import and animation probes pass.
