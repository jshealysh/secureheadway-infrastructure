#!/usr/bin/env python3
"""Final read-only observation. Reuse exact AWX-009 R03 verification definitions.
Never run its stage entrypoint or write its historical reports. The only output
file is a new non-secret, attempt-specific AWX-011 observation.
"""
import ast
import base64
import hashlib
import ipaddress
import json
import os
import pathlib
import re
import stat
import subprocess
import sys
import time
import datetime

LIB_SHA = "00a83c692f68d639000f23d39bea1476d7f2e730a0618d039fc2281d4dfd5ae1"
UUID = r"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}"
HEX32 = r"[a-f0-9]{32}"
HEX64 = r"[a-fA-F0-9]{64}"
CRI_SOCKET = pathlib.Path("/run/k3s/containerd/containerd.sock")
CRI_ENDPOINT = "unix://" + str(CRI_SOCKET)
KUBE_TIME = r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(?:\.[0-9]{1,7})?Z"

def require(ok, msg):
    if not ok:
        raise RuntimeError(msg)

def load_checks(raw):
    """Only the immutable reviewed source is executable. No arbitrary imports
    or transformation of a caller-supplied script. Exclude main009 and its
    entrypoint; fail if the exact expected top-level structure changes."""
    require(hashlib.sha256(raw).hexdigest() == LIB_SHA, "AWX-009 library hash differs")
    body = raw.decode("utf-8").split("<<'PYCODE'\n", 1)[1].rsplit("\nPYCODE", 1)[0]
    tree = ast.parse(body)
    last = tree.body[-1]
    require(isinstance(last, ast.Try) and len(last.body) == 1
            and ast.unparse(last.body[0]) == "main009()", "Unexpected AWX-009 entrypoint")
    allowed = (ast.Import, ast.ImportFrom, ast.Assign, ast.FunctionDef, ast.ClassDef)
    require(all(isinstance(n, allowed) for n in tree.body[:-1]), "Unexpected library statement")
    tree.body = [n for n in tree.body[:-1]
                 if not (isinstance(n, ast.FunctionDef) and n.name == "main009")]
    scope = {"__name__": "awx009_read_only"}
    exec(compile(tree, "approved-awx009-r03-definitions", "exec"), scope)
    require("main009" not in scope, "Stage entrypoint not excluded")
    return scope

def utc():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def valid_job_pod_name(job, name, generate_name):
    # AWX supplies the base name; Receptor uses that name plus "-" as
    # Kubernetes generateName. Kubernetes appends five alphanumerics.
    if not isinstance(job, str) or not re.fullmatch(r"[1-9][0-9]*", job):
        return False
    if not isinstance(name, str) or not isinstance(generate_name, str):
        return False
    base = "automation-job-" + job
    if name == base and generate_name == "":
        return True    # Previously supported explicit name.
    prefix = base + "-"
    return (generate_name == prefix
            and re.fullmatch(re.escape(prefix) + r"[a-z0-9]{5}", name) is not None)

def safe_pod_field(value):
    # Report only bounded, name-shaped metadata; never dump a pod or secrets.
    if value == "":
        return "(absent)"
    if isinstance(value, str) and re.fullmatch(r"[a-z0-9-]{1,253}", value):
        return value
    return "(invalid)"

class ImageNotFound(RuntimeError):
    pass

def verify_cri_socket(v):
    # The verified K3s Linux installation owns this local endpoint. Never use
    # crictl's deprecated socket discovery or a customer-supplied endpoint.
    try:
        v["safe_dir"](CRI_SOCKET.parent)
        st = CRI_SOCKET.lstat()
    except (OSError, RuntimeError):
        raise RuntimeError("Verified local K3s CRI socket unavailable or unsafe: " + str(CRI_SOCKET)) from None
    require(stat.S_ISSOCK(st.st_mode) and st.st_uid == 0
            and not st.st_mode & 0o002
            and (st.st_gid == 0 or not st.st_mode & 0o020),
            "Verified local K3s CRI socket ownership or type differs")

