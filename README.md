# ros2-control-demo

<img width="1418" height="929" alt="image" src="https://github.com/user-attachments/assets/49a93357-cf97-4f8f-ac3f-04a138aa301e" />



## Notes about my local stack: Headless Docker + VNC

### Why This Stack?
Running RViz2 inside a headless Linux container (Colima/Docker) on my macOS fails with standard X11 forwarding (`XQuartz`) because XQuartz only exposes indirect GLX (`OpenGL 1.4`) over TCP, whereas RViz2's OGRE rendering engine requires an OpenGL 3.3+ direct rendering context.

Instead of forwarding raw X11/OpenGL calls to the macOS host, this setup renders the GUI completely inside the container using Mesa's software rasterizer (`llvmpipe`, OpenGL 4.5) and streams the resulting pixels over VNC:

* **`Xvfb` (X Virtual Framebuffer):** Creates an in-memory virtual X11 display (`:99`) inside the container so GUI applications can render graphics onto this virtual screen as if a physical monitor were plugged into the container
* **`fluxbox`:** A lightweight window manager that adds titlebars, borders, and resize/maximize controls inside the virtual framebuffer (which otherwise renders bare, unmovable windows).
* **`x11vnc`:** Exposes the `Xvfb` framebuffer over the VNC protocol. It also translates the mouse clicks and keystrokes coming back over VNC into X11 input events for GUI applications.
* **`websockify`:** acts as a lightweight proxy on port 6080. It takes Websocket traffic from the browser and forwards it as raw TCP VNC packets to `x11vnc`
* **`noVNC`:** a HTML5 VNC Viewer served by `websockify`

### Running the Example

1. **Launch the container with port `5900` published:**

```bash
docker run -it --rm -p 6080:6080 -v $(pwd):/ws -w /ws althack/ros2:jazzy-gazebo bash
```

2. **Start the virtual display stack inside the container:**

```bash
chmod +x start-vnc-server.sh
./start-vnc-server.sh
```

3. **Connect from macOS (Via browser):**

```bash
http://127.0.0.1:6080/vnc.html
```

4. **Launch ROS2 Nodes as required (inside the container)**

```bash
rosdep install -r -y --from-paths src --ignore-src src
colcon build
source install/setup.bash

ros2 launch ros2_control_demo_example_7 r6bot_controller.launch.py

# (In a different terminal) Moves the robot arm's end-effector in a big circle
ros2 launch ros2_control_demo_example_7 send_trajectory.launch.py

```

5. **Kill the VNC server inside the container when done:**

```bash
chmod +x kill-vnc-server.sh
./kill-vnc-server.sh
```
