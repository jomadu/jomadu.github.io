---
layout: default
title: Series
permalink: /blog/series/
---

<h1>Series</h1>

<ul class="post-cards">
{%- for s in site.data.series %}
  {%- assign published = site.posts | where: "series", s.slug %}
  {%- assign latest = published | first %}
  <li class="post-card">
    <span class="post-meta">{{ published.size }} of {{ s.parts.size }} parts published{% if latest %} · Updated {{ latest.date | date: "%B %-d, %Y" }}{% endif %}</span>
    <h3><a class="post-link" href="{{ '/blog/series/' | append: s.slug | append: '/' | relative_url }}">{{ s.title }}</a></h3>
    <p class="post-card-summary">{{ s.tagline }}</p>
  </li>
{%- endfor %}
</ul>
