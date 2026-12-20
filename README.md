# SocialVideotor Editor

A .NET 8 Blazor application for creating and editing social-video clips. This
repository is a separate version of the SocialVideotor project; its project
and clip editing, local uploads and FFmpeg processing are a starting point for
a more capable video editor.

## Offline evaluation

`DirectorCut.Eval.sln` targets .NET 8 and uses only the .NET base class library,
with no NuGet packages. It links the existing project, clip, text overlay and
raw-clip models and the in-memory project service. The Blazor host and video
processing are not part of this solution; there are no cloud publishing
adapters in the application. No FFmpeg executables or compiled .NET binaries
are bundled in the repository.

With the .NET 8 SDK installed, restore using the repository as a local package
source to avoid contacting any configured network feeds, then build and run
the evaluation checks:

```sh
dotnet restore DirectorCut.Eval.sln --source .
dotnet build DirectorCut.Eval.sln --no-restore
dotnet run --project tests/DirectorCut.Eval.Tests --no-build
```

The evaluation checks are a console program, not a NuGet-based test framework;
a failing check returns a nonzero exit code.

## Run the web app

The Blazor application is separate from the offline evaluation solution. Its
Fluent UI dependencies must be restored from a configured NuGet source:

```sh
dotnet restore SocialVideotor/SocialVideotor.csproj
dotnet run --project SocialVideotor/SocialVideotor.csproj
```

Open the local address printed by the application in a browser. Use synthetic
media for testing. Upload and rendering require `ffmpeg` and `ffprobe` on the
path, or paths configured under `VideoProcessing` in `appsettings.json`. These
tools are not included in this repository. Their licenses and redistribution
requirements must be considered separately.

## Current limitations

- Projects and clip edits are held in memory and do not survive a restart.
- The clip preview represents settings and overlays; it is not a full
  multi-track video timeline.
- Social platform targets describe export choices; direct publication is not
  implemented.
- Uploads use the local application server and local storage. There are no
  cloud-storage integrations or live publishing integrations.
- The app has not been hardened for a public multi-user deployment.

See [ROADMAP.md](ROADMAP.md) for proposed editor milestones.

## License

The application code is licensed under Apache-2.0. Bundled dependencies and
assets have their own licenses; see the packages and asset headers for details.
