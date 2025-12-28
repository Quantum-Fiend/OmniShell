# analysis_plugin.py
# Example Python plugin for OmniShell
# Analyzes the repository structure and provides insights to the engine

import os
import json

def analyze_repo(path):
    stats = {
        "files": 0,
        "dirs": 0,
        "extensions": {}
    }
    
    for root, dirs, files in os.walk(path):
        stats["dirs"] += len(dirs)
        stats["files"] += len(files)
        for f in files:
            ext = os.path.splitext(f)[1]
            stats["extensions"][ext] = stats["extensions"].get(ext, 0) + 1
            
    return stats

if __name__ == "__main__":
    print("[Python Plugin] Analyzing OmniShell repository...")
    results = analyze_repo(".")
    print(f"[Python Plugin] Found {results['files']} files in {results['dirs']} directories.")
    print(f"[Python Plugin] File breakdown: {results['extensions']}")
