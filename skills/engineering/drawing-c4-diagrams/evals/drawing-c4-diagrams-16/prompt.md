---
tags: [drawing-c4-diagrams]
max_turns: 80
timeout_seconds: 1800
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Draw a Kubernetes architecture diagram for a software engineer who understands containers and is new to Kubernetes. Show what happens when a developer runs `kubectl apply -f deployment.yaml` for a Deployment with two replicas. Use one Pod on each worker as the example outcome.

Place kubectl outside the cluster. Inside the cluster, show the control plane and two worker nodes. In the control plane, include the API server, etcd, controller manager, and scheduler. On each worker, show a kubelet, a container runtime, and a Pod containing one application container.

Show these interactions:

- kubectl submits the Deployment to the API server. The API server reads and writes cluster state in etcd.
- Within the controller manager, the Deployment controller watches Deployments and creates a ReplicaSet. The ReplicaSet controller watches ReplicaSets and creates two Pod objects. Both controllers watch and write through the API server.
- The scheduler watches the API server for unassigned Pods and records a node assignment for each Pod through the API server.
- Each kubelet watches the API server for Pods assigned to its node and asks its local container runtime to start their containers.

Produce one diagram. Use short verb phrases to label interactions. Make it clear which components run on each node, which API objects each controller creates, and which container runs inside each Pod. Choose the layout and visual style yourself. Keep the diagram readable at a glance.
