// The Flutter web binding is pinned to GL JS 6.4.1. At this version the
// lazily loaded RTL text adapter enables Arabic map labels.
import { setRTLTextPlugin } from 'https://unpkg.com/maplibre-gl@6.4.1/dist/maplibre-gl.mjs';
export * from 'https://unpkg.com/maplibre-gl@6.4.1/dist/maplibre-gl.mjs';

setRTLTextPlugin(
  'https://unpkg.com/@mapbox/mapbox-gl-rtl-text@0.3.0/dist/mapbox-gl-rtl-text.js',
  true,
).catch((error) => console.warn('Map label shaping could not be enabled.', error));
