---
layout: home
---
{%- include app-list-style.html -%}
<style type="text/css">
.app-grid { list-style: none; margin: 0 0 10px 0; display: flex; flex-wrap: wrap; }
.app-grid li { width: 120px; margin: 0 12px 16px 0; text-align: center; font-size: 14px; }
.app-grid img { width: 60px; height: 60px; border-radius: 13px; display: block; margin: 0 auto 4px; }
.cat-list, .all-apps { list-style: none; margin: 0 0 20px 0; columns: 3 160px; }
.all-apps { font-size: 14px; }
</style>

<h1>Populære apper i Norge</h1>
<p>
  Finn de mest populære appene i det norske App Store. Se skjermbilder, rating, pris og hva som er nytt,
  og last ned appene til iPhone og iPad.
</p>

{%- assign top = site.data.toplist -%}
{%- if top -%}
<h2>Topp 10 gratis apper akkurat nå</h2>
{% include app-list.html slugs=top.top-free limit=10 numbered=true %}
<p><a href="{{ '/populaere-apper/' | relative_url }}">Se hele topplisten, også betalte apper</a></p>
{%- endif -%}

<h2>Nye apper</h2>
{%- assign newest = site.apps | sort: "published" | reverse -%}
<ul class="app-grid">
{%- for app in newest limit: 12 -%}
  {%- assign data = site.data.apps[app.slug] -%}
  <li>
    <a href="{{ app.url | relative_url }}">
      <img src="{{ data.artworkUrl100 }}" alt="App-ikon for {{ app.title | escape }}" loading="lazy" width="60" height="60" />
      {{ app.title | escape }}
    </a>
  </li>
{%- endfor -%}
</ul>

<h2>Kategorier</h2>
<ul class="cat-list">
{%- for c in site.data.categories -%}
  <li><a href="{{ '/kategori/' | append: c[0] | append: '/' | relative_url }}">{{ c[1].name }}</a> ({{ c[1].apps.size }})</li>
{%- endfor -%}
</ul>

<h2>Alle apper A–Å</h2>
<ul class="all-apps">
{%- for app in site.apps -%}
  <li><a href="{{ app.url | relative_url }}">{{ app.title | escape }}</a></li>
{%- endfor -%}
</ul>
