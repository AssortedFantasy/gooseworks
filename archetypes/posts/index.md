{{- $today := time.Format "2006-01-02" .Date -}}
---
title: "{{ replace .File.ContentBaseName "-" " " | title }}"
created: {{ $today }}
date: {{ $today }}
draft: true
description: ""
tags: []
---
