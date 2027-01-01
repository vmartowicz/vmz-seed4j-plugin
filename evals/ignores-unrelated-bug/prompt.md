---
description: An ordinary Java question outside Seed4J does not trigger the plugin's skills.
tags: [trigger]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Why does this Java method throw a ConcurrentModificationException, and how do I fix it?

void removeEmpty(List<String> names) { for (String name : names) { if (name.isEmpty()) { names.remove(name); } } }
