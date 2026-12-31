# Requirements

These describe what the current version does. Known gaps are listed under [Limitations](methodology.md#limitations).

## What the script must do

1. Scan a folder and all its sub-folders for `.m` files.
2. Skip the files and folders that the user lists.
3. Find the MathWorks products each file needs, without running the file.
4. Report all products, the files that use each one, the products each file needs, and the files analyzed.
5. Continue when a single file cannot be analyzed, and report the reason.
6. Stop with an error when the folder does not exist or the report cannot be written.
7. Say so in the report when there are no files to analyze.
8. Leave the MATLAB path as it was.

## What it must work with

- MATLAB R2016b or later, with no toolbox needed by the script itself.
- A single file that can be copied and used on its own.
- Plain-text output that can be compared in version control.
- MATLAB desktop and `matlab -batch`.

See [Installation](installation.md) for platforms.
