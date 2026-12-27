Xvfb :99 -screen 0 1440x900x24 +extension GLX +render -noreset >/tmp/xvfb.log 2>&1 &

fluxbox >/tmp/fluxbox.log 2>&1 &

x11vnc -display :99 -forever -shared -nopw -listen 127.0.0.1 -rfbport 5900 -bg -o /tmp/x11vnc.log


websockify --web=/usr/share/novnc/ 0.0.0.0:6080 127.0.0.1:5900 >/tmp/websockify.log 2>&1 &


echo "========================================================"
echo " VNC Server is live!"
echo " Open in your PC's browser: http://localhost:6080/vnc.html"
echo "========================================================"