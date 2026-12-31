# Code structure

All the code is in `requiredToolboxes.m`, a script that runs from top to bottom.

| Section | What it does |
| --- | --- |
| User settings | Defines the [settings](usage.md#settings), resolves `folderPath` and opens the report |
| Collect .m files | Fills `filesArray` with the full paths of the files to analyze |
| Analyze toolbox usage | Puts the project on the MATLAB path, fills `toolboxMap` and `perFileToolboxes`, and restores the path |
| Global toolbox list, Toolbox usage summary | Write the first two report sections from `toolboxMap` |
| Per-file toolbox list | Writes the third section from `perFileToolboxes` |
| Files analyzed | Writes the last section from `filesArray` and closes the report |
| Final console output | Prints `Requirements file is created.` and the number of files that could not be analyzed, if any |
| Local functions | Helpers for the ignore list, also used to choose the folders for the path |

## Data

- `toolboxMap` is a `containers.Map` from product name to a structure with `Name`, `Version` and `Files`.
- `perFileToolboxes` is a structure array with `fileName`, `toolboxes` (the products returned by MATLAB for that file) and `errorText` (the reason if the analysis failed, otherwise empty).

## Local functions

| Function | What it does |
| --- | --- |
| `normalizePath` | Uses `/` separators, removes trailing ones, and converts to lowercase on Windows |
| `isInIgnoredFolder` | Tests whether a folder is, or is inside, an entry of `ignoreFolders` |
| `pathStartsWith` | Tests whether a path is, or is inside, another path |
