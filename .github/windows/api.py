# A made-up Kubernetes API: enough for the app to connect and list pods.
import json
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

COLUMNS = [{"name": n, "type": "string", "priority": 0} for n in ("Name", "Ready", "Status", "Restarts", "Age", "IP", "Node")]
PODS = [("web-5d8f7-abcde", "1/1", "Running"), ("api-7c9b4-fghij", "1/1", "Running"), ("job-x2k4p", "0/1", "CrashLoopBackOff")]


def table(path):
    rows = []
    if "/pods" in path:
        for i, (name, ready, status) in enumerate(PODS):
            meta = {"name": name, "namespace": "shop", "uid": f"u{i}", "creationTimestamp": "2027-01-01T00:00:00Z"}
            rows.append({"cells": [name, ready, status, "0", "5m", f"10.0.0.{i}", "node-1"], "object": {"metadata": meta}})
    return {"kind": "Table", "apiVersion": "meta.k8s.io/v1", "metadata": {"resourceVersion": "1"}, "columnDefinitions": COLUMNS, "rows": rows}


def answer(path):
    """kubectl's own questions, one pod, and lists."""
    path = path.split("?")[0]
    if path == "/version":
        return {"major": "1", "minor": "32", "gitVersion": "v1.32.0"}
    if path == "/api":
        return {"kind": "APIVersions", "versions": ["v1"]}
    if path == "/apis":
        return {"kind": "APIGroupList", "apiVersion": "v1", "groups": []}
    if path == "/api/v1":
        pod = {"name": "pods", "singularName": "pod", "namespaced": True, "kind": "Pod", "verbs": ["get", "list", "watch"], "shortNames": ["po"]}
        return {"kind": "APIResourceList", "groupVersion": "v1", "resources": [pod]}
    for name, _, status in PODS:
        if path.endswith("/pods/" + name):
            box = {"name": "app", "image": "shop/web:1.4", "ports": [{"containerPort": 8080}]}
            state = {"phase": "Running", "podIP": "10.0.0.1", "containerStatuses": [{"name": "app", "ready": True, "restartCount": 0, "image": box["image"], "state": {"running": {}}}]}
            meta = {"name": name, "namespace": "shop", "uid": "u0", "creationTimestamp": "2027-01-01T00:00:00Z", "labels": {"app": "web"}}
            return {"kind": "Pod", "apiVersion": "v1", "metadata": meta, "spec": {"nodeName": "node-1", "containers": [box]}, "status": state}
    return table(path)


class Api(BaseHTTPRequestHandler):
    def do_GET(self):
        if "watch=1" in self.path:
            self.send_response(200)
            self.end_headers()
            time.sleep(60)
            return
        is_log = self.path.split("?")[0].endswith("/log")
        data = b"".join(b"2027-01-01T00:00:%02dZ GET /cart 200\n" % n for n in range(20)) if is_log else json.dumps(answer(self.path)).encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain" if is_log else "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


ThreadingHTTPServer(("127.0.0.1", 18099), Api).serve_forever()
