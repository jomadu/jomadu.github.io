---
layout: default
title: Series
permalink: /blog/series/
---

<h1>Series</h1>

<ul>
{%- for s in site.data.series %}
  <li><a href="{{ '/blog/series/' | append: s.slug | append: '/' | relative_url }}">{{ s.title }}</a>: {{ s.tagline }}</li>
{%- endfor %}
</ul>
