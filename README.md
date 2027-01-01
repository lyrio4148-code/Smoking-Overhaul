# Smoking Overhaul — GTA VI (VISE 1.2.5+)

> Complete smoking overhaul for **Grand Theft Auto VI** on PC — works on **all VISE-compatible ports** (**Sherex Native**, **Clancy Native**, **Sherex Classic**, **Vodka**, **VIctory**, **LARP**).
> Authored by **Sherex**. Automatically translates to all **11 GTA VI languages** (EN, PT, ES, FR, DE, IT, PL, RU, KO, JA, ZH).

---

## Features

- **Cigarettes, Cigars (`Macizo Cigar`) & Joints** — all three work seamlessly with real per-item hand/mouth poses, ember glow, smoke particles, and animations.
- **Hands-free mouth smoking:**
  - Press **`2× J`** (or **`LB + D-Pad Down`**) to put the item in your mouth or take it back in hand.
  - Hold **`J`** (or quick tap) to puff hands-free with bright ember, facial expression & exhale smoke while walking, running, driving, or fighting.
  - Hold **`K`** (or **`LB + D-Pad Left`**) to drop it and trigger the finish bonus.
  - Rebindable in **`F5 > cigarro`** (`J/K`, `U/I`, `O/L`).
- **Vehicles & cutscenes:** keeps your cigarette/cigar/joint lit in your mouth when entering/exiting vehicles and during cutscenes, never runs out on its own, and never drains health.
- **Focus boost + real Joint high effect:**
  - **Cigarette:** `+10%` Focus per puff, `+20%..+35%` on drop.
  - **Cigar:** `+15%` Focus per puff, `+30%..+50%` on drop.
  - **Joint:** `+12%` Focus per puff, `+25%..+45%` on drop + progressive cannabis high/drunkness & gentle camera sway that peaks when dropped with `K` (toggleable in `F5`).
- **Store & gas-station clerk brand menu:**
  - Native **"CIGARETTE OPTIONS" / "OPÇÕES DE CIGARROS"** prompt appears near gas station, convenience store, bodega, and liquor store clerks — without breaking the stock shop menu.
  - Choose among all **7 in-game cigarette brands** (*Redwood, Cardiaque, Sphynx Blue, Sphynx Orange, Sphynx, No. 13, Debonaire*). Automatically supports custom brand names via optional `scripts/lib/cigarro_marcas.luau`.
- **Smart native HUD:** single **`2X [J]`** button with animated hold/double-tap ring, smooth fade/slide, and dynamic vertical stacking (auto-lifts above couch/scenario and vehicle prompts; hides in menus, phone, aim, and world interactions).

---

## Controls / Controles

| Action / Ação | Keyboard / Teclado | Controller / Controle |
|---|---|---|
| Put in mouth / Hold in hand *(Pôr na boca / Pegar na mão)* | **`2× J`** | **`LB + D-Pad Down`** *(2×)* |
| Puff in mouth *(Tragar na boca)* | **Hold / Tap `J`** | **Hold / Tap `LB + D-Pad Down`** |
| Drop + finish bonus *(Soltar + bônus)* | **Hold `K`** | **Hold `LB + D-Pad Left`** |
| Clerk brand menu *(Opções de cigarros no posto/mercado)* | **`Space` / `J`** | **`A` / `D-Pad Down`** |
| Mod settings *(Menu do mod)* | **`F5` → `cigarro`** | **`LB + D-Pad Right`** |

---

## Supported Ports / Ports Compatíveis

Works on **every GTA VI PC port** running **VISE 1.2.5+** (`vise_core.dll`, `vise-luau.asi`, `vise-menu.asi`):

- **Sherex Native** (`clancy-game.exe` + `mods\vise\`)
- **Clancy Native** (`clancy-game.exe` / `clancy-native.exe` + `mods\vise\`)
- **Sherex Classic / Vodka / VIctory / LARP** (`vodka.exe` / `larp.exe` / `victory.exe` + `scripts\`)
- Any generic **VISE 1.2.5+** setup (including custom `scripts_dir` in `vise.ini`)

> Need VISE? Download the official release from [letilav0/VISE](https://github.com/letilav0/VISE/releases).

---

## Easy Installation / Instalação Fácil

### Option 1 — Universal 1-Click Installer *(All Ports / Todos os Ports)*
1. Download **`smoking-overhaul-1.0.0.zip`** from [Releases](../../releases) and extract it anywhere.
2. Double-click **`INSTALL-SMOKING-OVERHAUL.cmd`**.
3. Pick **`[1] Install / Update`**, select your GTA VI port folder in the Windows folder picker, and you're done!
   - Automatically detects **Clancy / Sherex Native** (`mods\vise\scripts\`) vs **Vodka / Sherex Classic / LARP / VIctory** (`scripts\`).
   - Automatically configures `vise.ini` (`enable_luau_watch = true`, `max_source_bytes = 262144` without UTF-8 BOM) so the script always loads cleanly.
   - Includes **`[2] Uninstall`** in the same menu.

### Option 2 — Sherex Launcher *(1-click `.zip`)*
1. Download **`smoking-overhaul-1.0.0.zip`** (or install directly from the Sherex Mod Store).
2. In Sherex Launcher, open **Mods → Install `.zip`** and select the file.

### Option 3 — Manual *(Advanced)*
1. Copy `scripts/cigarro.luau` into your VISE `scripts/` folder (`mods/vise/scripts/` on Clancy/Native, or `scripts/` on Vodka/Classic).
2. Ensure your `vise.ini` has `enable_luau_watch = true` and under `[luau]` set `max_source_bytes = 262144`.

---

## Optional: Per-Brand Animated Open Cigarette Packs (`tools/gerar_carteiras.py`)

**Zero Rockstar / GTA VI game assets are included in this repository.**
Out of the box, the mod works 100% cleanly using the stock open cigarette pack when lighting up and the real closed pack of each brand in your hand when selecting at a store clerk.

If you also want the **animated open pack while lighting up** to match each of the 7 brands (with corrected textures and neutral embedded palettes for both stock GTA VI and custom texture packs), extract `prop_am_cigarette_packet_open_01a.#ft` and `am_ld_ped.#typ` from your own legal GTA VI copy (`levels.rpf`) and run locally:

```bash
python -I tools/gerar_carteiras.py --donor <extracted_folder> --out <port_folder>/mods/stream/addon
```

With `vise-vfs.asi` active (`enable_stream_overrides = true`), `cigarro.luau` automatically detects and animates all 6 add-ons at 100% engine FPS with zero z-fighting.

---

## Português (BR) — Resumo Rápido
- Funciona com **Cigarro, Charuto (`Macizo Cigar`) e Baseado (`Joint`)** — coloque na boca com **`2× J`** (`LB + Seta Baixo`), trague segurando **`J`**, solte segurando **`K`** (`LB + Seta Esquerda`).
- Continua na boca **no carro e em cutscenes**, não acaba sozinho, não tira vida, aumenta o **Focus** e dá **brisa real na maconha** (liga/desliga no `F5`).
- Em postos e mercados, aparece **"OPÇÕES DE CIGARROS"** no atendente para escolher entre as **7 marcas** (compatível com as marcas padrão do GTA VI e com pacotes de texturas BR).
- Baixe o `.zip` em **Releases** e clique duas vezes em **`INSTALL-SMOKING-OVERHAUL.cmd`** — o instalador detecta automaticamente o seu port (**Sherex, Clancy Native, Vodka, VIctory, LARP**) e configura o `vise.ini` sozinho!

---

## License
MIT — see [LICENSE](LICENSE).
