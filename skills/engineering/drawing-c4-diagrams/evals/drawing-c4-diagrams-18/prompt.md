---
tags: [drawing-c4-diagrams, likec4]
max_turns: 80
timeout_seconds: 1800
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

I want our architecture as an interactive site on GitHub Pages, not PNGs: people should click from the system context into the containers, and step through how a checkout request flows. Can you set that up?

The app is a Django web app with a Postgres database and a Celery worker on Redis; customers buy through it and it charges cards through Stripe.
