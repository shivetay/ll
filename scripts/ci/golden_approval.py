"""Kontrola z gałęzi bazowej, bez uruchamiania kodu gry i bez praw zapisu."""
import json
import os
import re
import subprocess

INITIAL = "7abf35ed3be7ea21d7c891123eedcd7305596205"


def approved(comment, owner, head, body):
    user = comment["user"]
    return bool(user["type"] == "User" and user["login"].lower() == owner.lower()
                and comment["body"].strip() == "/accept-golden " + head
                and re.search(r"^Golden-Reason:[ \t]*\S", body or "", re.M))


def tree(ref):
    line = subprocess.check_output(["git", "ls-tree", ref, "--", "game/tests/golden"],
                                   text=True).strip()
    return line.split()[2] if line else ""


def api(path):
    pages = subprocess.check_output(["gh", "api", "--paginate", "--slurp",
                                     "repos/" + os.environ["GITHUB_REPOSITORY"] + path])
    return [item for page in json.loads(pages) for item in page]


def main():
    head = os.environ["HEAD_SHA"]
    base = os.environ["BASE_SHA"]
    current = tree("HEAD")
    if current == tree(base):
        return
    if os.getenv("BOOTSTRAP") == "1" and current == INITIAL:
        print("LL030 zaakceptowany pierwszy zestaw", current)
        return
    owner = os.environ["GITHUB_REPOSITORY_OWNER"]
    for pr in api(f"/commits/{head}/pulls"):
        number = str(pr["number"])
        if os.getenv("PR_NUMBER") and os.environ["PR_NUMBER"] != number:
            continue
        if pr["state"] != "open" or pr["head"]["sha"] != head or pr["base"]["ref"] != "main":
            continue
        if any(approved(c, owner, head, pr["body"]) for c in api(f"/issues/{number}/comments")):
            print("LL030 akceptacja właściciela PR", number, head)
            return
    raise SystemExit(f"LL030 wymagany PR z Golden-Reason i komentarz właściciela /accept-golden {head}")


if __name__ == "__main__":
    main()
