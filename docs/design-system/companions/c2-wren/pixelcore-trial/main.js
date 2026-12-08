// @ts-check
// A character or model sheet: the views on the top row, a walk strip on the bottom row, on plain paper under one even
// light. `new-project --kind character` copies this file as main.js. There is no plan.json and no blockout here.
//   the paper     ONE baked layer: a backdrop at Z.WALL with occ 0 (at occ 255 it would put every figure in shade;
//                 with no layer at all the sheet light's dark sky shows) and, under each row, a floor one step darker
//   the light     sheetEnv(): ambient and one soft key, no fog, no lamps, no cast shadows. No layerStack, no keyLight
//   the boxes     one per cell, named figure:<view>, each from its OWN rig, so the lit-frame check reads that cell's
//                 silhouette: `round.mjs --box figure:front`, `shot.mjs index.html --box figure:side --scale 4`
// REPLACE the body (the table of characters.md §0 names the plan: createBiped, createQuadruped, createPlan), its ramps
// and parts. A view must read as DRAWN from that side: both eyes, both legs and the feet from the front, no face from
// behind. A figure stands 80 px or more where the cells allow, never under 40.
import { createApp, setFrame, withUrlEnv, bakeScene, Z, rampFrom, buildPalette, registerPalette, cycle,
  createBiped, createPoseSheet, createSheetCell, sheetCell, turnaroundView, sheetEnv, actorBoxFrom, actorBoxes,
  createUiTheme, uiText } from './engine/pixelcore.js';

const FRAME = { width: 320, height: 180 };                   // px:size  (new-project --size rewrites this line)
const S = setFrame(FRAME.width, FRAME.height), W = FRAME.width, H = FRAME.height;
const T = 4, STEPS = 2;                                      // the walk strip's loop, seconds, and the strides in it
const KEY = /** @type {[number, number]} */ ([-0.55, -0.83]);   // the direction TO the key: the sheet's and every figure's

// PLACEHOLDER ramps, dark → light. Plan the VALUES: hair dark, skin light, top mid, legs dark, two steps apart.
// Wren (c2) ramps, hues read by eye from the concept sheet swatches (charcoal, amber, beige, olive, slate, cream)
const SKIN = rampFrom([0x3a2020, 0x8a5040, 0xd09070, 0xf4c8a0, 0xffe4c8], 5);
const COAT = rampFrom([0x1a1c26, 0x2e3442, 0x485466, 0x687a8a, 0x9aaab4], 5);
const CLOTH = rampFrom([0x3a3024, 0x6e5c44, 0xa8906a, 0xd2bc90, 0xeedcb4], 5);
const HAIR = rampFrom([0x4a4458, 0x7e7690, 0xbcb4c8, 0xe8e2ea, 0xfaf6f4], 5);
const SHOE = rampFrom([0x14121a, 0x2c2832, 0x4a4450, 0x6a6270], 4);
const SCARF = rampFrom([0x7a4a18, 0xc07a24, 0xeeac30, 0xffd25a], 4);
const PACK = rampFrom([0x2c2c18, 0x55552c, 0x84823e, 0xa8a65a], 4);
const GOG = rampFrom([0x1c1418, 0x3a2c26, 0x5e4838], 3);
const LENS = rampFrom([0x8a3c14, 0xd8782a, 0xffc060, 0xfff0c0], 4);
const PAPER = rampFrom([0x3a3c44, 0x6c7078, 0xa4a8ae, 0xd4d6d8], 10);  // neutral, and fine enough to hold a shadow's tone on the floor
registerPalette('sheet', buildPalette({ ramps: [SKIN, COAT, CLOTH, HAIR, SHOE, SCARF, PACK, GOG, LENS, PAPER] }));
const ENV = withUrlEnv({ palette: 'sheet', ...sheetEnv({ key: KEY }) });

