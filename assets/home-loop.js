// The homepage's stage: three AIs take turns over one vault, in one flow with nothing to choose. Claude files a note
// and a task, ChatGPT finds them, a local model ticks the task off; then it starts again. The round button pauses.
// It plays only while it is on screen. With reduce-motion, or a screen slow to redraw, nothing plays: the three turns
// show together as one thread, over the vault as the last one leaves it. Without this script the page shows the first
// turn's last frame.
(function () {
  var stage = document.querySelector(".stage");
  if (!stage) return;
  var you = stage.querySelector(".you"), it = stage.querySelector(".it"), who = stage.querySelector(".who"), txt = stage.querySelector(".txt");
  var pause = stage.querySelector(".pause");
  var still = matchMedia("(prefers-reduced-motion: reduce), (update: slow)");
  // each scene: who is talking, what is said, the vault before and after, and whether a note comes down
  var scenes = [
    { who: "Claude", you: you.textContent, it: txt.textContent, before: "before", after: "landed", drop: true },
    { who: "ChatGPT", you: "What did I say about the garden?",
      it: "The seed library box goes by the garden gate. Still open: ask Maya about hosting.", before: "landed", after: "found" },
    { who: "Local model, on your own machine", you: "Maya said yes. Tick that off.",
      it: "Done. “Ask Maya about hosting” is ticked off.", before: "landed", after: "done" }
  ];
  // The chat keeps the height of its tallest scene, at any width: each scene is also laid out unseen in the same
  // place, so nothing below moves when the scene changes. (When nothing may move, these copies are the thread that shows.)
  var live = stage.querySelector(".scene"), sizers = [];
  scenes.forEach(function (s) {
    var sizer = live.cloneNode(true);
    sizer.classList.add("sizer");
    sizer.setAttribute("aria-hidden", "true");
    sizers.push(sizer);
    sizer.querySelector(".you").textContent = s.you;
    sizer.querySelector(".who").textContent = s.who;
    sizer.querySelector(".txt").textContent = s.it;
    live.parentNode.appendChild(sizer);
  });
  var WORD = 42;                 // ms between words, the same as the stylesheet's step
  var turn = 0, at = 0, paused = false, seen = false;

  function words(el, s) {        // the sentence as words that arrive one after another (the stylesheet times them)
    el.textContent = "";
    var list = s.split(" ");
    list.forEach(function (w, i) {
      var sp = document.createElement("span");
      sp.className = "w"; sp.style.setProperty("--i", i); sp.textContent = i < list.length - 1 ? w + " " : w;
      el.appendChild(sp);
    });
    return list.length;
  }
  function wait(ms, mine) {      // resolves only if no other scene has started since
    return new Promise(function (ok) { setTimeout(function () { if (mine === turn) ok(); }, ms); });
  }
  function show(i) {             // a scene's last frame, at once
    var s = scenes[i];
    turn++; at = i;
    stage.classList.remove("dropping");
    words(you, s.you); who.textContent = s.who; words(txt, s.it);
    you.classList.add("typed"); it.classList.add("typed");
    stage.dataset.vault = s.after;
  }
  async function play(i) {
    var mine = ++turn, s = scenes[i];
    at = i;
    stage.classList.remove("dropping");
    you.classList.remove("typed"); it.classList.remove("typed");
    stage.dataset.vault = s.before;
    var n = words(you, s.you); who.textContent = s.who; var m = words(txt, s.it);
    await wait(350, mine);
    you.classList.add("typed");
    await wait(500 + n * WORD, mine);
    if (s.drop) { stage.classList.add("dropping"); await wait(1250, mine); }
    stage.dataset.vault = s.after;
    await wait(500, mine);
    it.classList.add("typed");
    await wait(2600 + m * WORD, mine);
    play((i + 1) % scenes.length);
  }
  function running() { return seen && !paused && !still.matches && !document.hidden; }
  // nothing may move: every turn at once, as one thread, and the vault as the last turn leaves it
  function together(on) {
    stage.classList.toggle("all", on);
    sizers.forEach(function (s) { if (on) s.removeAttribute("aria-hidden"); else s.setAttribute("aria-hidden", "true"); });
    if (on) { turn++; stage.classList.remove("dropping"); stage.dataset.vault = scenes[scenes.length - 1].after; }
  }
  function resume() { if (still.matches) return; if (running()) play((at + 1) % scenes.length); else show(at); }

  pause.addEventListener("click", function () {
    paused = !paused;
    pause.classList.toggle("is-paused", paused);
    pause.setAttribute("aria-label", paused ? "Play" : "Pause");
    resume();
  });
  function fit() { pause.hidden = still.matches; together(still.matches); resume(); }
  still.addEventListener("change", fit);
  document.addEventListener("visibilitychange", resume);
  new IntersectionObserver(function (e) {
    var now = e[e.length - 1].isIntersecting;
    if (now === seen) return;
    seen = now;
    if (still.matches) return;
    if (seen && running()) play(0); else show(at);
  }, { threshold: 0.35 }).observe(stage);
  pause.hidden = still.matches;
  together(still.matches);

  // The applet's recording, further down: it plays while it is on screen, and never when motion isn't welcome.
  // A press (or Enter or Space) pauses it, and starts it again.
  var clip = document.querySelector(".see-loop"), clipSeen = false, clipHeld = false;
  // With reduce-motion it stays still until pressed: a press is the reader asking for it.
  function clipFit() { if (clipSeen && !document.hidden && (still.matches ? clipHeld : !clipHeld)) { var p = clip.play(); if (p) p.catch(function () {}); } else clip.pause(); }
  if (clip) {
    new IntersectionObserver(function (e) { clipSeen = e[e.length - 1].isIntersecting; clipFit(); }, { threshold: 0.4 }).observe(clip);
    still.addEventListener("change", function () { clipHeld = false; clipFit(); });
    document.addEventListener("visibilitychange", clipFit);
    var hold = function () { clipHeld = !clipHeld; clipFit(); };
    clip.addEventListener("click", hold);
    clip.addEventListener("keydown", function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); hold(); } });
  }
})();
