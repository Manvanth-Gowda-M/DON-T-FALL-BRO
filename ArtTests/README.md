# Skyline and tandem import tests

These are external Blender studies for milestone 0 of DEVELOPMENT_PLAN.md.
Opening main.gproj alone will still show the original scene.

1. Open Skyline.blend in Blender and use Home to frame the course. In material preview, follow +Y from the first gate. Units are metres. Gates at Y 0, 192, 384 and 576 mark the start, two intended checkpoints and finish. Each district gains 20 m. Test the 6 m, 4 m and 3.1 m bridge widths with a chase camera before committing collision geometry.
2. Open Tandem.blend separately. Use material preview and play frames 1–30 at 30 fps. Frame 31 duplicates frame 1. The two dummy riders demonstrate contact motion. Two wheel revolutions per cycle correspond to 4.78 m of travel. The clip uses object transforms. It does not animate Free Fire avatars.
3. In Craftland Studio open main.gproj and check the supported model formats and animation requirements. If GLB is supported, test Tandem.glb first in a disposable scene. Check the 2.1 m axle spacing and verify that the clip moves both wheels and all legs together. If skeletal clips are required, retarget before proceeding. Check scene size and mesh limits before trying Skyline.glb. Keep decorative objects out of collision and test simplified deck colliders. Use Studio for all imports and registration.
4. Next implement the first gate to bridge in Studio with split throttle/brake and steering, shared respawn and server-controlled motion. Verify two clients before extending to the other districts. No controls, physics, checkpoints or networking are active in these files.

Rebuild from the repository root with Blender 4.3.2. The first command overwrites both Blender files and both GLBs. Run in background only.

    blender -b --factory-startup --python-exit-code 1 -P ArtTests/build.py
    blender -b --factory-startup --python-exit-code 1 -P ArtTests/check.py

The second command reimports the GLBs into Blender and checks seams, grade, minimum width, endpoint elevation, motion and loop closure. Studio compatibility remains untested.
