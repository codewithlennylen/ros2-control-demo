# ros2-control-demo

<img width="1418" height="929" alt="image" src="https://github.com/user-attachments/assets/49a93357-cf97-4f8f-ac3f-04a138aa301e" />



## Notes about my local stack: Headless Docker + VNC

### Why This Stack?
Running RViz2 inside a headless Linux container (Colima/Docker) on macOS fails with standard X11 forwarding (`XQuartz`) because XQuartz only exposes indirect GLX (`OpenGL 1.4`) over TCP, whereas RViz2's OGRE rendering engine requires an OpenGL 3.3+ direct rendering context.

Instead of forwarding raw X11/OpenGL calls to the macOS host, this setup renders the GUI completely inside the container using Mesa's software rasterizer (`llvmpipe`, OpenGL 4.5) and streams the resulting pixels over VNC:

* **`Xvfb` (X Virtual Framebuffer):** Creates an in-memory virtual X11 display (`:1`) inside the container so GUI applications can initialize an OpenGL context without physical graphics hardware.
* **`openbox`:** A lightweight window manager that adds titlebars, borders, and resize/maximize controls inside the virtual framebuffer (which otherwise renders bare, unmovable windows).
* **`x11vnc`:** Exposes the `Xvfb` framebuffer over the VNC protocol with password authentication (`-passwd`, required by macOS's native Screen Sharing client).

### Quick Start
1. **Launch the container with port `5900` published:**
   ```bash
   docker run -it --rm -p 5900:5900 -v $(pwd):/ws -w /ws althack/ros2:jazzy-gazebo bash
   ```
   *(If macOS Screen Sharing is enabled on port `5900`, map `-p 5901:5900` instead.)*

2. **Start the virtual display stack inside the container:**
   ```bash
   export DISPLAY=:1
   export LIBGL_ALWAYS_SOFTWARE=1
   Xvfb :1 -screen 0 1680x1050x24 &
   openbox &
   x11vnc -display :1 -passwd ros2pass -forever -shared -rfbport 5900 &
   ```

3. **Connect from macOS:**
   ```bash
   open vnc://localhost:5900
   ```
   Enter `ros2pass` when prompted, then toggle off **Scaling** in the Screen Sharing toolbar for 1:1 native resolution.
