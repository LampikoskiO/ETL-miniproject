import json
import pandas as pd
from datetime import datetime, timezone
from IPython.display import display


def log_path(root):
    """Locate the append-only event log."""
    return root / "logs" / "runs.jsonl"


def write_event(root, stage, status, **details):
    """Append one JSON object followed by a newline so earlier events stay visible."""
    event = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "stage": stage,
        "status": status,
        **details
    }

    path = log_path(root)
    path.parent.mkdir(parents=True, exist_ok=True)

    with path.open("a", encoding="utf-8") as file:
        file.write(json.dumps(event) + "\n")


def display_log(root, stage=None, status=None):
    """Display recent pipeline log events with optional filters."""

    path = log_path(root)
    path.parent.mkdir(parents=True, exist_ok=True)

    if not path.exists() or path.stat().st_size == 0:
        print("No logs available.")
        return

    logs_df = pd.read_json(path, lines=True)

    if stage is not None:
        logs_df = logs_df[logs_df["stage"] == stage]

    if status is not None:
        logs_df = logs_df[logs_df["status"] == status]

    # Convert numeric metrics to nullable integers
    for col in logs_df.select_dtypes(include="number").columns:
        logs_df[col] = logs_df[col].astype("Int64")
        
    # Display missing values as empty cells
    display(logs_df.style.format(na_rep=""))
    