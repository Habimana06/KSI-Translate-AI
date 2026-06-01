using UnityEngine;

/// <summary>
/// Receives messages from the host app. Wire this to your Flutter ↔ Unity integration:
/// - flutter_unity_widget postMessage, or
/// - Android/iOS native forwarding from MethodChannel.
/// </summary>
public class FlutterUnityBridge : MonoBehaviour
{
    [SerializeField] SignSequenceController sequence;

    void Start()
    {
        if (sequence == null)
            sequence = FindObjectOfType<SignSequenceController>();
    }

    /// <summary>Called from native: UnitySendMessage(gameObject, "OnFlutterMessage", json)</summary>
    public void OnFlutterMessage(string json)
    {
        if (sequence == null) return;
        sequence.PlayFromJson(json);
    }
}
