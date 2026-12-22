# Algorithm & Data Structure [UNDER CONSTRUCTION]

#
Work in progress: 
- semester 2.
- enhancement of semester 1.
# 

This is the algorithm and data structure course of the Omnium Scientia project.

To know the part of this course see: [SYLLABUS.md](doc/SYLLABUS.md).

Our sources are cited inside the PDF, to the full list of the course's sources go to [bib.yml](./bib.yml). The PDFs of the cited sources are available at [https://kdrive.infomaniak.com/app/share/1926560/0ab82c03-b7ea-4c44-8a17-9ea6bc0136b2](https://kdrive.infomaniak.com/app/share/1926560/0ab82c03-b7ea-4c44-8a17-9ea6bc0136b2) (it is password protected, pw=A-DS).

## About

This course is the theory part of the Algorithm course of Omnium Scientia.
To see the implementation of all the presented algorithms: see [A-DS implementation](https://github.com/Omnium-Scientia/A-DS-implementation).
To train on real exercise: see [A-DS training](https://github.com/Omnium-Scientia/A-DS-training).

## Repository structure

- `lectures/` — Typst lecture chapters grouped by semester (`s01/`, `s02/`, ...).
- `courses/` — Course entrypoints compiled to semester PDFs (`semester-1.typ`, `semester-2.typ`).
- `blog/` — Standalone blog articles.
- `lib/` — Shared Typst templates and helpers (`book.typ`, `blogpost.typ`, `helpers.typ`, `theme.typ`).
- `config/` — Dhall configuration (`config/dhall/`) and generated YAML (`config/yaml/`).
- `doc/` — Syllabus and generated contributors list (`contributors.yml`).
- `scripts/` — Helper scripts (`generate_yml.sh`).

## Building locally

Required tools:
- `typst`
- `dhall-to-yaml-ng`
- `make`

Required fonts (placed in `~/typst-fonts` or passed via `FONT_PATH=...`):
- `STIX Two Text`
- `STIX Two Math`
- `JuliaMono`
- `Atkinson Hyperlegible Next`

Common commands:
```sh
make gen     # Regenerate config/yaml/courses.yml and doc/contributors.yml from Dhall
make build   # Compile all courses and blog posts into export/
make check   # Verify Dhall-YAML sync and compile all Typst entrypoints
```

## Contribution

Contributors are cited at the beginning of courses material. To see the full list of them: [contributors.yml](./doc/contributors.yml).

If you want to contribute yourself see: [CONTRIBUTE.md](https://github.com/Omnium-Scientia/.github/blob/main/doc/CONTRIBUTE.md).
