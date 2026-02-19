import json

with open("Helpers/config.json") as f:
    config = json.load(f)

print("Warning threshold:", config["warning"])
print("Failure threshold:", config["failure"])
