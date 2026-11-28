---
layout: default
title: Series
permalink: /blog/series/
---

<h1>Series</h1>

<ul>
{%- for s in site.data.series %}
  {%- assign latest = site.posts | where: "series", s.slug | first %}
  <li><a href="{{ '/blog/series/' | append: s.slug | append: '/' | relative_url }}">{{ s.title }}</a>: {{ s.tagline }}{% if latest %} <span class="post-meta">Updated {{ latest.date | date: "%B %-d, %Y" }}</span>{% endif %}</li>
{%- endfor %}
</ul>
