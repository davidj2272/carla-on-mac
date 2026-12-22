# CARLA on an Apple Silicon Mac

Runs the Windows build of the [CARLA](https://carla.org) 0.9.16 driving simulator on macOS, with working
cameras and the Python API. CARLA has no Mac version, so this uses Wine 11 (through
[Sikarugir](https://github.com/Sikarugir-App)), Rosetta 2, and Apple's D3DMetal to translate DirectX 12 to Metal.

This repo contains only scripts. CARLA itself is downloaded during setup.

**Tested on one machine:** M2 Pro, 16 GB memory, macOS 27.3. Unofficial, and not affiliated with CARLA.

## Setup

You need about 30 GB of free disk space, [Homebrew](https://brew.sh) and Rosetta 2
(`softwareupdate --install-rosetta`).

1. Install the tools:
   ```bash
   brew tap Sikarugir-App/sikarugir
   brew trust sikarugir-app/sikarugir
   brew install --cask sikarugir-app/sikarugir/sikarugir
   brew install aria2 python
   ```
2. Open **Sikarugir Creator**, choose the engine `WS12WineSikarugir11.0_2`, and create a wrapper named exactly
   `CARLA`. If the engine download shows an error, reopen the app and select it again. Close the Configure window.
3. Run the setup, which downloads 7.8 GB:
   ```bash
   ./setup.sh
   ```

Once it works, you can delete the `download` folder.

## Use

| Command | What it does |
|---|---|
| `./play.sh [cars]` | Drive a car with W/A/S/D. Esc quits. |
| `./autodrive.sh [cars] [cautious\|normal\|aggressive]` | Watch CARLA's built-in agent drive |
| `./start-carla.sh` / `./stop-carla.sh` | Start or stop only the simulator |
| `./carla-python.sh script.py [args]` | Run your own CARLA script (the simulator must be running) |

Examples are in `scripts/`: `hello.py` checks the connection, `drive.py` saves camera images to `output/`, and
`clear.py` removes all cars.

The built-in agent reads exact positions from the simulator. It does not use cameras.

## Memory safety

CARLA can use enough memory to crash a 16 GB Mac, so `start-carla.sh` allows only one copy and runs `guard.sh`,
which kills CARLA if it passes 7 GB, if free memory falls below 25%, or if swap grows by 3 GB. The limits are in
`common.sh`. **Don't open CARLA.app directly**, because that skips the guard.

## Problems we hit

| Symptom | Cause and fix |
|---|---|
| Opening the wrapper only shows Configure | The program path is wrong. Re-run `./setup.sh`, and don't edit "Windows app" by hand. |
| Hidden "DX12 is not supported" dialog | The default DXMT layer has no DirectX 12. Use D3DMetal. |
| Server hangs once a camera streams | Happened with DXMT and DXVK in DirectX 11 mode. Use D3DMetal. |
| Memory passes 10 GB | Town10HD is too heavy. Setup switches to Town02. A map given on the command line is ignored. |
| Script crashes as it exits | Stop sensors and turn autopilot off before destroying actors, as `drive.py` does. |
| Server frozen after killing a script | Run `./stop-carla.sh`, then start again. |

CARLA listens on ports 2000-2002 on all network interfaces, so stop it on networks you don't trust.
