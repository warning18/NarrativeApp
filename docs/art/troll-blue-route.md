# New troll: the best route for ONE strong front (from PixelLab's documentation, nothing bought)
All prices are the tools' own documented prices; the submit receipt's `cost:` and `candidates:` lines decide. A call is charged even if cancelled.

| route | call | price | candidates | note |
|---|---|---|---|---|
| **1. FIRST CHOICE** | create_image_pro, 64x64, style image = our Naga south (style_copy outline, detail, shading; NOT color_palette, so the skin stays blue), reference_images = my silhouette (proportions) | **10** | **16** | best quality; the drawing fills most of the canvas (about 60 px tall), the same pixel size as the others |
| 2 | create_image_pro, 48x72 portrait (same style and references) | 10 | 16 | a taller figure (about 68 px) for the small head and long hair |
| 3 | create_image_pro, 96x96 or 128x128 | 10 | 4 | figure 85-120 px tall: see the limit below |
| 4 | create_image_pro_from_style, style = the Naga only, 64 px | 10 | 16 | no silhouette, no labels: less control |
| 5 | create_image_pro_flash, 64-96 px, style_image = the Naga | 5 (6 above 96) | 1 | cheap single tries |
| 6 | create_character_pro_flash, 64x64 | 6 | 1 image + 8 views | image and all 8 views in one call |
Pixflux (what I used) is the cheap img2img tool and its quality is below Pro's. After a front is chosen, the 8 views cost 1 more (v3 + reference, 64x64), as for the Naga and the first troll.

## First choice in detail: route 1, then the views
Total for a good front and its 8 views: 10 + 1 = 11 generations, 16 tries at the front in one call. If none of the 16 is good, a second call with a changed prompt or the 48x72 canvas is another 10.
Style image: naga_south.png (finished). Reference: troll_blue2/silhouette_ref.png (a flat, rough body made by me: wide sloping shoulders, a small head set low, dreadlocks, tusks), label "body proportions only; ignore its flat colours".
Prompt: front-facing full-body pixel art sprite of a tall old troll, muted slate blue skin, deep-set calm pale eyes, a long hooked nose hanging down to the upper lip only, two thick ivory tusks curving outward and up from the lower jaw past the cheeks, thick charcoal dreadlocks tied back and falling on the shoulders, massive sloping shoulders, bold black tribal tattoos on the shoulders and brow, bare muscular chest with a dark leather strap, belt and plain brown trousers, empty hands, no weapon, realistic proportions, small head about one fifth of the height.

## The size limit beside the others
Pro draws the figure to fill the canvas. Our figures are 43 (human), 47 (goblin), 56 (Naga) pixels tall at 1 pixel = 1 pixel. A 64 canvas gives a troll about 60 px tall at the same pixel size. A 96 or 128 canvas gives 85-120 px: shown at 54 it is a x0.45-0.63 shrink, which makes his pixels smaller than everyone else's (a finer, different look) and is not clean unless the scale is exactly 1/2 (a 108 px figure). Unless UX-3 can show him larger than 56, stay at 64 (or 48x72): his quality will come from Pro's model and 16 tries, not from more pixels.
