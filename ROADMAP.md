# Video editor roadmap

These are proposed milestones, not implemented features. Each is intended to
be a substantial session of at least three hours, but actual time and
eligibility depend on the work performed and the project contact's rules. Finish,
test and review each milestone before moving to the next. Use synthetic media
and keep the application runnable without internet access.

1. **Offline media baseline and test harness.** Resolve availability and
   redistribution of compatible Linux `ffmpeg` and `ffprobe` tools, including
   their licenses, before relying on them. Add synthetic video and audio
   fixtures, a repeatable isolated-cache build, and automated checks of upload,
   probing, clip processing and browser flows. Document reproducible setup and
   limitations. Completion: a fresh offline workspace can build and process
   the fixtures, or reports an actionable missing-tool error.
2. **Frame-accurate timeline model.** Design rational time and frame-rate
   representations, media and track models, clip boundaries and validation.
   Handle mixed frame rates and rounding explicitly. Completion: automated
   boundary, conversion and long-duration tests demonstrate stable timing
   without accumulated floating-point drift.
3. **Non-destructive editing.** Implement trim, split, move and delete as
   reversible operations over the timeline, with undo/redo and clear invalid
   operation feedback. Connect these to a usable editor interface. Completion:
   tests cover repeated edits, boundary cases and undo/redo sequences while
   confirming source media remains unchanged.
4. **Project persistence and recovery.** Save and reopen timeline state,
   metadata and media references with an explicit versioned format. Add
   interrupted-save recovery, missing-media diagnostics and migration behavior.
   Completion: projects round-trip across restarts and simulated failed saves
   do not silently discard the last valid project.
5. **Multiple tracks and audio.** Add video and audio tracks, clip ordering,
   overlap handling, volume controls and a small set of explicit transitions.
   Make track operations visible and editable. Completion: tests cover
   synchronization, overlap rules and representative multi-track projects.
6. **Titles and manual captions.** Add timed text overlays, title styling and
   manually entered or imported captions, with editable placement and duration.
   Completion: projects retain these elements after reopening and timing and
   text edge cases are covered by tests.
7. **Preview and framing.** Add landscape, portrait and square presets, crop
   and positioning controls, and a responsive preview reflecting the timeline.
   Completion: tests exercise aspect-ratio changes and crop bounds, and a
   documented browser review verifies representative projects.
8. **Render-plan compiler.** Translate validated projects into an explicit,
   inspectable render plan with deterministic ordering, timing and diagnostics
   for missing media or unsupported operations. Completion: golden and boundary
   tests cover clip edits, tracks, transitions, overlays and mixed frame rates.
9. **Local rendering jobs.** Execute supported render plans using the verified
   local media tools; add progress, cancellation, failure reporting and safe
   temporary-file handling. Completion: generated fixtures are rendered and
   probed to verify duration, dimensions and expected audio/video streams.
10. **Export profiles and publishing simulation.** Provide configurable local
    export profiles for YouTube, Vimeo and social formats, plus a mock publishing
    adapter with visible progress and failure/retry behavior. Exercise an
    end-to-end edit, save, reopen and export journey. Completion: tests verify
    profile settings and simulated publishing without network access or real
    accounts. Live publication requires a later online integration and approval.
