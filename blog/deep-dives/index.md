---
layout: default
title: Deep dives
permalink: /blog/deep-dives/
---

<h1>Deep dives</h1>

<p>Longer technical pieces that go deeper than a series post.</p>

{%- assign dives = site.deep_dives | sort: "date" | reverse %}
{%- if dives.size == 0 %}
<p>None are published yet.</p>
{%- else %}
<ul class="post-cards">
{%- for d in dives %}
  {%- assign series = site.data.series | where: "slug", d.series | first %}
  <li class="post-card">
    <span class="post-meta">{{ d.date | date: "%B %-d, %Y" }}{% if series %} · {{ series.title }}{% endif %}</span>
    <h3><a class="post-link" href="{{ d.url | relative_url }}">{{ d.title | escape }}</a></h3>
    {%- if d.reader %}<p class="post-card-summary">A deep dive {{ d.reader }}.</p>{% endif %}
    {% include tag-chips.html tags=d.tags %}
  </li>
{%- endfor %}
</ul>
{%- endif %}
