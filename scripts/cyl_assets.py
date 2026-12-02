"""Where the screenshots of this repository live (instructions.md, tag `assets`): the image repository
https://github.com/ChenYilong/ChenYilong, folder CYLTableViewPlaceHolder/docs/assets, cloned next to this repository (or set
CYL_ASSETS_DIR to that folder). A path written "docs/assets/<file>" in a sheet file or a screenshot list means that folder.
Shared by scripts/screenshot_sheet.py and scripts/check_screenshots.py.
"""
import os
import re

PREFIX = "docs/assets/"
# The folder is flat: a plain file name, no directory part, no "..".
ASSET_NAME = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]*")


def assets_dir(root):
    """[EN] The assets folder: CYL_ASSETS_DIR, else the sibling clone of the image repository. [CN] 附件目录。"""
    return os.environ.get("CYL_ASSETS_DIR") or os.path.join(os.path.dirname(root), "ChenYilong", "CYLTableViewPlaceHolder", "docs", "assets")


def asset_file(root, path):
    """[EN] The file in the assets folder that "docs/assets/<file>" stands for; anything else is an error. [CN] 附件目录中的文件。"""
    if not path.startswith(PREFIX) or not ASSET_NAME.fullmatch(path[len(PREFIX):]):
        raise SystemExit("error: %s is not docs/assets/<plain file name>" % path)
    return os.path.join(assets_dir(root), os.path.basename(path))


def resolve(root, path):
    """[EN] The file a repository path stands for: "docs/assets/<file>" in the assets folder, any other path inside root; a path
    that leaves its folder is an error. [CN] 仓库路径对应的文件；越出所在目录的路径报错。"""
    if path.startswith(PREFIX):
        return asset_file(root, path)
    base = os.path.realpath(root)
    target = os.path.realpath(os.path.join(base, path))
    if os.path.commonpath([base, target]) != base:
        raise SystemExit("error: %s leaves %s" % (path, base))
    return target
