---
layout: page
title: Kategorier
description: Bla i populære iPhone-apper i Norge etter kategori – spill, økonomi, reise, helse, sport og mer.
permalink: /kategorier/
---
{% for c in site.data.categories %}
- [{{ c[1].name }}]({{ '/kategori/' | append: c[0] | append: '/' | relative_url }}) ({{ c[1].apps.size }} apper)
{%- endfor %}
