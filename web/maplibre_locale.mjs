// The Flutter web binding is pinned to GL JS 6.4.1. At this version the
// lazily loaded RTL text adapter enables Arabic map labels.
import { AttributionControl as MapLibreAttribution, setRTLTextPlugin } from 'https://unpkg.com/maplibre-gl@6.4.1/dist/maplibre-gl.mjs';
export * from 'https://unpkg.com/maplibre-gl@6.4.1/dist/maplibre-gl.mjs';

// Flutter exposes position but not compact mode. Keep the short credits
// visible after dragging on narrow maps, using MapLibre's own control.
export class AttributionControl extends MapLibreAttribution {
  constructor(options) {
    super({ ...options, compact: false });
  }
}

setRTLTextPlugin(
  'https://unpkg.com/@mapbox/mapbox-gl-rtl-text@0.3.0/dist/mapbox-gl-rtl-text.js',
  true,
).catch((error) => console.warn('Map label shaping could not be enabled.', error));
