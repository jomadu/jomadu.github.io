---
layout: default
title: Labels
permalink: /blog/tags/
---

<h1>Labels</h1>

<table class="label-index">
  <thead>
    <tr><th>Label</th><th>Description</th></tr>
  </thead>
  <tbody>
  {%- for t in site.data.tags %}
    {%- assign posts = site.tags[t.slug] %}
    {%- if posts %}
    <tr id="{{ t.slug }}">
      <td><a class="tag-chip" href="{{ '/blog/' | relative_url }}?tag={{ t.slug }}" data-tag="{{ t.slug }}">{{ t.name }}</a> <span class="label-index-count">{{ posts.size }}</span></td>
      <td>{{ t.description }}</td>
    </tr>
    {%- endif %}
  {%- endfor %}
  </tbody>
</table>
