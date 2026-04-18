# Design System Document: The Tactile Playground

## 1. Overview & Creative North Star
This design system is built upon the Creative North Star of **"The Tactile Playground."** Unlike generic mobile games that rely on flat grids and harsh outlines, this system treats the UI as a physical, energetic space where elements possess weight, depth, and a sense of "bounce." 

We move beyond standard gaming aesthetics by blending **High-End Editorial** layouts with a vibrant, playful soul. We achieve this through "The Pulse": a rhythmic use of asymmetrical card placements, overlapping typography, and a rejection of traditional borders in favor of tonal depth. The goal is to make the Turkish language—with its unique character widths and agglutinative structure—feel heroized rather than squeezed.

## 2. Colors & Atmospheric Depth
The palette transitions from the grounded warmth of the earth to the electric energy of a Turkish sunset. We utilize the Material 3 tonal approach but push it into a custom, premium territory.

*   **Primary (Energetic Orange):** Used for the "Core Loop" actions. `primary_container` (#ff8a00) is your hero for success states and primary CTAs.
*   **Secondary (Deep Purple):** Used for "The Deep Logic"—backgrounds, game board containers, and secondary navigation.
*   **The "No-Line" Rule:** Under no circumstances shall a 1px solid border be used to separate sections. Boundaries are defined by transitions between `surface` (#fff5ed) and `surface_container_low` (#ffeedf). 
*   **Surface Hierarchy & Nesting:** Treat the interface as stacked sheets of fine, colored vellum. 
    *   **Level 1 (Base):** `surface`
    *   **Level 2 (Sectioning):** `surface_container_low`
    *   **Level 3 (Interactive Cards):** `surface_container_highest` (#ffd5ac)
*   **The "Glass & Gradient" Rule:** Floating modals or HUD elements must use Glassmorphism. Apply a backdrop blur (20px-32px) to `surface_container` at 80% opacity. For CTAs, use a subtle linear gradient from `primary_fixed` to `primary` to create a "convex" tactile feel.

## 3. Typography: The Rounded Editorial
We use **Plus Jakarta Sans** for its friendly yet sophisticated geometric construction. It provides the "Rounded" vibe requested without losing the premium editorial edge.

*   **Display (The Celebration):** `display-lg` (3.5rem) is reserved for "TEBRİKLER" or "MÜKEMMEL" moments. Use tight tracking (-2%) to make the letters feel like a cohesive unit.
*   **Headlines (The Context):** `headline-md` (1.75rem) defines the game mode or screen title. 
*   **Title (The Action):** `title-lg` (1.375rem) is used for card titles like "Günün Kelimesi" (Word of the Day).
*   **Body (The Information):** `body-md` (0.875rem) handles all descriptions. Ensure a generous line height (1.5) to maintain accessibility for Turkish vowel marks (dots on 'i', 'ü', 'ö').

## 4. Elevation & Depth: Tonal Layering
In this design system, shadows are "light," not "dark." We avoid the "dirty" look of grey shadows.

*   **The Layering Principle:** Instead of a shadow, place a `surface_container_highest` tile on top of a `surface_container_low` background to create natural lift.
*   **Ambient Shadows:** For floating action buttons or active letter tiles, use a shadow with a 24px blur, 8px Y-offset, and 6% opacity using the `secondary` (#6b1ef3) or `primary` (#8d4a00) tint. This mimics light passing through a colored object.
*   **The "Ghost Border" Fallback:** If a tile needs more definition against a similar background, use a 1.5px stroke of `outline_variant` at **15% opacity**. It should be felt, not seen.
*   **Glassmorphism:** Use `surface_bright` with a 0.7 Alpha and a heavy background blur for the pause menu. This keeps the player immersed in the "Game Board" even when the game is stopped.

## 5. Components

### The Game Board & Letter Tiles
*   **Tile:** `surface_container_highest` base with `xl` (3rem) rounded corners.
*   **Active State:** Transitions to `primary_container` with a high-glow ambient shadow.
*   **Grid:** Avoid rigid lines. Use 12px of vertical and horizontal white space (gap) to define the grid, allowing the `surface_dim` background to peek through as the "gutter."

### Buttons (Tactile Pills)
*   **Primary:** `primary_container` (#ff8a00) with `on_primary_container` (#442100) text. Shape: `full` (9999px).
*   **Interaction:** On press, the button should scale down to 0.96 and the shadow should vanish, simulating a physical press.
*   **Secondary:** `secondary_container` with `on_secondary_container` text. Use for "İpucu" (Hint) or "Karıştır" (Shuffle).

### Score & Progress Cards
*   **Layout:** Use `surface_container_low` as the card base. 
*   **No Dividers:** Separate "Puan" (Score) and "Sıralama" (Rank) using a vertical white space of 24px.
*   **Visual Soul:** Add a subtle watermark of a letter or the game icon in the corner of the card using `surface_variant` at 20% opacity.

### Input Fields (Turkish Search/Entry)
*   **Base:** `surface_container_lowest` (pure white) to contrast against the creamy `surface` background.
*   **State:** When focused, use a `primary` glow rather than a hard border.

## 6. Do’s and Don’ts

### Do:
*   **Do** embrace the Turkish "İ" and "Ş"—ensure the `headline` line-heights do not clip these characters.
*   **Do** use asymmetrical layouts for level selection screens to create a "pathway" feel.
*   **Do** use `secondary_fixed_dim` for "inactive" but discovered words in the list to maintain a sense of mystery.

### Don’t:
*   **Don't** use 100% black (#000000) for anything. Even the darkest text should be `on_surface` (#462800).
*   **Don't** use sharp corners. Everything in this system must have at least a `sm` (0.5rem) radius to stay "friendly."
*   **Don't** use standard "drop shadows." If it doesn't look like a soft, colored glow, it doesn't belong in this design system.