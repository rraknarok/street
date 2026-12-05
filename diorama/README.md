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
| `Picture` and `Frame` | The outer SubViewport renders the full 6192 × 4128 canvas. The TextureRect fits the entire frame proportionally to the window. |
| `Frame/Backdrop` | Optional image behind the core and any additions. |
| `Frame/CoreFrame/Stage` | The original street renders in a 1440 × 900 SubViewport. In the outer frame, `Frame/Stage/Core` presents it at native size. |
| Core `Sky`, `Street` and `Buildings` | Skyline, pavement and 15 facades. `Buildings` holds the editable `StreetFacadeSpec` layout resources. |
| Core `Routes` and `Depth` | Three closed Path2D curves and Y-sorted groups for furniture, pedestrians and future vehicles. The original turnaround points remain outside the visible core. |
| Core `Overlay` and `Finish` | Optional event art, adjustable print grain and edge shading, confined to the original street. |
| `Frame/Expansion` | Empty Y-sorted container for new content anywhere on the larger canvas. |
| `Frame/Stage/Events` | Event scenes positioned relative to the original street, with room to extend into the margins. |

## Use the expanded canvas

The canvas origin is its top-left corner. The core starts at `(2376, 2152)` and occupies `2376 ≤ x < 3816` and `2152 ≤ y < 3052`. There are 2376 pixels of empty space on each side, with 2152 above and 1076 below. The margins are transparent and appear dark in the standalone project.

Place new buildings, props, pedestrians and their Path2D routes under `Frame/Expansion`, using canvas coordinates. For example, `(1188, 2602)` is in the left margin and `(5004, 2602)` is in the right margin. The core’s actors and routes still use their original local coordinates inside `Frame/CoreFrame`.

To add your own building background, import the image, select `Frame/Backdrop` and assign its **Texture** in the Inspector. The image starts at the canvas origin at its native size. Use a 6192 × 4128 image to cover the canvas, or adjust the backdrop node’s position and scale to place smaller artwork. The opaque original street is drawn over the backdrop.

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

Instance `street/actors/pedestrian.tscn` under `Frame/CoreFrame/Stage/Depth/Pedestrians` for the original street or under `Frame/Expansion` for the margins. Set **Route** to a Path2D in the same viewport, adjust **Initial Progress** to stagger arrivals and set **Speed** in pixels per second. New routes should repeat their starting point at the end so the walker can wrap smoothly.

The actor owns path movement and its role identifier. The `Appearance` child handles procedural body parts or sprites. To add a role such as `journalist`, assign that role to the actor and add an entry of the same name in **Actor Looks**. Use a looping `walk` animation and optionally an `idle` animation. Keep frame sizes consistent with the feet centered at the bottom and the sprite facing right. The appearance scales frames to about 37 stage pixels before the instance’s own scale, flips them with travel direction and adjusts playback to walking speed.

## Connect future world state and events

Use `diorama.bind_state(shared_state)` to attach a shared `StreetDioramaState`. Its `changed` signal currently updates one value, `walking_rate`. A rate of zero pauses pedestrian movement, and a rate of one restores normal speed. The default resource belongs to each diorama instance. A future world controller can hold the shared state and decide when to update it or inject an event.

Call `diorama.add_event(event_scene, Vector2(879, 687))` after the diorama is ready to place a PackedScene at the crossing. The API uses core-relative coordinates, so subtract `Vector2(2376, 2152)` from a canvas position to place an event in a margin. Use a Node2D root to receive the position before the event starts. The call returns the instance for handling its lifetime, and `event_added` informs listeners after the scene enters the tree.
