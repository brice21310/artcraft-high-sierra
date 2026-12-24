# Outils ArtCraft pour macOS 10.13 High Sierra

Versions des outils libres d'ArtCraft (https://github.com/storytold) pour les Mac Intel sans Metal,
comme le Mac Pro 2010 : fenêtre dessinée en OpenGL, macOS 10.13 au minimum, pas d'AVX demandé.

| Outil | Usage | Version |
|---|---|---|
| WordCraft | textes (Word) | 0.22.0 |
| GridCraft | tableurs (Excel) | 0.20.0 |
| DeckCraft | présentations (PowerPoint) | 0.20.0 |
| PdfCraft | lire et modifier des PDF | 0.23.1 |
| LoopCraft | rythmes et morceaux | 0.1.1 |
| CADCraft | dessin technique, DXF et DWG | 0.22.1 |
| VectorCraft | dessin vectoriel | 0.25.3 |
| PhotoCraft | retouche photo | 0.24.6 |
| FilmCraft | montage vidéo | 0.21.1 |

- `apps.json` : la version officielle exacte de chaque outil.
- `patches/` : ce qui change par rapport à cette version (option `opengl`, `package.sh --legacy`).
- `prepare.sh <outil> <dossier>` : télécharge la source officielle et applique la modification.
- `compat.c` : les fonctions du système absentes de macOS 10.13, ajoutées à chaque programme.
- `check-macho.sh` : refuse un programme qui demande plus que macOS 10.13.
- `.github/workflows/build.yml` : fabrication, à lancer à la main. Chaque outil donne un `.dmg`.

L'application n'est pas certifiée par Apple : au premier lancement, clic droit > Ouvrir.
Pour revenir au rendu d'origine : `<OUTIL>_RENDERER=wgpu` (VectorCraft : `WGPU_BACKEND=metal`).

Mises à jour : la recherche automatique au démarrage est coupée. Ne pas utiliser « Check for Updates » ni
les versions du site officiel : elles exigent macOS 11 et remplaceraient celles-ci.

Particularités :
- CADCraft utilise rfd 0.17 pour ses fenêtres de fichiers : la 0.18 exige macOS 11.
- CADCraft dessine le plan avec le processeur quand la fenêtre est en OpenGL.
- VectorCraft est fourni sans ses aperçus du Finder, qui exigent macOS 12.
- PhotoCraft et FilmCraft choisissent seuls : Metal si la carte graphique le permet, sinon fenêtre en OpenGL
  et image calculée par le processeur. `<OUTIL>_RENDERER=opengl` ou `wgpu` impose le choix.

Licences : MIT ou Apache-2.0, au choix, comme les outils d'origine (`LICENSE-APACHE`, `licenses/`).
