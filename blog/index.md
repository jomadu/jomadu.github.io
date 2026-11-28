---
layout: default
title: Blog
permalink: /blog/
---

<h1>Blog</h1>

<div class="tag-filter">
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
  <li class="post-card" data-tags="{{ post.tags | join: ' ' }}">
    <span class="post-meta">{{ post.date | date: "%B %-d, %Y" }}{% if series %} · {{ series.title }}, part {{ post.part }}{% endif %}</span>
    <h3><a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a></h3>
    <p class="post-card-summary">{{ post.tagline | default: post.excerpt | strip_html | truncatewords: 30 }}</p>
    {% include tag-chips.html tags=post.tags %}
  </li>
{%- endfor %}
</ul>

<p><a href="{{ '/blog/series/' | relative_url }}">Series</a> · <a href="{{ '/blog/tags/' | relative_url }}">All labels</a> · <a href="{{ '/blog/deep-dives/' | relative_url }}">Deep dives</a> · <a href="{{ '/blog/feed.xml' | relative_url }}">RSS</a></p>

<script>
  /* One-click filtering: chips filter the list in place; ?tag=<slug> links work too. */
  (function () {
    var names = { {% for t in site.data.tags %}"{{ t.slug }}": "{{ t.name }}"{% unless forloop.last %}, {% endunless %}{% endfor %} };
    var items = document.querySelectorAll("#post-list > li");
    var status = document.getElementById("tag-filter-status");
    function show(tag) {
      items.forEach(function (li) {
        li.hidden = !!tag && (" " + li.dataset.tags + " ").indexOf(" " + tag + " ") === -1;
      });
      document.querySelectorAll(".tag-chip").forEach(function (c) {
        c.classList.toggle("is-active", c.dataset.tag === tag);
      });
      if (tag) {
        status.hidden = false;
        status.innerHTML = "Showing posts labeled <strong>" + (names[tag] || tag) + "</strong> · <a href=\"{{ '/blog/' | relative_url }}\" id=\"tag-clear\">Show all</a>";
        document.getElementById("tag-clear").addEventListener("click", function (e) {
          e.preventDefault(); history.pushState(null, "", location.pathname); show(null);
        });
      } else {
        status.hidden = true;
      }
    }
    document.addEventListener("click", function (e) {
      var chip = e.target.closest(".tag-chip");
      if (!chip) return;
      e.preventDefault();
      var tag = chip.classList.contains("is-active") ? null : chip.dataset.tag;
      history.pushState(null, "", tag ? "?tag=" + tag : location.pathname);
      show(tag);
    });
    window.addEventListener("popstate", function () {
      show(new URLSearchParams(location.search).get("tag"));
    });
    show(new URLSearchParams(location.search).get("tag"));
  })();
</script>
