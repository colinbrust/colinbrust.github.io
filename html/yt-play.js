// Inline play buttons built by html/yt-play.lua. Clicking one plays the
// YouTube video in a small player docked in the bottom-right corner (YouTube
// does not allow a hidden player); clicking again pauses.
(() => {
  const buttons = [...document.querySelectorAll(".yt-play")];
  if (!buttons.length) return;

  let player = null;
  let current = null;

  const dock = document.createElement("div");
  dock.className = "yt-dock";
  dock.hidden = true;
  dock.innerHTML =
    '<div class="yt-dock-bar"><span class="yt-dock-title"></span>' +
    '<button type="button" class="yt-dock-close" aria-label="Close player">✕</button></div>' +
    '<div class="yt-dock-frame"><div id="yt-dock-player"></div></div>';
  document.body.appendChild(dock);

  const setPlaying = (btn, on) => {
    if (!btn) return;
    btn.classList.toggle("is-playing", on);
    btn.setAttribute("aria-label", (on ? "Pause " : "Play ") + btn.dataset.title);
  };

  const loadApi = (cb) => {
    if (window.YT && window.YT.Player) return cb();
    const prev = window.onYouTubeIframeAPIReady;
    window.onYouTubeIframeAPIReady = () => { prev && prev(); cb(); };
    const s = document.createElement("script");
    s.src = "https://www.youtube.com/iframe_api";
    document.head.appendChild(s);
  };

  const start = (btn) => {
    const opts = { videoId: btn.dataset.yt, startSeconds: Number(btn.dataset.start) || 0 };
    dock.querySelector(".yt-dock-title").textContent = btn.dataset.title;
    dock.hidden = false;
    loadApi(() => {
      if (player) return player.loadVideoById(opts);
      player = new YT.Player("yt-dock-player", {
        width: "100%",
        height: "100%",
        videoId: opts.videoId,
        playerVars: { start: opts.startSeconds, playsinline: 1, rel: 0 },
        events: {
          onReady: (e) => e.target.playVideo(),
          onStateChange: (e) =>
            setPlaying(current, e.data === YT.PlayerState.PLAYING || e.data === YT.PlayerState.BUFFERING),
        },
      });
    });
  };

  buttons.forEach((btn) =>
    btn.addEventListener("click", () => {
      if (btn === current && player && player.getPlayerState) {
        const playing = player.getPlayerState() === YT.PlayerState.PLAYING;
        playing ? player.pauseVideo() : player.playVideo();
        return;
      }
      setPlaying(current, false);
      current = btn;
      setPlaying(btn, true);
      start(btn);
    })
  );

  dock.querySelector(".yt-dock-close").addEventListener("click", () => {
    if (player && player.stopVideo) player.stopVideo();
    dock.hidden = true;
    setPlaying(current, false);
    current = null;
  });
})();
