const search = document.querySelector("search");
const input = search.querySelector("input");
const results = document.querySelector("#results");
const list = results.querySelector("div");
const content = document.querySelector("#content");
let index;

async function loadPosts() {
  const response = await fetch(search.dataset.index);
  if (!response.ok) throw new Error(response.statusText);
  return response.json();
}

async function updateResults() {
  const query = input.value.trim().toLowerCase();
  content.hidden = Boolean(query);
  results.hidden = !query;
  if (!query) return;

  try {
    if (!index) {
      list.textContent = "Searching…";
      index = loadPosts();
    }
    const posts = await index;
    if (query !== input.value.trim().toLowerCase()) return;

    const words = query.split(/\s+/).map(word => word.replace(/^#(?=.)/, ""));
    const matches = posts.filter(post => words.every(word => post.text.includes(word)));
    // Only insert HTML rendered by Hugo. The query never becomes markup.
    list.innerHTML = matches.map(post => post.entry).join("") || "<p>No matching posts.</p>";
  } catch {
    index = undefined;
    list.textContent = "Couldn’t load posts. Try again or clear the search.";
  }
}

search.hidden = false;
input.addEventListener("input", updateResults);
input.addEventListener("keydown", event => {
  if (event.key === "Escape") {
    input.value = "";
    updateResults();
  }
});
window.addEventListener("pageshow", updateResults);
