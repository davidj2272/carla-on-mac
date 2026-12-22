"""Tesla on autopilot with an RGB camera; saves 20 frames to output/ and reports speed + FPS."""
import math, os, queue, random, sys, time, carla
SECS = float(sys.argv[1]) if len(sys.argv) > 1 else 15
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "output"); os.makedirs(OUT, exist_ok=True)
c = carla.Client("127.0.0.1", 2000); c.set_timeout(30)
w = c.get_world(); bp = w.get_blueprint_library(); actors = []
try:
    pts = w.get_map().get_spawn_points(); random.shuffle(pts)
    car = next(a for a in (w.try_spawn_actor(bp.find("vehicle.tesla.model3"), p) for p in pts) if a)
    actors.append(car); car.set_autopilot(True)
    cb = bp.find("sensor.camera.rgb"); cb.set_attribute("image_size_x", "800"); cb.set_attribute("image_size_y", "450")
    cam = w.spawn_actor(cb, carla.Transform(carla.Location(x=-6, z=3), carla.Rotation(pitch=-12)), attach_to=car)
    actors.append(cam); q = queue.Queue(); cam.listen(q.put)
    start = car.get_location(); t0 = time.time(); n = 0; saved = 0; top = 0
    while time.time() - t0 < SECS:
        img = q.get(timeout=20); n += 1
        v = car.get_velocity(); top = max(top, 3.6 * math.sqrt(v.x**2 + v.y**2 + v.z**2))
        if time.time() - t0 > saved * 0.75 and saved < 20:
            img.save_to_disk(os.path.join(OUT, f"{saved:03d}.png")); saved += 1
    print(f"frames {n} ({n/(time.time()-t0):.1f} FPS) | saved {saved} | moved {start.distance(car.get_location()):.0f} m | top {top:.0f} km/h")
finally:
    for a in actors:
        if a.type_id.startswith("sensor"): a.stop()  # stop streaming before destroying
        else: a.set_autopilot(False)  # detach from the traffic manager, or it can crash on exit
    time.sleep(0.5)
    for a in reversed(actors): a.destroy()
