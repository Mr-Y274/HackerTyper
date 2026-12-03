/* HackerTyper cross-window bridge — pure theatrical sync */
(function (global) {
  const HOSTS = [
    { id: "gateway", name: "gateway.lab", ip: "10.0.0.1" },
    { id: "dc01", name: "dc01.corp.local", ip: "10.0.0.10" },
    { id: "filesrv", name: "filesrv01", ip: "10.0.0.42" },
    { id: "jump", name: "jumpbox", ip: "10.0.0.77" },
    { id: "web01", name: "web01.corp.local", ip: "10.0.1.12" },
    { id: "db01", name: "db01.corp.local", ip: "10.0.1.20" },
    { id: "ci", name: "ci.builder.lab", ip: "10.0.1.33" },
    { id: "vpn", name: "vpn.edge.lab", ip: "10.0.0.5" },
    { id: "mail", name: "mail.corp.local", ip: "10.0.1.45" },
    { id: "print", name: "printsrv", ip: "10.0.1.50" },
    { id: "cam01", name: "cam-lobby", ip: "10.0.2.8" },
    { id: "nas", name: "nas01", ip: "10.0.2.15" },
    { id: "iot01", name: "thermostat-3", ip: "10.0.2.40" },
    { id: "dev01", name: "dev-laptop-a", ip: "10.0.3.11" },
    { id: "dev02", name: "dev-laptop-b", ip: "10.0.3.12" },
    { id: "k8s", name: "k8s-master", ip: "10.0.4.2" },
    { id: "redis", name: "redis-cache", ip: "10.0.4.9" },
    { id: "backup", name: "backup-vault", ip: "10.0.5.3" },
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
    post(payload);
  }

  function broadcastStatus(text) {
    post({ type: "status", text: String(text || ""), ts: Date.now() });
  }

  /** First character typed into a Terminal pane arms the whole theatrical session. */
  function broadcastSessionStarted() {
    post({ type: "sessionStarted", ts: Date.now() });
  }

  /** Theatrical access outcome: ~40% GRANTED, ~60% DENIED. */
  function rollAccessOk() {
    return Math.random() < 0.4;
  }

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
    broadcastSessionStarted,
    rollAccessOk,
  };
})(window);