def cri_read(v, stage, ref=None):
    verify_cri_socket(v)
    # The only allowed operations are a read-only Version and ImageStatus.
    # No raw stderr, CRI verbose info, environment or pod contents in output.
    require(stage in ("version", "inspecti"), "Unsupported CRI observation")
    args = [str(v["BIN"]), "crictl", "--runtime-endpoint", CRI_ENDPOINT,
            "--image-endpoint", CRI_ENDPOINT, "--timeout", "5s"]
    if stage == "version":
        require(ref is None, "Unexpected CRI version reference")
        args += ["version"]
    else:
        ee = v["APP_IMAGES"]["ee"]
        allowed = (ee["config"], ee["repository"] + "@" + ee["amd64"],
                   ee["repository"] + "@" + ee["index"])
        require(isinstance(ref, str) and ref in allowed, "Unapproved immutable CRI lookup reference")
        args += ["inspecti", "--output", "json", "--quiet", ref]
    context = "K3s CRI " + stage + (" [" + ref + "]" if ref else "")
    try:
        result = subprocess.run(args, capture_output=True, text=True, check=False, timeout=8)
    except subprocess.TimeoutExpired:
        raise RuntimeError(context + " timed out (local read-only probe)") from None
    except (OSError, UnicodeError):
        raise RuntimeError(context + " could not execute or decode output") from None
    if result.returncode != 0:
        err = result.stderr.lower()
        # Only the pinned crictl explicit not-found outcome permits an exact
        # config-ID fallback. Connection, permission and other failures stop.
        if (stage == "inspecti" and result.returncode == 1 and ref in result.stderr
                and "no such image" in err and "present" in err):
            raise ImageNotFound(context + " not present in local image store")
        reason = ("endpoint unavailable" if any(x in err for x in
                  ("connection refused", "no such file or directory", "code = unavailable"))
                  else "permission denied" if "permission denied" in err
                  else "deadline exceeded" if "deadline exceeded" in err
                  else "command failed")
        raise RuntimeError(context + ": " + reason + " (exit " + str(result.returncode) + ")")
    require(0 < len(result.stdout) <= 1024 * 1024, context + " returned empty or excessive output")
    return result.stdout

def cri_preflight(v):
    result = cri_read(v, "version")
    require(re.search(r"(?m)^RuntimeName:[ \t]+containerd[ \t]*$", result)
            and re.search(r"(?m)^RuntimeApiVersion:[ \t]+v1[ \t]*$", result),
            "Local K3s CRI runtime is not verified containerd v1")
    print("K3s local containerd CRI endpoint: PASS", flush=True)

def resolve_job_image(v, actual):
    ee = v["APP_IMAGES"]["ee"]
    require(actual in (ee["amd64"], ee["config"], ee["index"]),
            "Job runtime image digest differs")
    manifest = ee["repository"] + "@" + ee["amd64"]
    lookup = ee["config"] if actual == ee["config"] else ee["repository"] + "@" + actual
    mode = "observed-config" if actual == ee["config"] else "observed-repo-digest"
    # Containerd treats bare digests as image IDs. Resolve a manifest/index
    # via its fully qualified immutable reference; config IDs are direct.
    try:
        raw = cri_read(v, "inspecti", lookup)
    except ImageNotFound:
        require(lookup != ee["config"], "Approved observed config ID absent from local CRI")
        print("Observed immutable repository alias absent; verifying exact approved config ID.", flush=True)
        lookup, mode = ee["config"], "verified-config-fallback"
        raw = cri_read(v, "inspecti", lookup)
    try:
        cri = json.loads(raw)["status"]
        refs = cri["repoDigests"]
        require(isinstance(cri, dict) and isinstance(refs, list)
                and all(isinstance(x, str) for x in refs),
                "Malformed CRI image status")
    except (ValueError, KeyError, TypeError):
        raise RuntimeError("Malformed CRI image status (local inspecti)") from None
    require(cri.get("id") == ee["config"] and manifest in refs,
            "Job CRI manifest/config mapping differs")
    return dict(manifest=ee["amd64"], config=cri["id"], repo_digest=manifest,
                cri_endpoint=CRI_ENDPOINT, cri_lookup=lookup, cri_lookup_mode=mode)

def kube_timestamp(value):
    require(isinstance(value, str) and re.fullmatch(KUBE_TIME, value),
            "Job container runtime timestamp unavailable")
    try:
        return datetime.datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        raise RuntimeError("Invalid job container runtime timestamp") from None

