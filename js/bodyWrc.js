'use strict';

/**
 * World Rally Car mit eigenem, prozedural gebautem Modell (Daten: js/modelWrcData.js,
 * erzeugt von tools/build_wrc.py). Die Lackfelder (carpaint, livery1–3, flare)
 * färbt die gewählte Lackierung aus spec.liveries, der Aufbau kommt aus buildModelBody.
 */
const WRC_BODY = {
  paint: 0xf2f3f5,              // Lack, falls keine Lackierung gewählt ist
  plateText: ['K', 'WR 17'],    // Kennzeichen: Unterscheidungszeichen, Erkennungsnummer
  number: '3',                  // Startnummer an den Türen
  numberFrame: '#111111',
  rallyRaise: 0,                // Bodenfreiheit steckt schon im Modell
  // Material je Materialname: [Farbe (null = Lack), Glanz (0 = matt), Deckkraft]
  materials: {
    carpaint: [null, 80, 1],
    livery1: [0x0c2a6b, 80, 1],
    livery2: [0x3d9be0, 80, 1],
    livery3: [0x0c2a6b, 80, 1],
    flare: [0x0c2a6b, 40, 1],
    black: [0x121212, 10, 1],
    chrome: [0xc8ccd0, 110, 1],
    exhaust: [0x8a817a, 70, 1],
    caliper: [0xc0281c, 40, 1],
    mirror: [0x9aa4ae, 120, 1],
    interior: [0x2b2b2e, 0, 1],
    seat: [0x1a1a1c, 0, 1],
    cage: [0x8c9096, 40, 1],
    suit: [0x1d3f8a, 0, 1],
    helmet: [0xf2f2f2, 90, 1],
    visor: [0x101214, 110, 1],
    glove: [0x141414, 0, 1],
    paper: [0xf0efe6, 0, 1],
    rim: [0xe8e8e8, 70, 1],
    tire: [0x161616, 0, 1],
    brakedisk: [0x6a6a6a, 40, 1],
    windowglass: [0x1d2a33, 100, 0.45],
    clearglass: [0xdfe8ee, 120, 0.5],
    orangeglass: [0xff8c1a, 80, 0.85],
    redglass: [0xb00d14, 80, 0.85],
  },
  // Augenpunkt des Fahrers und Blickziel, Motorhauben-Kamera (vorwärts und rückwärts)
  view: {
    eye: [-0.45, 1.18, -0.38],
    look: [9, 0.9, -0.38],
    hoodEye: [0.75, 1.1, 0],
    hoodLook: [12, 0.7, 0],
    hoodBackEye: [-2.3, 1.0, 0],
    hoodBackLook: [-14, 0.85, 0],
  },
};

CAR_BODIES.wrc = {
  build: (shell, spec) => buildModelBody(shell, spec, WRC_MODEL_DATA, WRC_BODY),
};
