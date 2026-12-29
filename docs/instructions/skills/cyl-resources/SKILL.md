---
name: cyl-resources
description: Keep every platform's core resource files (placeholder icons, refresh arrows, animations) byte-identical to the iOS core bundle. Use when adding, changing, renaming or removing an image or animation, porting a component that draws an icon, or when ports look different.
---

# Same resource files on every platform

Rule: `instructions.md`, "Tag: Resource files" (full text in `docs/instructions/resources.md`). The only source is the
iOS core bundle, `CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.bundle`.

## Steps

1. Change the image in the iOS core bundle (never first in a port).
2. `python3 scripts/check_resources.py --sync` copies it into every port's core resource folder under that port's name.
3. Do what a copy cannot do:
   - a new placeholder style: add it to each port's style list, with its resource lookup;
   - Flutter: assets are declared by folder in `pubspec.yaml` (`assets/images/`);
   - mini program: components draw images through `cyl-animated-item`, with a path made absolute by `cylResolvePath`;
     keep the package under the 2 MB main package limit;
   - HarmonyOS: `$rawfile` takes only literals, so add the file name to the list that loads it;
   - a removed or renamed image: delete the old copies (the check reports them as unknown).
4. Third-party images: copy their `LICENSE.*` / `NOTICE.*` files into every package that carries them, and list a new
   npm file in `package.json` `files`. Then run `python3 scripts/check_package_licenses.py`.
5. `python3 scripts/check_resources.py` must pass, then run the tests of each port you touched.
6. A difference you keep goes into "Exceptions" or "Known gaps" of `docs/instructions/resources.md` with the reason
   (and into the script when it is mechanical).
