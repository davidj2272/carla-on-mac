# How it works, and what didn't

Notes from getting CARLA 0.9.16 running on an M2 Pro with 16 GB, macOS 27.3, Wine Sikarugir 11.0.
These are observations from one machine, mostly from single runs.

## Graphics layer

CARLA 0.9.16 uses DirectX 12 by default. The wrapper offers three ways to translate DirectX to Metal.

| Layer | Map | Result |
|---|---|---|
| DXMT (wrapper default), DirectX 12 | Town10 | Hidden dialog: "DX12 is not supported on your system" |
| DXMT with `-dx11` | Town10 | Server starts. Camera sensors hang it after a few frames. Over 9 GB in one run |
| DXVK with `-dx11` | Town10 | Memory flat at 7.6 GB, but the server stopped responding |
| **D3DMetal, DirectX 12** | Town02 | **Works.** About 4 GB, cameras stream |

To see hidden Windows dialogs, set the wrapper's `WINEDEBUG` to `-all,+msgbox,err+all`, turn on Debug Mode, and
read `SharedSupport/Logs/LastRunWine.log` inside the app.

With DXMT, a camera image 800 pixels wide came out as garbled stripes, while 640 wide was correct.

## Memory

| Setup | CARLA memory |
|---|---|
| Town10, D3DMetal | Over 10 GB, still climbing when killed |
| Town02, D3DMetal | About 4 GB, flat |

- The map is set in `CarlaUE4/Config/DefaultEngine.ini`. A map name passed on the command line was ignored.
- `-noraytracing` alone did not bring Town10 under the limit.
- A kernel panic ("watchdog timeout") happened when a frozen copy was not killed and a second one started.
  Together they used about 22 GB. That is why `guard.sh` exists and only one copy may run.

## Starting programs in the wrapper

- `CARLA.app/Contents/MacOS/launcher` with no arguments runs the program set in the wrapper's `Info.plist`.
  It returns right away, so the scripts wait for port 2000.
- The launcher's `run <file>` form did not work here.
- It drops arguments given to a program, so `carla-python.sh` writes a temporary `.bat` file and runs that.
- Calling the wrapper's `wine` binary directly failed at `wineboot`.
- `launcher WSS-wineserverkill` stops the wrapper's processes, but a frozen CARLA also needs `kill -9`.

## Python

The `carla` package has no macOS build, so a Windows Python runs inside the wrapper and connects to the server on
`127.0.0.1:2000`. The graphical Python installer hung in Wine, so `setup.sh` unpacks Python's NuGet package and
installs the Windows wheels into it with the Mac's `pip`.
