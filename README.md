# How to run CARLA on a Mac

A guide and scripts for running the [CARLA](https://carla.org) 0.9.16 driving simulator on an Apple Silicon Mac,
with 3D graphics, working cameras and the Python API.

> **Experimental:** this has run on one Mac, and the full setup has not been followed from scratch on another.

![A CARLA camera frame rendered on an M2 Pro](docs/carla-on-mac.png)

CARLA has no Mac version. This runs the **Windows** build through translation layers:

| CARLA expects | On the Mac | Provided by |
|---|---|---|
| Windows | Wine 11 | [Sikarugir](https://github.com/Sikarugir-App) |
| An Intel/AMD processor | Rosetta 2 | Apple |
| DirectX 12 | Metal | D3DMetal, included in the wrapper |

**Tested on one machine only:** M2 Pro, 16 GB memory, macOS 27.3. Unofficial, and not affiliated with CARLA or Apple.

> **Warning:** CARLA can use enough memory to freeze and reboot a 16 GB Mac. It happened while making this.
> Start it only with the scripts here, which include a memory guard.

## What you need

- An Apple Silicon Mac with **16 GB of memory or more**. An 8 GB Mac is likely to fail: CARLA alone uses about 4 GB
- About 30 GB of free disk space
- [Homebrew](https://brew.sh)

## Step 1: Install the tools

```bash
softwareupdate --install-rosetta
```
```bash
brew tap Sikarugir-App/sikarugir
```
```bash
brew trust sikarugir-app/sikarugir
```
```bash
brew install --cask sikarugir-app/sikarugir/sikarugir
```
```bash
brew install aria2 python git
```

## Step 2: Create the Windows wrapper

This is the one step you do by hand.

1. Open **Sikarugir Creator**.
2. Click **Change** and choose the engine `WS12WineSikarugir11.0_2`. If the download shows an error, quit,
   reopen and select it again.
3. Click **Create** and name the wrapper exactly `CARLA`.
4. When the Configure window opens, close it. Don't change anything there.

## Step 3: Run the setup

```bash
git clone https://github.com/davidj2272/carla-on-mac.git
```
```bash
cd carla-on-mac
```
```bash
./setup.sh
```

This downloads CARLA (7.8 GB, about 18 GB unpacked), installs a Windows copy of Python 3.12 with the `carla`
package inside the wrapper, and applies the settings that made it work. It is safe to run again.

## Step 4: Drive

```bash
./play.sh
```

Wait for the window named **pygame window**, click it, and drive with **W** (gas), **S** (brake), **A/D** (steer),
**Q** (reverse), **P** (autopilot) and **Tab** (camera). **Esc** quits and shuts CARLA down.

To watch a self-driving car instead:

```bash
./autodrive.sh
```

After setup you can delete the `download` folder to free 8 GB.

## Commands

| Command | What it does |
|---|---|
| `./play.sh [cars]` | Drive a car, with 10 other cars by default |
| `./autodrive.sh [cars] [cautious\|normal\|aggressive]` | CARLA's built-in agent drives |
| `./start-carla.sh` | Start only the simulator |
| `./stop-carla.sh` | Stop it, even if frozen |
| `./carla-python.sh script.py [args]` | Run your own script (start the simulator first) |

## Write your own scripts

Scripts run in the Windows Python inside the wrapper, not your Mac's Python:

```bash
./start-carla.sh
```
```bash
./carla-python.sh scripts/hello.py
```
```bash
./carla-python.sh scripts/drive.py 15
```
```bash
./stop-carla.sh
```

`hello.py` checks the connection, `drive.py` puts a car on autopilot and saves camera images to `output/`, and
`clear.py` removes all cars.

Before destroying actors, stop sensors and turn autopilot off, as `drive.py` does. Otherwise the script can crash.

The built-in agent behind `autodrive.sh` reads exact positions from the simulator. It does not use cameras.

## Memory safety

`start-carla.sh` allows only one copy and runs `guard.sh`, which kills CARLA if it uses over 7 GB, if free memory
falls below 25%, or if swap grows by 3 GB. It won't start below 50% free memory. The limits are in `common.sh`.

**Don't open CARLA.app directly**, because that skips the guard. **Don't switch to a large map** such as Town10.

## Troubleshooting

| Symptom | Fix |
|---|---|
| "Not starting: only N% of memory is free" | Close some apps and try again |
| Opening the wrapper only shows Configure | Re-run `./setup.sh`. Don't edit "Windows app" by hand |
| Script times out connecting, or the server is frozen | `./stop-carla.sh`, then start again |
| CARLA closes by itself | Read `guard.log` for the reason |
| `play.sh` window closes early | Read `last-run.log` |

For what was tried and why these settings were chosen, see [How it works](docs/how-it-works.md).

## Not tested

- The full `setup.sh` download on a second Mac
- Other Mac models, memory sizes or macOS versions
- Maps other than Town02 and Town10

CARLA listens on ports 2000-2002 on all network interfaces, so stop it on networks you don't trust.

## License and credits

The scripts and guide in this repository are under the [MIT License](LICENSE). The repository contains none of
CARLA, Wine or Apple's software; you download those yourself, under their own licenses.

The screenshot was rendered with [CARLA](https://github.com/carla-simulator/carla), whose code is MIT licensed and
whose visual assets are under [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/).
