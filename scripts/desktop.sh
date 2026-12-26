export DISPLAY=:1
Xvfb :1 -screen 0 1280x800x24 &
sleep 3
fluxbox &
x11vnc -display :1 -localhost -rfbport 5901 -forever -shared -passwd "$VNCPASS" &
websockify --web /usr/share/novnc 6080 localhost:5901
