# Required Toolboxes and Dependencies in MATLAB Scripts

[![View Required toolboxes and dependencies in MATLAB scripts on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/182634-required-toolboxes-and-dependencies-in-matlab-scripts) [![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=preethamam/MATLAB-Get-Required-Toolboxes-Dependencies)

`requiredToolboxes.m` scans a folder of MATLAB code, including its sub-folders, and finds which MathWorks products each `.m` file needs. It writes the result to a plain-text report, `requirements.txt`, which you can keep under version control next to the code.

Part of a report:

```text
Overall/global required MATLAB products/toolboxes:
   1) Image Processing Toolbox
      Version : 25.2
   2) MATLAB
      Version : 25.2
   3) Signal Processing Toolbox
      Version : 25.2
```

## Features

- One list of all required products, with versions.
- For each product, the files that use it.
- For each file, the products it needs.
- Ignore lists for single files and for whole folders.
- One self-contained script that needs no toolbox itself.

## Requirements

MATLAB R2016b or later. The products that your code uses should be installed too. See [Installation](docs/installation.md).

## Quick start

1. Get the script:

   ```shell
   git clone https://github.com/preethamam/MATLAB-Get-Required-Toolboxes-Dependencies.git
   ```

2. In MATLAB, add the cloned folder to the path, go to the project you want to scan, and run the script:

   ```matlab
   addpath('D:\path\to\MATLAB-Get-Required-Toolboxes-Dependencies')
   cd('D:\path\to\project')
   requiredToolboxes
   ```

3. Open `requirements.txt` in the project folder.

**Caution:** the script clears the workspace, closes all figures, and overwrites any `requirements.txt` already in the scanned folder, including a Python one.

## How it works

1. Find every `.m` file in `folderPath` and its sub-folders.
2. Drop the files and folders on the ignore lists.
3. Ask MATLAB which products each remaining file needs, using `matlab.codetools.requiredFilesAndProducts`.
4. Combine the answers into one list of products and the files that use them.
5. Write the report.

[Methodology](docs/methodology.md) has the details and the [limitations](docs/methodology.md#limitations).

## Documentation

| Page | Contents |
| --- | --- |
| [Installation](docs/installation.md) | MATLAB versions and platforms |
| [Usage](docs/usage.md) | Settings, ignore lists, batch and CI runs, reading the report, troubleshooting |
| [Methodology](docs/methodology.md) | Each processing step, and limitations |
| [Code structure](docs/codeStructure.md) | How the script is organized |
| [Requirements](docs/requirements.md) | What the script must do, and with what |

## Repository contents

```text
.
├── requiredToolboxes.m    The script
├── README.md
├── LICENSE
├── assets/
│   └── thumbnail.png
└── docs/
    ├── installation.md
    ├── usage.md
    ├── methodology.md
    ├── codeStructure.md
    └── requirements.md
```

## Contributing

Please include a before/after diff of `requirements.txt` on a sample project, so the effect of your change is visible. [Limitations](docs/methodology.md#limitations) is a good place to look for ideas.

## License

MIT License, copyright (c) 2025 Preetham Manjunatha. See [LICENSE](LICENSE).
