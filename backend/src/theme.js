// App theme — semantic design tokens controlled by admin, served to the
// mobile app on launch.
//
// Schema (everything optional on input, defaults merged in on save):
//
//   {
//     version: 1,                      // bumps on each save; client compares
//     typography: {
//       fontFamily: 'Outfit',          // Google Fonts family name
//       headingWeight: 700,
//       bodyWeight: 300,
//       scale: 1.0,                    // multiplier on all font sizes
//     },
//     shape: {
//       radiusSmall:  8,
//       radiusMedium: 14,
//       radiusLarge:  28,
//       borderWidth:  1.2,
//     },
//     spacing: { base: 8 },
//     colors: {                        // all hex strings (#RRGGBB or #AARRGGBB)
//       appBackground:        '#FF6F1A',
//       appBackgroundDeep:    '#E0550C',
//       appBackgroundSoft:    '#FF8842',
//       heading:              '#FFFFFF',
//       mutedOnPrimary:       '#CCFFFFFF',
//       bodyOnPrimary:        '#0F0F0F',
//       cardSurface:          '#FFFFFF',
//       cardBorder:           '#2B2B2B',
//       cardFrontHeading:     '#FFFFFF',          // text shown over poster
//       cardBackBg:           '#FFFFFF',
//       cardBackHeading:      '#FF6F1A',
//       cardBackBody:         '#1A1A1A',
//       cardBackAccent:       '#FF6F1A',          // bullets, "What we do?" label
//       detailBg:             '#FF6F1A',
//       detailHeading:        '#FFFFFF',
//       detailBody:           '#0F0F0F',
//       detailSectionAccent:  '#FFFFFF',          // section dividers / labels
//       navBarBg:             '#FF6F1A',
//       navBarActive:         '#FFFFFF',
//       navBarInactive:       '#FFFFFFCC',
//       buttonBg:             '#FFFFFF',
//       buttonFg:             '#E0550C',
//       chipBg:               '#FFFFFF',
//       chipFg:               '#1A1A1A',
//       error:                '#B91C1C',
//       success:              '#16A34A',
//     },
//   }

export const THEME_VERSION = 1;

/** A whitelist of curated Google Fonts available to the admin. */
export const FONT_FAMILIES = [
  'Outfit',
  'Inter',
  'Poppins',
  'Plus Jakarta Sans',
  'Manrope',
  'DM Sans',
  'Nunito',
  'Lato',
  'Roboto',
  'Quicksand',
  'Sora',
  'Space Grotesk',
];

export const DEFAULT_THEME = Object.freeze({
  version: THEME_VERSION,
  typography: {
    fontFamily: 'Outfit',
    headingWeight: 700,
    bodyWeight: 300,
    scale: 1.0,
  },
  shape: {
    radiusSmall:  8,
    radiusMedium: 14,
    radiusLarge:  28,
    borderWidth:  1.2,
  },
  spacing: { base: 8 },
  // Cinute InfoMedia brand palette (sampled from the company logo):
  //   - Magenta  #E91E63 — primary brand colour (dominant logo accent)
  //   - Orange   #FF6B1A — secondary accent (warm logo accent)
  //   - Green    #00C853 — success states (lime accent in logo)
  //   - Dark gray #1F1F1F — body text on white (mirrors logo wordmark)
  colors: {
    appBackground:        '#E91E63',
    appBackgroundDeep:    '#AD1457',
    appBackgroundSoft:    '#F06292',
    heading:              '#FFFFFF',
    mutedOnPrimary:       '#CCFFFFFF',
    bodyOnPrimary:        '#1F1F1F',
    cardSurface:          '#FFFFFF',
    cardBorder:           '#1F1F1F',
    cardFrontHeading:     '#FFFFFF',
    cardBackBg:           '#F06292',
    cardBackHeading:      '#FFFFFF',
    cardBackBody:         '#1F1F1F',
    cardBackAccent:       '#FF6B1A',
    detailBg:             '#E91E63',
    detailHeading:        '#FFFFFF',
    detailBody:           '#1F1F1F',
    detailSectionAccent:  '#FF6B1A',
    navBarBg:             '#E91E63',
    navBarActive:         '#FFFFFF',
    navBarInactive:       '#BBFFFFFF',
    buttonBg:             '#FFFFFF',
    buttonFg:             '#AD1457',
    chipBg:               '#FFFFFF',
    chipFg:               '#1F1F1F',
    error:                '#D32F2F',
    success:              '#00C853',
  },
});

const HEX = /^#(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/;

/**
 * Merge incoming partial config onto defaults, validating shape & values.
 * Throws on hard invariant violations (bad hex, NaN, etc).
 * Unknown keys are silently dropped — keeps clients forward-compatible.
 */
export function validateAndMerge(input) {
  const out = JSON.parse(JSON.stringify(DEFAULT_THEME));
  if (!input || typeof input !== 'object') return out;

  // ── typography ─────────────────────────────────────────────
  if (input.typography && typeof input.typography === 'object') {
    const t = input.typography;
    if (typeof t.fontFamily === 'string') {
      if (!FONT_FAMILIES.includes(t.fontFamily)) {
        throw new Error(`Font family "${t.fontFamily}" is not in the curated list`);
      }
      out.typography.fontFamily = t.fontFamily;
    }
    if (t.headingWeight != null) {
      const w = Number(t.headingWeight);
      if (!Number.isFinite(w) || w < 100 || w > 900) {
        throw new Error('headingWeight must be 100..900');
      }
      out.typography.headingWeight = Math.round(w / 100) * 100;
    }
    if (t.bodyWeight != null) {
      const w = Number(t.bodyWeight);
      if (!Number.isFinite(w) || w < 100 || w > 900) {
        throw new Error('bodyWeight must be 100..900');
      }
      out.typography.bodyWeight = Math.round(w / 100) * 100;
    }
    if (t.scale != null) {
      const s = Number(t.scale);
      if (!Number.isFinite(s) || s < 0.75 || s > 1.5) {
        throw new Error('scale must be between 0.75 and 1.5');
      }
      out.typography.scale = s;
    }
  }

  // ── shape ─────────────────────────────────────────────────
  if (input.shape && typeof input.shape === 'object') {
    for (const k of ['radiusSmall', 'radiusMedium', 'radiusLarge', 'borderWidth']) {
      if (input.shape[k] != null) {
        const v = Number(input.shape[k]);
        if (!Number.isFinite(v) || v < 0 || v > 60) {
          throw new Error(`shape.${k} must be 0..60`);
        }
        out.shape[k] = v;
      }
    }
  }

  // ── spacing ────────────────────────────────────────────────
  if (input.spacing?.base != null) {
    const v = Number(input.spacing.base);
    if (!Number.isFinite(v) || v < 2 || v > 32) {
      throw new Error('spacing.base must be 2..32');
    }
    out.spacing.base = v;
  }

  // ── colors ─────────────────────────────────────────────────
  if (input.colors && typeof input.colors === 'object') {
    for (const key of Object.keys(out.colors)) {
      const v = input.colors[key];
      if (typeof v === 'string') {
        if (!HEX.test(v)) {
          throw new Error(`colors.${key} must be hex (#RRGGBB or #AARRGGBB), got "${v}"`);
        }
        out.colors[key] = v.toUpperCase();
      }
    }
  }

  out.version = THEME_VERSION;
  return out;
}