const VIEWS = 4;                                             // front, 3/4, side, back (5 adds the 3/4 back, 8 goes round)
const SHEET = createPoseSheet({ cols: VIEWS, rows: 2, view: [W, H], pad: S.px(10), label: 12 });
const C = createSheetCell(), V = { yaw: 0, label: '' };
const FIG_H = 56;  // DEV-024 companion target height (same for every companion's grid; heights may differ per character)
// no `name`: a rig's own box has ONE name, so every cell would overwrite the last; the cells report their own below
const WREN_PARTS = {
  pack: { ramp: PACK, layer: 'back' },
  scarf: { ramp: SCARF, layer: 'body' }, scarfTail: { ramp: SCARF, layer: 'body', dim: 1 },
  tuft: { ramp: HAIR, layer: 'back' },
  band: { ramp: GOG, layer: 'head' }, lensFar: { ramp: LENS, layer: 'head', finish: 'gloss', dim: 1 }, lensNear: { ramp: LENS, layer: 'head', finish: 'gloss' },
};
/** @param {any} fig @param {any} J @param {string} layer */
function wrenAdd(fig, J, layer) {
  const h = FIG_H;
  if (layer === 'back') {
    fig.z(0); fig.solid(1.2); fig.ellipse(J.chestU - 0.11 * h, J.chestV - 0.02 * h, 0.085 * h, 0.13 * h, fig.part.pack); fig.solid(0);
    const u = J.headU, v = J.headV, r = J.headR;
    // spiky white hair swept back: tufts off the back and crown
    fig.capsule(u - 0.5 * r, v + 0.5 * r, u - 1.35 * r, v + 0.9 * r, 0.32 * r, 0.05 * r, fig.part.tuft);
    fig.capsule(u - 0.7 * r, v + 0.1 * r, u - 1.45 * r, v + 0.15 * r, 0.3 * r, 0.05 * r, fig.part.tuft);
    fig.capsule(u - 0.6 * r, v - 0.35 * r, u - 1.2 * r, v - 0.7 * r, 0.26 * r, 0.05 * r, fig.part.tuft);
    fig.capsule(u - 0.1 * r, v + 0.85 * r, u - 0.35 * r, v + 1.45 * r, 0.16 * r, 0.04 * r, fig.part.tuft);
  }
  if (layer === 'body') {
    fig.z(0); fig.solid(1.3); fig.ellipse(J.neckU + 0.01 * h, J.neckV - 0.03 * h, 0.11 * h, 0.05 * h, fig.part.scarf); fig.solid(0);
    fig.capsule(J.neckU + 0.03 * h, J.neckV - 0.05 * h, J.neckU + 0.05 * h, J.neckV - 0.14 * h, 0.035 * h, 0.02 * h, fig.part.scarfTail);
  }
  if (layer === 'head') {
    const u = J.headU, v = J.headV, r = J.headR;
    // goggles pushed up on the forehead: a band and two lenses
    fig.capsule(u - 0.6 * r, v + 0.42 * r, u + 0.75 * r, v + 0.55 * r, 0.13 * r, 0.13 * r, fig.part.band);
    fig.z(-0.35 * r); fig.solid(1); fig.ellipse(u + 0.42 * r, v + 0.62 * r, 0.27 * r, 0.25 * r, fig.part.lensFar);
    fig.z(0.35 * r); fig.ellipse(u + 0.42 * r, v + 0.62 * r, 0.3 * r, 0.28 * r, fig.part.lensNear); fig.solid(0); fig.z(0);
  }
}
const makeRig = () => createBiped({ H: FIG_H, head: 0.36, build: 1.08, hem: 0.42, sleeve: 'long', skin: SKIN, top: COAT, legs: CLOTH,
  shoes: SHOE, hair: HAIR, hairLen: 0.12, brow: 0x4a4458, face: true, outline: 0x0b0a0e, belt: true, light: KEY, z: Z.ACTOR,
  parts: WREN_PARTS, add: wrenAdd });
const RIGS = Array.from({ length: SHEET.n }, makeRig);
/** each cell's label and box name, fixed once */
const CELLS = RIGS.map((_, i) => {
  sheetCell(SHEET, i, C);
  const label = C.row === 0 ? turnaroundView(C.col, VIEWS, V).label : `walk ${C.col + 1}`;
  return { label, name: `figure:${label.replace(/[^a-z0-9]+/gi, '-')}` };
});
const theme = createUiTheme({ text: PAPER[0], ink: PAPER[9] });
const FLOOR_BAND = [Z.SURFACE - 0.02, Z.SURFACE + 0.03];     // where a contact shadow may land: the floor, never the backdrop

/** @param {any} app */
const scene = (app) => ({
  camera: { x: 0, y: 0 },
  enter() {
    const baked = bakeScene({ seed: 1, view: [W, H], size: [W, H], layers: [{ name: 'surface', z: Z.SURFACE, parallax: 1 }],
      stages: [{ name: 'paper', paint(ctx) {
        const P = ctx.layers.surface;
        P.brush({ z: Z.WALL, occ: 0 }); P.rect(0, 0, W, H, PAPER[6]);
        P.brush({ z: Z.SURFACE, occ: 0 });                    // the floor: from each row's foot line to the row's end
        for (let row = 0; row < SHEET.rows; row++) { sheetCell(SHEET, row * SHEET.cols, C); P.rect(0, C.floor, W, C.y0 + C.h - C.floor, PAPER[4]); }
      } }] });
    app.renderer.setEnvironment(ENV);
    app.renderer.preloadPalette('sheet');
    app.setLayers(baked);
  },
  /** @param {any} r */
  render(r) {
    r.fx.style({ on: FLOOR_BAND });
    for (let i = 0; i < SHEET.n; i++) {
      sheetCell(SHEET, i, C);
      const R = RIGS[i], p = R.pose;
      if (C.row === 0) { p.yaw = turnaroundView(C.col, VIEWS, V).yaw; p.legs = 'stand'; p.stride = 0; }
      else { p.yaw = NaN; p.turn = 1; p.legs = 'walk'; p.stride = C.col / SHEET.cols + cycle(r.time, T, STEPS); }   // whole strides per loop
      R.build();
      R.draw(r, C.x, C.floor);
      actorBoxFrom(CELLS[i].name, R.fig, C.x, C.floor, r.time);
    }
    r.fx.style({ on: null });
  },
  /** @param {any} ui */
  drawUi(ui) { for (let i = 0; i < SHEET.n; i++) { sheetCell(SHEET, i, C); uiText(ui, CELLS[i].label, C.lx, C.ly, theme); } },
  time() {},                                                 // nothing to replay: render reads r.time
  inspect: () => ({ warnings: [], views: VIEWS, cells: SHEET.n, figure: FIG_H, loop: T }),
  boxes: () => actorBoxes(),                                 // __px.boxes() and the lit-frame check (__px.figures())
});

const app = await createApp({ canvas: /** @type {HTMLCanvasElement} */ (document.getElementById('view')), ...FRAME, seed: 1,
  scenes: { main: scene }, initial: 'main' });
app.start();
