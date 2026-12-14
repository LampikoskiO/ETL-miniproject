import json


def log_path(root):
    """Locate the append-only event log."""
    return root / "logs" / "runs.jsonl"


def write_event(root, stage, status, **details):
    """Append one JSON object followed by a newline so earlier events stay visible."""
    event = {"stage": stage, "status": status, **details}
    path = log_path(root)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a", encoding="utf-8") as file:
        file.write(json.dumps(event) + "\n")