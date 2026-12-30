import json
import os
from pathlib import Path

# config
JSON_FILE = "/home/jayanta/Downloads/garuda-1ba07-default-rtdb-NityaSeva-export.json"
rootdir = Path(__file__).resolve().parent.parent


def main():
    with open(JSON_FILE, "r", encoding="utf-8") as f:
        data = json.load(f)

    final_dict = {}

    for date_key in data:
        sessions = data[date_key]
        for session_key in sessions:
            if isinstance(session_key, str) and "T" in session_key:
                session_name = f"{sessions[session_key]['Settings']['name']}"
                if session_name != "Nitya Seva":
                    # process the data
                    timestamp = f"{sessions[session_key]['Settings']['timestamp']}"
                    dat = timestamp[:10]

                    # accumulate ticket count for same day
                    cnt = len(sessions[session_key]["Tickets"])
                    if dat in final_dict:
                        cnt += final_dict[dat]["count"]

                    # setting the record
                    item = {"festival": session_name, "count": cnt}
                    final_dict[dat] = item

    Path(f"{rootdir}/build").mkdir(parents=True, exist_ok=True)
    with open(f"{rootdir}/build/festival_record.json", "w", encoding="utf-8") as file:
        json.dump(final_dict, file, indent=2)


if __name__ == "__main__":
    main()
