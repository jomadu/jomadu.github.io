---
layout: default
title: Labels
permalink: /blog/tags/
---

<h1>Labels</h1>

{%- for t in site.data.tags %}
  {%- assign posts = site.tags[t.slug] %}
  {%- if posts %}
<h2 id="{{ t.slug }}">{{ t.name }}</h2>
<p class="post-meta">{{ t.description }} <a href="{{ '/blog/' | relative_url }}?tag={{ t.slug }}">Filter the blog</a></p>
<ul>
  {%- for post in posts %}
  <li><a href="{{ post.url | relative_url }}">{{ post.title | escape }}</a> <span class="post-meta">{{ post.date | date: "%B %-d, %Y" }}</span></li>
  {%- endfor %}
</ul>
  {%- endif %}
{%- endfor %}
