---
layout: default
title: Labels
permalink: /blog/tags/
---

<h1>Labels</h1>

<ul class="label-index">
{%- for t in site.data.tags %}
  {%- assign posts = site.tags[t.slug] %}
  {%- if posts %}
  <li id="{{ t.slug }}">
    <a class="tag-chip" href="{{ '/blog/' | relative_url }}?tag={{ t.slug }}" data-tag="{{ t.slug }}">{{ t.name }}</a>
    <span class="label-index-count">{{ posts.size }} {% if posts.size == 1 %}post{% else %}posts{% endif %}</span>
    <span class="label-index-desc">{{ t.description }}</span>
  </li>
  {%- endif %}
{%- endfor %}
</ul>
