LiDAR Applied Physics – iOS Toy Model

A minimal iOS demonstration of Apple LiDAR–based scene understanding using ARKit + RealityKit, framed from first-principles physics through to practical spatial computation.
The project reconstructs real-world geometry and derives floor area / spatial metrics from AR mesh data as a proof-of-concept.

⸻

Overview

This app uses the iPhone’s LiDAR sensor to:
	•	Reconstruct the physical environment as a classified triangle mesh
	•	Transform local mesh geometry into world space
	•	Filter surfaces by semantic classification (e.g. floor)
	•	Compute geometric properties (area, distances) from first principles

The intent is educational and exploratory, not survey-grade accuracy.

⸻

Core Concepts
	•	LiDAR (Time-of-Flight): Depth inferred from emitted light pulse return times
	•	ARKit: Hardware access, tracking, scene reconstruction, mesh classification
	•	RealityKit: Scene graph, anchoring, rendering, interaction
	•	Transforms: 4×4 homogeneous matrices for local → world coordinate mapping
	•	Geometry: Triangle-based mesh accumulation for area calculation

  Key flow:
	1.	ARKit updates mesh anchors
	2.	Mesh faces classified (floor, wall, etc.)
	3.	Local face vertices transformed into world space
	4.	Triangle areas accumulated for metrics

  Requirements
	•	iPhone or iPad with LiDAR sensor
	•	iOS 17+
	•	Xcode 15+
	•	Device deployment (simulator not supported)

  Limitations
	•	Consumer LiDAR ≠ survey-grade accuracy
	•	Mesh density decreases with distance and low reflectivity
	•	Classification noise at edges and door frames
	•	Tracking drift in large or open spaces
	•	Heuristic filtering required for reliable floor segmentation
