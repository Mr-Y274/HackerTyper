/* HackerTyper cross-window bridge — pure theatrical sync */
(function (global) {
  const HOSTS = [
    { id: "gateway", name: "gateway.lab", ip: "10.0.0.1" },
    { id: "dc01", name: "dc01.corp.local", ip: "10.0.0.10" },
    { id: "filesrv", name: "filesrv01", ip: "10.0.0.42" },
    { id: "jump", name: "jumpbox", ip: "10.0.0.77" },
  ];

  function post(payload) {
    try {
      if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.ht) {
        window.webkit.messageHandlers.ht.postMessage(payload);
      }
    } catch (_) { /* browser preview */ }
  }

  function broadcastAccessGranted(hostId, ok) {
    const host = HOSTS.find((h) => h.id === hostId) || { id: hostId, name: hostId, ip: "?" };
    const payload = {
      type: "accessGranted",
      hostId: host.id,
      host: host.name,
      ip: host.ip,
      ok: !!ok,
      ts: Date.now(),
    };
    // Caller applies locally; this only syncs other windows via native
    post(payload);
  }

  function broadcastStatus(text) {
    const payload = { type: "status", text: String(text || ""), ts: Date.now() };
    post(payload);
  }

  // Native → this window
  global.__htEvent = function (evt) {
    if (!evt || typeof evt !== "object") return;
    if (typeof global.__htOnEvent === "function") {
      try { global.__htOnEvent(evt); } catch (_) {}
    }
  };

  global.HT = {
    HOSTS,
    post,
    broadcastAccessGranted,
    broadcastStatus,
  };
})(window);
