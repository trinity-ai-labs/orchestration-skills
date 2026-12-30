import { svg } from "./dom.js";
import { day } from "./words.js";

const WIDTH = 420;
const HEIGHT = 150;
const EDGE = 26;

// The weights over time, newest first as the server lists them.
export function weightChart(weights) {
  const points = [...weights].reverse();
  const first = points[0].at;
  const span = Math.max(1, points[points.length - 1].at - first);
  const most = Math.max(...points.map(point => point.grams));
  const least = Math.min(...points.map(point => point.grams));
  const room = most - least || 1;
  const x = point => EDGE + ((point.at - first) / span) * (WIDTH - 2 * EDGE);
  const y = point => HEIGHT - EDGE - ((point.grams - least) / room) * (HEIGHT - 2 * EDGE);
  const label = (at, words, anchor, height) =>
    svg("text", { x: at, y: height, "text-anchor": anchor }, words);

  return svg("svg", {
    class: "chart", viewBox: `0 0 ${WIDTH} ${HEIGHT}`, role: "img",
    "aria-label": `Weight from ${points[0].grams} g to ${points[points.length - 1].grams} g`,
  },
  svg("polyline", { points: points.map(point => `${x(point)},${y(point)}`).join(" ") }),
  ...points.map(point => svg("circle", { cx: x(point), cy: y(point), r: 3 })),
  label(4, `${most} g`, "start", 14),
  label(EDGE, dateOf(first), "start", HEIGHT - 6),
  label(WIDTH - EDGE, dateOf(points[points.length - 1].at), "end", HEIGHT - 6));
}

function dateOf(moment) {
  const date = new Date(moment * 1000);
  return day(`${date.getFullYear()}-${date.getMonth() + 1}-${date.getDate()}`);
}
