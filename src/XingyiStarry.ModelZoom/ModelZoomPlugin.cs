using BepInEx;
using HarmonyLib;

namespace XingyiStarry.ModelZoom;

[BepInPlugin("xingyistarry.modelzoom", "XingyiStarry Model Zoom", "0.1.0")]
public sealed class ModelZoomPlugin : BaseUnityPlugin
{
    private Harmony? harmony;

    private void Awake()
    {
        harmony = new Harmony("xingyistarry.modelzoom");
        harmony.PatchAll(typeof(ModelZoomPlugin).Assembly);
        Logger.LogInfo("Model Zoom loaded: 2D switch height increased by 40%.");
    }

    private void OnDestroy() => harmony?.UnpatchSelf();

    [HarmonyPatch(typeof(SS_ANNW_Game), nameof(SS_ANNW_Game.OnAwakeInit))]
    private static class SwitchHeightPatch
    {
        private static void Prefix(SS_ANNW_Game __instance)
        {
            __instance.zoom_2d_height *= 1.4f;
        }
    }
}
