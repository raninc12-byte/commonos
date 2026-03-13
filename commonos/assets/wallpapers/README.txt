Wallpapers live in `/usr/share/backgrounds/commonos/`.

- `slate-blue.svg` (default)
- `forest-green.svg`

These are simple, calm SVG gradients so the repo stays self-contained.

*** Add File: commonos/assets/wallpapers/slate-blue.svg
<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg xmlns="http://www.w3.org/2000/svg" width="3840" height="2160" viewBox="0 0 3840 2160">
  <defs>
    <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#1d2a44"/>
      <stop offset="0.55" stop-color="#334e7a"/>
      <stop offset="1" stop-color="#2a3a5c"/>
    </linearGradient>
    <filter id="grain" x="-10%" y="-10%" width="120%" height="120%">
      <feTurbulence type="fractalNoise" baseFrequency="0.8" numOctaves="2" stitchTiles="stitch" />
      <feColorMatrix type="matrix" values="
        1 0 0 0 0
        0 1 0 0 0
        0 0 1 0 0
        0 0 0 0.05 0"/>
    </filter>
  </defs>
  <rect x="0" y="0" width="3840" height="2160" fill="url(#g)"/>
  <rect x="0" y="0" width="3840" height="2160" filter="url(#grain)"/>
</svg>

