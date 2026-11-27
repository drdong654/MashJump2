# Mash — Web build for Vercel

This folder contains the complete static Godot Web export. Keep all `index.*` files together.

For a Git based Vercel project, set **Root Directory** to `vercel-web`, **Framework Preset** to `Other`, and leave **Build Command** empty. The `vercel.json` in this folder sets the output directory to the folder itself.

For a local CLI deployment later, run `vercel` from this folder. No deployment has been performed here.

To refresh the bundle after game changes, export the Godot `Web` preset to `dist/web/index.html`, then copy all `dist/web/index.*` files into this folder. Export with Godot 4.7.2 templates.
