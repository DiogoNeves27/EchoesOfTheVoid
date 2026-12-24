# Pictures of the screens, from the pages. Needs agent-browser.
cd "$(dirname "$0")/../showcase/ui"; D=$(cygpath -m "$PWD")
agent-browser set viewport 1280 720 >/dev/null
for s in title hud cards planet sanctum settings; do agent-browser open "file:///$D/$s.html" >/dev/null; agent-browser wait 400 >/dev/null; agent-browser screenshot "$D/$s.png" >/dev/null; done
agent-browser set viewport 780 360 3 >/dev/null
for s in phone_hud phone_cards; do agent-browser open "file:///$D/$s.html" >/dev/null; agent-browser wait 400 >/dev/null; agent-browser screenshot "$D/$s.png" >/dev/null; done
agent-browser close >/dev/null; ls -la *.png
