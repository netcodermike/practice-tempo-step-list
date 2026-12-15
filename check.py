from pathlib import Path
import json
import subprocess

root = Path(__file__).resolve().parent
config = json.loads((root / "check.json").read_text(encoding="utf-8"))
normal = subprocess.run([*config["command"], "sample.json"], cwd=root, check=True,
                        capture_output=True, text=True, timeout=45)
assert json.loads(normal.stdout) == config["expected"], normal.stdout
invalid = subprocess.run([*config["command"], "invalid.json"], cwd=root,
                         capture_output=True, text=True, timeout=45)
assert invalid.returncode == 2 and invalid.stderr, "Malformed input was accepted"
print("Sample output and input validation passed.")

def check_edge_cases():
    from tempfile import TemporaryDirectory

    specification = json.loads((root / "check.json").read_text(encoding="utf-8"))
    with TemporaryDirectory() as folder:
        path = Path(folder) / "case.json"
        for case in specification["edge_cases"]:
            path.write_text(json.dumps(case["input"]), encoding="utf-8")
            result = subprocess.run([*specification["command"], str(path)], cwd=root,
                                    capture_output=True, text=True, encoding="utf-8", timeout=45)
            if "error" in case:
                assert result.returncode == 2 and case["error"] in result.stderr, result
            else:
                assert result.returncode == 0, result.stderr
                output = json.loads(result.stdout)
                assert all(output[key] == value for key, value in case["expected"].items()), output
    print("Edge cases passed.")

check_edge_cases()