def runtime_state(container_status, captured):
    state = container_status.get("state", {})
    require(isinstance(state, dict), "Invalid job container state")
    if "running" not in state and "terminated" not in state:
        return None
    require(len(state) == 1 and container_status.get("restartCount", 0) == 0,
            "Unexpected job container state or restart")
    kind = "running" if "running" in state else "terminated"
    info = state[kind]
    require(isinstance(info, dict), "Invalid job container state")
    started = info.get("startedAt")
    start_dt = kube_timestamp(started)
    cap_dt = datetime.datetime.fromisoformat(captured)
    require(start_dt <= cap_dt, "Job container start follows capture")
    finish = ""
    if kind == "terminated":
        finish = info.get("finishedAt")
        finish_dt = kube_timestamp(finish)
        require(start_dt <= finish_dt <= cap_dt, "Job container termination timestamp differs")
    return dict(capture_state=kind, container_started_utc=started, container_finished_utc=finish)

def capture_job(v):
    """Watch only AWX job-labeled pods in the verified AWX namespace.
    Never read environment variables, credentials, logs or unrelated pod data
    into evidence. Fail closed for unsupported execution contexts."""
    ns = v["NS"]
    selector = "ansible-awx-job-id"
    def pods():
        try:
            return v["kubejson"]("get", "pods", "-n", ns, "-l", selector)["items"]
        except (RuntimeError, OSError, KeyError, ValueError, subprocess.TimeoutExpired):
            raise RuntimeError("Kubernetes job pod query failed (local read-only K3s API)") from None
    require(not pods(), "Existing AWX job pod; wait for idle controller")
    ee = v["APP_IMAGES"]["ee"]
    approved = v["pinned"]("ee")
    cri_preflight(v)
    start = utc()
    print("RUNTIME OBSERVER READY - Launch the selected smoke job ONCE in AWX now.", flush=True)
    print("Waiting for the job pod (up to 180 seconds).", flush=True)
    end = time.monotonic() + 180
    seen = {}
    observed_identity = None
    while time.monotonic() < end:
        items = pods()
        require(len(items) <= 1, "Multiple AWX job pods: cannot isolate smoke job")
        if not items and seen:
            break
        for pod in items:
            meta, spec, status = pod["metadata"], pod["spec"], pod.get("status", {})
            job = meta.get("labels", {}).get(selector)
            name, generate_name = meta.get("name"), meta.get("generateName", "")
            require(isinstance(job, str) and re.fullmatch(r"[1-9][0-9]*", job),
                    "Unexpected AWX job ID label")
            require(valid_job_pod_name(job, name, generate_name),
                    "Unexpected AWX job pod name/generateName for job " + job
                    + ": name=" + safe_pod_field(name)
                    + "; generateName=" + safe_pod_field(generate_name))
            require(isinstance(meta.get("uid"), str) and re.fullmatch(UUID, meta["uid"]),
                    "Unexpected AWX job pod UID")
            identity = (job, name, generate_name, meta["uid"])
            require(observed_identity in (None, identity), "Job pod changed during capture")
            observed_identity = identity
            require(not any(spec.get(x) for x in ("hostNetwork","hostPID","hostIPC","ephemeralContainers","initContainers"))
                    and not any("hostPath" in x for x in spec.get("volumes", [])), "Unexpected job pod access")
            cs = spec["containers"]
            require(len(cs) == 1 and cs[0]["image"] == approved
                    and cs[0].get("args") == ["ansible-runner","worker","--private-data-dir=/runner"],
                    "Job pod does not use the approved isolated runner")
            st = status.get("containerStatuses", [])
            if not st or not st[0].get("containerID") or not st[0].get("imageID"):
                require(not seen, "Observed job container status disappeared")
                continue
            require(len(st) == 1 and st[0]["name"] == cs[0]["name"], "Unexpected job container status")
            c = st[0]
            captured = utc()
            require(time.monotonic() < end, "Job container observation window expired")
            container = c["containerID"]
            require(re.fullmatch(r"containerd://[a-f0-9]{64}", container), "Job container identity unavailable")
            actual = c["imageID"].split("://")[-1].rsplit("@",1)[-1]
            require(actual in (ee["amd64"], ee["config"], ee["index"]), "Job runtime image digest differs")
            state = runtime_state(c, captured)
            if state is None:
                require(not seen, "Observed job container no longer running or terminated")
                continue
            identity_fields = dict(job_id=int(job), pod=name, pod_generate_name=generate_name,
                                   pod_uid=meta["uid"], container=container, container_name=c["name"],
                                   image=cs[0]["image"], image_id=actual, namespace=ns,
                                   container_started_utc=state["container_started_utc"])
            if seen:
                require(all(seen[k] == val for k, val in identity_fields.items()),
                        "Job container replaced during capture")
            else:
                # Capture status/time before the stable local image lookup;
                # the short-lived container need not remain alive for ImageStatus.
                mapping = resolve_job_image(v, actual)
                seen = dict(identity_fields, **mapping, captured_utc=captured,
                            capture_state=state["capture_state"], container_finished_utc=state["container_finished_utc"])
                print("Job-correlated container captured; exact CRI manifest/config mapping: PASS.", flush=True)
            if status.get("phase") in ("Succeeded", "Failed"):
                return dict(started_utc=start, finished_utc=utc(), proof=seen)
        time.sleep(.15)
    require(bool(seen), "No positively identified short-lived job container captured")
    return dict(started_utc=start, finished_utc=utc(), proof=seen)

