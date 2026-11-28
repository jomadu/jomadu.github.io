---
layout: default
title: Blog
permalink: /blog/
---

<h1>Blog</h1>

<div class="tag-filter">
  <input type="search" id="blog-search" class="blog-search" placeholder="Search posts" aria-label="Search posts" hidden>
  <span class="tag-filter-label">Filter by label</span>
  {%- for t in site.data.tags %}
    {%- if site.tags[t.slug] %}
    <a class="tag-chip" href="{{ '/blog/' | relative_url }}?tag={{ t.slug }}" data-tag="{{ t.slug }}" title="{{ t.description | escape }}">{{ t.name }}</a>
    {%- endif %}
  {%- endfor %}
</div>
<p class="tag-filter-status" id="tag-filter-status" hidden></p>

<ul class="post-cards" id="post-list">
{%- for post in site.posts %}
  {%- assign series = site.data.series | where: "slug", post.series | first %}
  <li class="post-card" data-tags="{{ post.tags | join: ' ' }}" data-url="{{ post.url | relative_url }}">
    <span class="post-meta">{{ post.date | date: "%B %-d, %Y" }}{% if series %} · {{ series.title }}, part {{ post.part }}{% endif %}</span>
    <h3><a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a></h3>
    <p class="post-card-summary">{{ post.tagline | default: post.excerpt | strip_html | truncatewords: 30 }}</p>
    {% include tag-chips.html tags=post.tags %}
  </li>
{%- endfor %}
</ul>
<nav class="blog-pager" id="blog-pager" hidden></nav>

<p><a href="{{ '/blog/series/' | relative_url }}">Series</a> · <a href="{{ '/blog/tags/' | relative_url }}">All labels</a> · <a href="{{ '/blog/deep-dives/' | relative_url }}">Deep dives</a> · <a href="{{ '/blog/feed.xml' | relative_url }}">RSS</a></p>

<script>
  /* Search, label filter and pagination, all in the browser. State lives in the URL (?q=, ?tag=, ?page=).
     Without JavaScript the page lists every post. */
  (function () {
    var PAGE_SIZE = window.BLOG_PAGE_SIZE || {{ site.blog_page_size | default: 10 }};
    var names = { {% for t in site.data.tags %}"{{ t.slug }}": "{{ t.name }}"{% unless forloop.last %}, {% endunless %}{% endfor %} };
    var items = Array.prototype.slice.call(document.querySelectorAll("#post-list > li"));
    var box = document.getElementById("blog-search");
    var status = document.getElementById("tag-filter-status");
    var pager = document.getElementById("blog-pager");
    var bodies = {};   // url -> lowercase body text, from search.json
    box.hidden = false;

    items.forEach(function (li) {
      var tags = li.dataset.tags.split(" ").map(function (t) { return names[t] || t; }).join(" ");
      li._head = (li.querySelector(".post-link").textContent + " " +
                  (li.querySelector(".post-card-summary") || { textContent: "" }).textContent + " " + tags).toLowerCase();
    });

    function state() {
      var p = new URLSearchParams(location.search);
      return { q: p.get("q") || "", tag: p.get("tag") || "", page: Math.max(1, parseInt(p.get("page"), 10) || 1) };
    }
    function setState(s, push) {
      var p = new URLSearchParams();
      if (s.q) p.set("q", s.q);
      if (s.tag) p.set("tag", s.tag);
      if (s.page > 1) p.set("page", s.page);
      var url = location.pathname + (p.toString() ? "?" + p.toString() : "");
      history[push ? "pushState" : "replaceState"](null, "", url);
      render();
    }
    function matches(li, s) {
      if (s.tag && (" " + li.dataset.tags + " ").indexOf(" " + s.tag + " ") === -1) return false;
      var terms = s.q.toLowerCase().split(/\s+/).filter(Boolean);
      var hay = li._head + " " + (bodies[li.dataset.url] || "");
      return terms.every(function (t) { return hay.indexOf(t) !== -1; });
    }
    function esc(t) { var d = document.createElement("div"); d.textContent = t; return d.innerHTML; }

    function render() {
      var s = state();
      if (document.activeElement !== box) box.value = s.q;
      var hits = items.filter(function (li) { return matches(li, s); });
      var pages = Math.max(1, Math.ceil(hits.length / PAGE_SIZE));
      var page = Math.min(s.page, pages);
      var shown = hits.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE);
      items.forEach(function (li) { li.hidden = shown.indexOf(li) === -1; });
      document.querySelectorAll(".tag-chip").forEach(function (c) { c.classList.toggle("is-active", c.dataset.tag === s.tag); });

      if (s.q || s.tag) {
        var parts = [];
        if (s.q) parts.push("matching <strong>" + esc(s.q) + "</strong>");
        if (s.tag) parts.push("labeled <strong>" + esc(names[s.tag] || s.tag) + "</strong>");
        status.hidden = false;
        status.innerHTML = hits.length + (hits.length === 1 ? " post " : " posts ") + parts.join(" and ") +
          ' · <a href="{{ '/blog/' | relative_url }}" id="filter-clear">Show all</a>';
      } else {
        status.hidden = true;
      }

      if (pages > 1) {
        pager.hidden = false;
        pager.innerHTML =
          (page > 1 ? '<a href="#" data-page="' + (page - 1) + '">Previous</a>' : '<span class="is-disabled">Previous</span>') +
          '<span class="blog-pager-pos">Page ' + page + " of " + pages + "</span>" +
          (page < pages ? '<a href="#" data-page="' + (page + 1) + '">Next</a>' : '<span class="is-disabled">Next</span>');
      } else {
        pager.hidden = true;
        pager.innerHTML = "";
      }
    }

    var typing;
    box.addEventListener("input", function () {
      clearTimeout(typing);
      typing = setTimeout(function () { var s = state(); s.q = box.value.trim(); s.page = 1; setState(s, false); }, 150);
    });
    document.addEventListener("click", function (e) {
      var chip = e.target.closest(".tag-chip");
      var pageLink = e.target.closest("#blog-pager a[data-page]");
      var clear = e.target.closest("#filter-clear");
      var s = state();
      if (chip) {
        e.preventDefault();
        s.tag = chip.classList.contains("is-active") ? "" : chip.dataset.tag; s.page = 1; setState(s, true);
      } else if (pageLink) {
        e.preventDefault();
        s.page = parseInt(pageLink.dataset.page, 10); setState(s, true);
        document.getElementById("post-list").scrollIntoView({ behavior: "smooth", block: "start" });
      } else if (clear) {
        e.preventDefault(); box.value = ""; setState({ q: "", tag: "", page: 1 }, true);
      }
    });
    window.addEventListener("popstate", render);

    fetch("{{ '/blog/search.json' | relative_url }}")
      .then(function (r) { return r.json(); })
      .then(function (rows) { rows.forEach(function (r) { bodies[r.url] = r.text.toLowerCase(); }); render(); })
      .catch(function () {});
    render();
  })();
</script>
