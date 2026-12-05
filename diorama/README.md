# Calle del Mirador

A Godot 4 street diorama with 15 storefronts, 26 pedestrians and three closed walking routes. Late-afternoon light, a single crossing and two sidewalks establish the stage for future events.

## Run the scene

Import `diorama/project.godot` in the Godot project manager and press **F6** with `street/diorama.tscn` open. **F5** runs the same scene in this standalone project. The following commands run it from the repository root.

```sh
godot --headless --path diorama --editor --import
godot --path diorama res://street/diorama.tscn
```

Use **Run Scene** to see the assembled street and moving actors. The art is drawn when the scene starts. Godot 4.7.2 with the Compatibility renderer was used for validation.

To embed the diorama in another Godot project, copy the `street/` directory to `res://street/` and instance `res://street/diorama.tscn` under a Control that fills the intended display area. Open the host project normally and choose its main scene there.

## Scene structure

| Layer | Responsibility |
| --- | --- |
| `Picture` and `Frame` | A 1440 × 900 SubViewport renders the entire stage. The TextureRect scales the image proportionally, so the stage keeps the same world bounds at any window size. Positions below are in stage pixels. |
| `Stage/Sky` | Static sky, hills and distant skyline. |
| `Stage/Street` and `Stage/Buildings` | Pavement, curbs, markings and 15 facade instances. The `Buildings` node holds the editable `StreetFacadeSpec` resources for layout, silhouettes and storefronts. |
| `Stage/Routes` | Three closed Path2D curves. Sidewalk routes turn around beyond the frame. The crossing route links both sidewalks. |
| `Stage/Depth` | Y-sorted groups for furniture, pedestrians and future vehicles. Place an entity’s origin at its contact with the ground. |
| `Stage/Events` | Event scene container and optional art overlay. |
| `Stage/Finish` | Adjustable print grain and edge shading. |

## Change the visual theme

Duplicate `street/themes/mirador.tres` or create a `StreetDioramaTheme` resource. Assign it to **Visual Theme** on the scene root. During play, call `diorama.apply_visual_theme(theme_resource)` to swap sets. Empty slots retain the illustrated defaults. Set **Print Finish** to zero to remove the grain and shading.

Import external art as regular Godot textures or SpriteFrames. The following paths are suggested as the asset library grows. Each entry point accepts imported resources from anywhere in the project.

| Art | Suggested folder under `street/assets/` | Slot and alignment |
| --- | --- | --- |
| Building facades | `facades/` | Set `facade_skins[skin_key]`, using the key from a facade spec such as `books` or `theatre`. Each texture fills the facade width and height plus 38 pixels above the wall for the roof. Align the bottom to sidewalk level. A spec’s **Facade Texture** overrides the theme. |
| Windows, doors and signs | `facades/`, `props/` | Set **Window**, **Display Window**, **Door** and **Sign** for shared replacement art. The sign texture occupies the entire sign plate, including any lettering you supply. Use full facade textures for individual signs and trim. |
| Road, sidewalks and sky | `pavement/`, `backgrounds/` | **Asphalt** and **Sidewalk** tile in their respective areas. Curbs and traffic markings draw over them. **Skyline** fills the top 1440 × 610 pixels. |
| Furniture and street props | `props/` | Theme slots cover lamps, benches, trees and bicycles. Any prop can use its own **Custom Texture**, including newspaper boxes and chalkboards. Use transparent margins to align the feet or wheels near the bottom of the image. |
| Character sprites | `characters/` | Map actor roles to SpriteFrames in **Actor Looks**, or assign **Custom Look** on one pedestrian instance. |
| Event art and effects | `events/` | **Event Overlay** places a texture at stage origin at its native size. For animated or local effects, use a Node2D event scene. |

## Extend the pedestrians

Instance `street/actors/pedestrian.tscn` under `Stage/Depth/Pedestrians`. Set **Route** to a Path2D, adjust **Initial Progress** to stagger arrivals and set **Speed** in stage pixels per second. New routes should repeat their starting point at the end so the walker can wrap smoothly.

The actor owns path movement and its role identifier. The `Appearance` child handles procedural body parts or sprites. To add a role such as `journalist`, assign that role to the actor and add an entry of the same name in **Actor Looks**. Use a looping `walk` animation and optionally an `idle` animation. Keep frame sizes consistent with the feet centered at the bottom and the sprite facing right. The appearance scales frames to about 37 stage pixels before the instance’s own scale, flips them with travel direction and adjusts playback to walking speed.

## Connect future world state and events

Use `diorama.bind_state(shared_state)` to attach a shared `StreetDioramaState`. Its `changed` signal currently updates one value, `walking_rate`. A rate of zero pauses pedestrian movement, and a rate of one restores normal speed. The default resource belongs to each diorama instance. A future world controller can hold the shared state and decide when to update it or inject an event.

Call `diorama.add_event(event_scene, Vector2(879, 687))` after the diorama is ready to place a PackedScene at the crossing. Use a Node2D root to receive the stage position before the event starts. The call returns the instance for handling its lifetime, and `event_added` informs listeners after the scene enters the tree. Event content that needs to pass in front of and behind pedestrians can place its ground-level entities in `Stage/Depth` and keep its presentation in `Stage/Events`.


## Expanded canvas (1920 × 1200)

The diorama's SubViewport and logical project viewport are now **1920 × 1200** (still 16:10). The original **1440 × 900** street composition is **not scaled or rebuilt**: it is centered by setting `Frame/Stage.position` to `(240, 150)`. This creates **240 px of free space on each side and 150 px above and below** the original scene.

- `Frame/ExpansionBackground` provides a plain neutral color in the unused areas. It is deliberately blank so new buildings, pedestrians, signs and photos can be added later.
- `Frame/PhotoBackdrop` is an optional, initially empty `TextureRect` covering the **entire 1920 × 1200** canvas. Drop a photo texture into its **Texture** field in the Inspector. It displays *behind* the existing illustration, which still covers the original central region. You can change its **Stretch Mode** to adjust how the photo fits.
- Existing `Stage/Sky`, `Stage/Street`, `Stage/Buildings`, `Stage/Routes`, `Stage/Depth`, `Stage/Events` and `Stage/Finish` all keep their original **local coordinates** and behaviors. Existing street textures and character appearances still use the same theme resource.
- To add objects in the new side space, put them under the relevant `Stage` layer and use local X positions **-240…0** (left) or **1440…1680** (right). The new top and bottom bands use local Y **-150…0** and **900…1050**. The complete visible `Stage` local bounds are `(-240, -150)` to `(1680, 1050)`.
- The original walking routes are unchanged, so existing pedestrians do **not** automatically enter the new blank areas. Add or extend `Path2D` routes when you're ready to populate the expansion.
- The optional photo layer is deliberately independent from the existing illustrated skyline theme. To replace the *central* skyline itself, keep using `StreetDioramaTheme.skyline` as before.

The runtime window override remains at **1152 × 720**, so the enlarged logical image scales to fit a normal desktop window without changing its aspect ratio.
