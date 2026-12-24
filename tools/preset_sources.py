# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Barrulus
"""Read Umbriel shader filenames in execution order."""


def shader_paths(preset):
    if "passes" in preset:
        passes = preset["passes"]
        if preset.get("kind") not in ("window", "backdrop") or "shader" in preset:
            raise ValueError("passes require a window or backdrop preset without shader")
        if not isinstance(passes, list) or not 1 <= len(passes) <= 8:
            raise ValueError("expected 1–8 passes")
        if any(not isinstance(item, dict) or set(item) != {"shader"} for item in passes):
            raise ValueError("each pass must be a table containing only shader")
        paths = [item["shader"] for item in passes]
    else:
        paths = [preset.get("shader")]
    if any(not isinstance(path, str) or not path.strip() or "\0" in path for path in paths):
        raise ValueError("expected a nonempty shader path")
    return paths
