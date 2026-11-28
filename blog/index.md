---
layout: default
title: Blog
permalink: /blog/
---

<h1>Blog</h1>

<ul class="post-list">
{%- for post in site.posts %}
  {%- assign series = site.data.series | where: "slug", post.series | first %}
  <li>
    <span class="post-meta">{{ post.date | date: "%B %-d, %Y" }}{% if series %} · {{ series.title }}, part {{ post.part }}{% endif %}</span>
    <h3><a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a></h3>
  </li>
{%- endfor %}
</ul>

<p><a href="{{ '/blog/series/' | relative_url }}">Series</a> · <a href="{{ '/blog/deep-dives/' | relative_url }}">Deep dives</a> · <a href="{{ '/blog/feed.xml' | relative_url }}">RSS</a></p>
