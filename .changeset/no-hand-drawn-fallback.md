---
"allensanborn-skills": patch
---

drawing-c4-diagrams: when Structurizr's renderer can't run, the skill hands over the DSL and stops. It no longer falls back to a hand-written SVG, HTML page, or drawing script. A new eval case covers a request that never says C4 or Structurizr.
