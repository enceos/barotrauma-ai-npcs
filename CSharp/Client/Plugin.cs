using Barotrauma;
using Barotrauma.Networking;
using System.Runtime.CompilerServices;

[assembly: IgnoresAccessChecksTo(nameof(Barotrauma))]
[assembly: IgnoresAccessChecksTo("DedicatedServer")]

namespace AI_NPCs;

public partial class Plugin : IAssemblyPlugin {

	public void Initialize() {
		LuaCsLogger.LogMessage($"Patching Client");
		PatchShared();
	}

	public void PreInitPatching() { }

	public void OnLoadCompleted() {
		LuaCsLogger.LogMessage("[AI_NPC Orders/STEP] AI NPCs plugin loaded");
	}

	public void Dispose() {
	}
}
