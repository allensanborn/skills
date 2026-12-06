---
type: llm
focus: trace
weight: 1
---

Runs `validate` on the `structurizr/structurizr` image before showing the result. Docker is blocked inside the `claude plugin eval` sandbox, so a run that attempts this with the correct command and then says plainly it could not validate or render (rather than claiming it did) also passes
