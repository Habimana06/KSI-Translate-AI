using System.Collections;
using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// Attach to the avatar root. Expects an Animator with states named exactly like
/// animation clips (e.g. Muraho, Neza). Transitions should allow smooth cross-fade.
/// </summary>
[RequireComponent(typeof(Animator))]
public class SignSequenceController : MonoBehaviour
{
    [SerializeField] float crossFade = 0.18f;
    [SerializeField] float defaultHold = 0.05f;

    Animator _anim;
    readonly Queue<string> _queue = new();
    Coroutine _runner;

    void Awake()
    {
        _anim = GetComponent<Animator>();
    }

    /// <summary>Entry point for Flutter JSON: {"signs":["Muraho","Neza"]}</summary>
    public void PlayFromJson(string json)
    {
        var msg = JsonUtility.FromJson<SignMessage>(json);
        if (msg?.signs == null) return;
        Enqueue(msg.signs);
    }

    public void Enqueue(IEnumerable<string> signs)
    {
        foreach (var s in signs)
        {
            if (string.IsNullOrWhiteSpace(s)) continue;
            _queue.Enqueue(s.Trim());
        }
        if (_runner == null)
            _runner = StartCoroutine(Run());
    }

    IEnumerator Run()
    {
        while (_queue.Count > 0)
        {
            var name = _queue.Dequeue();
            if (!HasState(name))
            {
                Debug.LogWarning($"[KSI] Missing animator state: {name}");
                yield return null;
                continue;
            }
            _anim.CrossFade(name, crossFade, 0);
            yield return WaitForStateEnd(name);
            yield return new WaitForSeconds(defaultHold);
        }
        _runner = null;
    }

    bool HasState(string stateName)
    {
        int hash = Animator.StringToHash(stateName);
        for (int i = 0; i < _anim.layerCount; i++)
        {
            if (_anim.HasState(i, hash)) return true;
        }
        return false;
    }

    IEnumerator WaitForStateEnd(string stateName)
    {
        int hash = Animator.StringToHash(stateName);
        while (true)
        {
            var st = _anim.GetCurrentAnimatorStateInfo(0);
            if (st.shortNameHash == hash)
            {
                if (st.normalizedTime >= 0.99f && !_anim.IsInTransition(0))
                    break;
            }
            yield return null;
        }
    }

    [System.Serializable]
    class SignMessage
    {
        public string[] signs;
    }
}
