---
"allensanborn-skills": minor
---

drawing-c4-diagrams: every PNG and SVG now comes from Structurizr's own renderer (`local`, then `export -url` from the pinned `-playwright` image). The skill never renders images with PlantUML, Graphviz or Mermaid, not even as a fallback: if that renderer can't run, it says so and stops. The PlantUML image pin and fallback pipeline are gone.
