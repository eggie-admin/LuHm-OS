"use strict";

const $ = id => document.getElementById(id);
const lanes = ["close", "mid", "far"];
const angles = [0, 45, 90, 135, 180, 225, 270, 315];
const state = {x: 0, z: 0, y: 0};
let manifest = null;
let imageVersion = 0;
let pdfVersion = 0;
let pdfLibrary;

function cellPath(value) {
  return typeof value === "string" && value !== "OPEN" &&
    /^(?!\/)(?!.*(?:^|\/)\.\.?\/)[a-zA-Z0-9_./-]+\.(?:png|jpe?g|webp)$/i.test(value)
    ? value : null;
}

function validManifest(data) {
  return data && JSON.stringify(data.xDegrees) === JSON.stringify(angles) &&
    JSON.stringify(data.zRows) === JSON.stringify([1, 2, 3, 4, 5, 6, 7, 8]) &&
    lanes.every(lane => Array.isArray(data.lanes?.[lane]) &&
      data.lanes[lane].length === 8 &&
      data.lanes[lane].every(row => Array.isArray(row) && row.length === 8 &&
        row.every(value => value === "OPEN" || cellPath(value))));
}

function label(x, z, y) {
  return `X ${String(angles[x]).padStart(3, "0")}° · Z ${z + 1} · Y ${lanes[y]}`;
}

function update() {
  $("xSlider").value = angles[state.x];
  $("xValue").textContent = `${String(angles[state.x]).padStart(3, "0")}°`;
  $("zValue").textContent = `${state.z + 1} / 8`;
  $("yValue").textContent = lanes[state.y];
  const selected = label(state.x, state.z, state.y);
  const plate = $("plate");
  const status = $("plateStatus");
  const version = ++imageVersion;
  plate.hidden = true;
  plate.removeAttribute("src");
  const path = manifest && cellPath(manifest.lanes[lanes[state.y]][state.z][state.x]);
  status.hidden = false;
  status.textContent = manifest ? `OPEN · ${selected}` : `Manifest unavailable · ${selected}`;
  if (path) {
    status.textContent = `Loading · ${selected}`;
    const image = new Image();
    image.onload = () => {
      if (version !== imageVersion) return;
      plate.src = image.src;
      plate.alt = `Model plate: ${selected}`;
      plate.hidden = false;
      status.hidden = true;
    };
    image.onerror = () => {
      if (version === imageVersion) status.textContent = `Plate unavailable · ${selected}`;
    };
    image.src = path;
  }
  const grid = $("grid");
  grid.replaceChildren();
  for (let z = 0; z < 8; z++) {
    for (let x = 0; x < 8; x++) {
      const button = document.createElement("button");
      const present = manifest && cellPath(manifest.lanes[lanes[state.y]][z][x]);
      button.type = "button";
      button.textContent = present ? "PLATE" : "OPEN";
      button.classList.toggle("present", Boolean(present));
      button.setAttribute("aria-label", `${label(x, z, state.y)} · ${present ? "plate" : "OPEN"}`);
      button.setAttribute("aria-pressed", String(x === state.x && z === state.z));
      button.addEventListener("click", () => { state.x = x; state.z = z; update(); });
      grid.append(button);
    }
  }
}

function loadPdfLibrary() {
  if (!pdfLibrary) {
    pdfLibrary = new Promise((resolve, reject) => {
      const script = document.createElement("script");
      script.src = "https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.min.js";
      script.onload = () => {
        if (!window.pdfjsLib) return reject(new Error("PDF.js unavailable"));
        window.pdfjsLib.GlobalWorkerOptions.workerSrc =
          "https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.worker.min.js";
        resolve(window.pdfjsLib);
      };
      script.onerror = () => reject(new Error("PDF.js unavailable"));
      document.head.append(script);
    }).catch(error => { pdfLibrary = null; throw error; });
  }
  return pdfLibrary;
}

async function showPdf(source) {
  const version = ++pdfVersion;
  const status = $("pdfStatus");
  const container = $("pdfPages");
  container.replaceChildren();
  status.textContent = "Loading PDF.js and the draft PDF…";
  try {
    const library = await loadPdfLibrary();
    const data = source instanceof File ? {data: await source.arrayBuffer()} : source;
    const pdf = await library.getDocument(data).promise;
    if (pdf.numPages < 3) throw new Error("The draft must have at least three pages.");
    const pages = document.createDocumentFragment();
    for (let number = 1; number <= 3; number++) {
      const page = await pdf.getPage(number);
      const base = page.getViewport({scale: 1});
      const viewport = page.getViewport({scale: Math.min(1.5, 1200 / base.width)});
      const figure = document.createElement("figure");
      const caption = document.createElement("figcaption");
      const canvas = document.createElement("canvas");
      caption.textContent = `${["X", "Y", "Z"][number - 1]} axis · page ${number}`;
      canvas.width = Math.ceil(viewport.width);
      canvas.height = Math.ceil(viewport.height);
      await page.render({canvasContext: canvas.getContext("2d"), viewport}).promise;
      figure.append(caption, canvas);
      pages.append(figure);
    }
    if (version !== pdfVersion) return;
    container.replaceChildren(pages);
    status.textContent = "Showing the first three axis pages.";
  } catch (error) {
    if (version !== pdfVersion) return;
    status.textContent = `Unable to render the draft PDF (${error.message}). Check the CDN and file, or choose a local copy.`;
  }
}

$("xSlider").addEventListener("input", event => {
  state.x = angles.indexOf(Number(event.target.value));
  update();
});
document.querySelectorAll("[data-axis]").forEach(button => button.addEventListener("click", () => {
  const axis = button.dataset.axis;
  const max = axis === "y" ? 2 : 7;
  state[axis] = Math.max(0, Math.min(max, state[axis] + Number(button.dataset.step)));
  update();
}));
$("meshTab").addEventListener("click", () => {
  $("meshView").hidden = false;
  $("pagesView").hidden = true;
  $("meshTab").setAttribute("aria-pressed", "true");
  $("pagesTab").setAttribute("aria-pressed", "false");
});
$("pagesTab").addEventListener("click", () => {
  $("meshView").hidden = true;
  $("pagesView").hidden = false;
  $("meshTab").setAttribute("aria-pressed", "false");
  $("pagesTab").setAttribute("aria-pressed", "true");
  if (!pdfVersion) showPdf("Aka-Mesh-XYZ-DRAFT.pdf");
});
$("pdfFile").addEventListener("change", event => {
  const file = event.target.files[0];
  if (file) showPdf(file);
});

update();
fetch("plates.json")
  .then(response => {
    if (!response.ok) throw new Error("Manifest request failed");
    return response.json();
  })
  .then(data => {
    if (!validManifest(data)) throw new Error("Invalid manifest");
    manifest = data;
    $("manifestStatus").textContent = "Grid: OPEN = no plate; PLATE = manifest entry (file availability is checked on selection).";
    update();
  })
  .catch(() => {
    $("manifestStatus").textContent = "Plate manifest unavailable or invalid. Serve the toy over HTTP and check plates.json.";
    update();
  });
