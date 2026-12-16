# SocialVideotor Editor

A .NET 8 Blazor application for creating and editing social-video clips. This
repository is a separate version of the SocialVideotor project; its project
and clip editing, local uploads and FFmpeg processing are a starting point for
a more capable video editor.

## Run offline

The .NET 8 SDK is required. NuGet packages used by the app are included in
`offline-packages`; `NuGet.Config` restricts restore to that directory.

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
