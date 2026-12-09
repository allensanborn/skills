---
"allensanborn-skills": minor
---

drawing-c4-diagrams: every PNG and SVG now comes from Structurizr's own renderer (`export -workspace` from the pinned `-playwright` image, or `local` then `export -url` for a saved manual layout). The skill never renders images with PlantUML, Graphviz or Mermaid, not even as a fallback: if that renderer can't run, it says so and stops. The PlantUML image pin and fallback pipeline are gone.