def observe(lib, request):
    # Only validated identifiers are accepted. All live checks are exact
    # previously approved read-only functions (no restart / no installer).
    v = load_checks(lib)
    vm, attempt, cfg = (request[k] for k in ("vmid", "attempt", "config"))
    hostname, ip = request["hostname"], request["ip"]
    require(re.fullmatch(UUID, vm) and re.fullmatch(HEX32, attempt)
            and re.fullmatch(HEX64, cfg) and re.fullmatch(r"[a-z0-9][a-z0-9-]{0,62}", hostname)
            and str(ipaddress.IPv4Address(ip)) == ip, "Invalid observation identity")
    require(os.geteuid() == 0 and v["run"]("hostname", "-s") == hostname
            and v["run"]("systemd-detect-virt") == "microsoft"
            and v["run"]("uname", "-m") == "x86_64"
            and re.search(r'^VERSION_ID="24\.04"$', pathlib.Path("/etc/os-release").read_text(), re.M),
            "Guest is not the expected Ubuntu Hyper-V VM")
    require(pathlib.Path("/etc/machine-id").read_text().strip() == request["machine"], "Guest machine differs")
    bootpath = pathlib.Path("/proc/sys/kernel/random/boot_id")
    boot = bootpath.read_text().strip()
    require(re.fullmatch(UUID, boot), "Guest boot identity unavailable")
    v["check_ip"](ip)

    def prior(milestone, expected, filename="evidence.json"):
        p = pathlib.Path("/var/lib/secureheadway-awx-" + milestone) / vm / filename
        v["safe_dir"](p.parent)
        v["safe_file"](p)
        v["absent"](p.parent / "pending.json")
        data = json.loads(p.read_text())
        require(all(data.get(k) == val for k, val in
                    dict(vmid=vm, config=cfg, status="PASS", stage="verify", **expected).items()),
                "Guest AWX-" + milestone + " evidence differs")
        return data

    storage = prior("004", {"token": request["storage_token"], "machine": request["machine"],
                            "root_uuid": request["root_uuid"], "partuuid": request["partuuid"],
                            "fs_uuid": request["fs_uuid"], "os_bytes": request["os_bytes"], "db_bytes": request["db_bytes"]})
    prereq = prior("005", {"token": request["prereq_token"], "storage_token": storage["token"]})
    k3s = prior("006", {"token": request["k3s_token"], "attempt": request["k3s_attempt"],
                        "node_uid": request["node_uid"], "pv_uid": request["pv_uid"]})
    op = prior("007", {"token": request["operator_token"], "attempt": request["operator_attempt"]})
    app = prior("008", {"token": request["app_token"], "attempt": request["app_attempt"],
                        "awx_uid": request["awx_uid"], "claim_uid": request["claim_uid"],
                        "certificate_sha256": request["certificate_sha256"],
                        "recovery_archive": request["recovery_archive"]})
    nine = prior("009", {"token": request["restart_token"], "attempt": request["restart_attempt"],
                         "app_token": app["token"], "app_attempt": app["attempt"],
                         "recovery_archive": app["recovery_archive"]}, "verify.json")
    require(nine["database"]["system_identifier"] == request["system_identifier"]
            and nine["database"]["database_oid"] == request["database_oid"], "Historical database identity differs")

    disks = v["disk_inventory"]()
    root, root_id, source = v["root_identity"](disks, storage["os_bytes"])
    require(root_id == storage["root_uuid"], "Root UUID changed")
    disk, _, _ = v["candidate"](disks, root, storage, storage["db_bytes"], 3)
    part, fs_id = v["partition"](disk, storage, True)
    require(fs_id == storage["fs_uuid"], "Database UUID changed")
    v["mounted_check"](part, fs_id)
    v["verify_swap"](source, prereq)
    v["verify_modules"]()
    v["verify_sysctl"]()
    v["verify_installed"](hostname, ip, True)
    v["verify_dependency"](storage)
    # Single observation (bounded underlying command timeouts); do not wait
    # or repair unhealthy services. Compare the actual runtime identity.
    node, proof = v["check_cluster"](hostname, ip)
    require(node == k3s["node_uid"] and all(k3s.get(k) == val for k, val in proof.items()),
            "K3s node or runtime differs")
    require(v["verify_storage_objects"](hostname, True) == k3s["pv_uid"], "PV identity differs")
    v["verify_manifest"](v["BASE"] / vm, ip, app)
    restoring = app["recovery_archive"] != "no"
    if restoring:
        require(app.get("recovery") == v["recovery_proof"](vm, app["recovery_archive"]),
                "Native restore or encryption key lineage differs")
    v["verify_operator"](pathlib.Path("/var/lib/secureheadway-awx-007") / vm, op, True, restoring)
    live = v["app_check"](ip, hostname, fs_id, app)
    require(live["postgres_statefulset_uid"] == app["postgres_statefulset_uid"]
            == request["postgres_statefulset_uid"], "PostgreSQL StatefulSet changed")
    require(live["smoke_source"]==app["smoke_source"]==nine["smoke_source"],"Local smoke source changed")
    v["verify_https"](ip, app)
    fp = v["database_fingerprint"](False)
    # Do not repeat AWX-009's pre/post-reboot snapshot equality after smoke
    # jobs or other legitimate application activity. Stable DB identity only.
    require(all(fp[k] == nine["database"][k] for k in ("system_identifier", "database_oid")),
            "PostgreSQL system/database identity changed")
    require(bootpath.read_text().strip() == boot, "Boot changed during final verification")
    result = dict(status="PASS", vmid=vm, attempt=attempt, config=cfg, boot=boot,
                machine=request["machine"], ip=ip, node_uid=node, pv_uid=k3s["pv_uid"],
                awx_uid=app["awx_uid"], claim_uid=app["claim_uid"],
                postgres_statefulset_uid=live["postgres_statefulset_uid"],
                certificate_sha256=app["certificate_sha256"], recovery_archive=app["recovery_archive"],
                system_identifier=fp["system_identifier"], database_oid=fp["database_oid"],
                smoke_source=live["smoke_source"],awx_version=v["AWX_VERSION"], k3s_version=v["VERSION"],
                recovery_staging="RETAINED_FOR_VERIFICATION" if restoring else "NOT_APPLICABLE",
                observed_utc=utc())
    if request.get("capture_job") is True:
        result["job_capture"] = capture_job(v)
        require(bootpath.read_text().strip() == boot, "Guest restarted during job capture")
    return result

def main():
    require(len(sys.argv) == 3, "Expected verified library path and encoded identity")
    request = json.loads(base64.b64decode(sys.argv[2], validate=True))
    result = observe(pathlib.Path(sys.argv[1]).read_bytes(), request)
    # Only a unique, non-secret result readable by the installation account.
    # Report files never overwrite existing evidence.
    v = load_checks(pathlib.Path(sys.argv[1]).read_bytes())
    root = pathlib.Path("/var/lib/secureheadway-awx-011")
    v["safe_dir"](root, create=True)
    folder = root / result["vmid"]
    v["safe_dir"](folder, create=True)
    path = folder / (result["attempt"] + ".json")
    with os.fdopen(os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW, 0o644), "w") as f:
        json.dump(result, f, sort_keys=True)
        f.write("\n")
        f.flush()
        os.fsync(f.fileno())
        os.fchmod(f.fileno(), 0o644)
    print("AWX-011 read-only guest observation: PASS", flush=True)

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        # Do not print raw API/SQL/secret data or sensitive exception details.
        print("AWX-011 guest FAIL: " + (str(exc) if type(exc) is RuntimeError else type(exc).__name__), file=sys.stderr)
        sys.exit(1)
