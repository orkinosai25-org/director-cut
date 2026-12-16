# Video editor roadmap

These are proposed milestones, not implemented features. Each should be
reviewed and tested before the next, with scope adjusted as the editor grows.

1. Establish an offline development baseline, local media fixtures and browser
   tests for the existing editor and processing flow.
2. Design a timeline with explicit frame rates and rational time values; validate
   track and clip boundaries and conversions.
3. Implement non-destructive trim, split and move operations with undo and redo.
4. Persist projects and media references; recover safely after interrupted saves.
5. Add multi-track video and audio editing, including transitions and timing.
6. Add editable titles, text overlays and manually supplied captions.
7. Support aspect-ratio presets, crop controls and responsive preview.
8. Compile and validate a render plan, showing clear diagnostics for unsupported
   operations or missing media.
9. Render and verify local video exports with compatible media tools; track job
   progress and handle errors and cancellation.
10. Add export profiles and a mock publishing interface; test complete
    upload-to-export journeys and preserve live platform integrations for later.
