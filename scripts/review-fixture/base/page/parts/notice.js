// The one line under the header that says how something went.

const line = document.querySelector(".notice");
let clearing;

export function say(words) {
  show(words, false);
  clearing = setTimeout(quiet, 6000);
}

export function warn(words) {
  show(words, true);
}

export function quiet() {
  clearTimeout(clearing);
  line.textContent = "";
}

function show(words, bad) {
  quiet();
  line.classList.toggle("bad", bad);
  line.textContent = words;
}
