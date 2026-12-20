"use strict";
ui.receive("hud", (h) => {
  const r = h.race,
    fly = h.altitude >= 0,
    onFoot = !fly && !h.driving;
  $("race").hidden = r.driving == null || (r.driving && r.elapsed == null);
  $("race").classList.toggle("idle", !r.driving);
  text(
    "elapsed",
    r.driving ? r.elapsed + " s" : "Drive a GT or fly a helicopter",
  );
  text(
    "best",
    r.driving ? "Best   " + (r.best == null ? "—" : r.best + " s") : "",
  );
  text("gate", r.driving ? "Next gate   /   " + r.gate : "");
  text("lap", r.driving ? "Lap " + (r.laps + 1) : "");
  text(
    "record",
    r.driving
      ? "Track record   " + (r.record == null ? "—" : r.record + " s")
      : "",
  );
  $("dash").hidden = onFoot;
  $("aim").hidden = !(fly || (onFoot && h.aiming));
  $("horizon").hidden = !fly;
  $("bank").style.transform =
    "translateY(" +
    h.tiltZ * 34 +
    "px) rotate(" +
    (Math.atan(h.tiltX) + (h.inverted ? Math.PI : 0)) +
    "rad)";
  $("bank").style.background = h.inverted ? "#ff8460" : "";
  const speed = Math.round(h.speed * 3.6);
  text("speed", speed);
  meter("throttle", speed, 200);
  text(
    "telemetry",
    fly
      ? "ALT   " +
          Math.floor(h.altitude) +
          " m\nV/S   " +
          Math.floor(h.climb) +
          " m/s"
      : "WASD   Drive\nSpace   Brake\nF   Exit",
  );
  text(
    "flight",
    !fly
      ? ""
      : h.blocked
        ? "Move clear to land"
        : h.landed
          ? "Shift   Take off     F   Exit"
          : "WASD   Tilt    Q / E   Yaw    Shift / Z   Climb / Descend    Mouse   Look",
  );
  text("prompt", onFoot && h.prompt ? "[F]   " + h.prompt : "");
  text("message", h.message);
});
ui.send("screen.ready", {});
