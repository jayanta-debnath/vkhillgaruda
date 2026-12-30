import json
from pathlib import Path

# config
JSON_FILE = "/home/jayanta/Downloads/garuda-1ba07-default-rtdb-NityaSeva-export.json"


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

    print(final_dict)


if __name__ == "__main__":
    main()
