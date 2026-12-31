# Methodology

## Steps

1. **Open the report.** `folderPath` is resolved to a full path, and `requirements.txt` in it is opened for writing, which empties any existing file. If either fails, the script stops.
2. **Find files.** `dir` lists every `.m` file in `folderPath` and its sub-folders.
3. **Apply the ignore lists.** Files are compared by exact name. Folder paths are first normalized to `/` separators, and to lowercase on Windows. Entries without a separator are compared with each folder name below `folderPath`, and entries with one are compared with the start of the relative and the full path. If no files remain, the report says so and the script ends.
4. **Set the path.** The project's folders, except the ignored ones, are put at the front of the MATLAB path, so that calls between your own functions can be followed. The original path is restored after the next step.
5. **Analyze each file.** `matlab.codetools.requiredFilesAndProducts` is called once per file. It examines the code without running it, follows calls to other functions that it can find, and returns the name and version of each product. If it fails, the reason is kept for the report.
6. **Combine.** Each product is stored once, with the names of the files that need it.
7. **Write the report.** The overall list is sorted by name, ignoring case. Files are listed in the order they were found.

## Limitations

- **Calls to functions off the MATLAB path are not followed.** This affects functions in ignored folders and outside the project. Toolboxes needed only through them are missed, without a warning.
- **An interrupted run can leave the path changed.** If you stop the script during the analysis, restart MATLAB to restore the path.
- **Dynamic calls are not detected.** A file containing only `feval('butter', 4, 0.2)` is reported as needing just MATLAB, although `butter` is in Signal Processing Toolbox.
- **Files are reported by name, without their folder.** Two files with the same name count as one in the usage summary, and look the same in the other sections.
- **Direct and indirect needs are not separated.** A file that calls a helper is listed under the helper's toolboxes too.
- **Ignored files can still count.** Ignoring a file only stops it from being analyzed by itself. If another file calls it, its toolboxes are included there.
- **Only `.m` files are scanned.** Live scripts (`.mlx`), Simulink models and apps (`.mlapp`) are not.
