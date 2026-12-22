"""Remove all cars, walkers and sensors, and return the server to normal (asynchronous) mode."""
import carla
c = carla.Client("127.0.0.1", 2000); c.set_timeout(10); w = c.get_world()
s = w.get_settings(); s.synchronous_mode = False; s.fixed_delta_seconds = None; w.apply_settings(s)
ids = [a.id for p in ("sensor.*", "controller.*", "vehicle.*", "walker.*") for a in w.get_actors().filter(p)]
c.apply_batch_sync([carla.command.DestroyActor(i) for i in ids], False); print("removed", len(ids), "actors")
