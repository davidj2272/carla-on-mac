import carla
c = carla.Client("127.0.0.1", 2000); c.set_timeout(20)
w = c.get_world()
print("client", c.get_client_version(), "| server", c.get_server_version())
print("map", w.get_map().name, "| blueprints", len(w.get_blueprint_library()), "| spawn points", len(w.get_map().get_spawn_points()))
