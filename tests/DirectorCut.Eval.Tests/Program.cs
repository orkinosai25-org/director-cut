using System.Text.Json;
using SocialVideotor.Models;
using SocialVideotor.Services;

static void Check(bool condition, string message)
{
    if (!condition)
    {
        throw new InvalidOperationException(message);
    }
}

var service = new ProjectService();
var project = service.CreateProject("Evaluation", "video.mp4");
Check(service.GetProject(project.Id) == project, "Created project was not found.");
Check(project.Status == ProjectStatus.Draft, "New projects should start as drafts.");

var clip = new VideoClip { Title = "Opening", StartTime = 2, EndTime = 9 };
clip.TextTiles.Add(new TextTile { Text = "Hello", StartTime = 2, EndTime = 4 });
service.AddClipToProject(project.Id, clip);
Check(project.Clips.Count == 1 && clip.Duration == 7, "Clip or duration was not preserved.");

var replacement = new VideoClip { Id = clip.Id, Title = "Edited", StartTime = 3, EndTime = 8 };
service.UpdateClip(project.Id, replacement);
Check(project.Clips.Single().Title == "Edited" && project.Clips.Single().Duration == 5,
    "Clip update failed.");

project.TargetPlatforms.Add(SocialPlatform.YouTube);
var restored = JsonSerializer.Deserialize<VideoProject>(JsonSerializer.Serialize(project));
Check(restored?.Clips.Single().Title == "Edited" && restored.TargetPlatforms.Single() == SocialPlatform.YouTube,
    "Project serialization did not preserve the clip and platform.");

var rawClip = new RawClip { StartTimeSeconds = 1.5, EndTimeSeconds = 4.5 };
Check(rawClip.DurationSeconds == 3, "Raw clip duration is incorrect.");
service.RemoveClip(project.Id, clip.Id);
Check(project.Clips.Count == 0, "Clip removal failed.");
service.DeleteProject(project.Id);
Check(service.GetProject(project.Id) is null, "Project deletion failed.");

Console.WriteLine("DirectorCut offline evaluation checks passed.");
