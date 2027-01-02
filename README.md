# f5c

f5c analyzes nanopore signals to report event alignments, methylation calls and methylation frequencies.

f5c is developed by the [f5c project](https://hasindu2008.github.io/f5c/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `f5c` · `1.7-r1`

📖 **Documentation** — Find installation instructions and package help on [TAFFISH Hub](https://taffish.github.io/en/apps/f5c/1.7-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/f5c) and [GHCR](https://github.com/taffish/f5c/pkgs/container/f5c).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

f5c 1.7 provides the CPU-only `f5c` command for nanopore signal indexing, event alignment and methylation analysis. It reads FAST5, including VBZ-compressed files, and SLOW5/BLOW5. Direct POD5 input and GPU acceleration are unavailable.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install f5c 1.7-r1
```

## Quick Start

Start with a per-read `methylation.tsv` from `f5c call-methylation` in a writable directory. Choose a fresh output name.

```sh
taf-f5c-v1.7-r1 f5c meth-freq  -i methylation.tsv  -o methylation-frequency.tsv
```

Read `methylation-frequency.tsv` for the aggregated methylation frequencies.

## Usage

The TAFFISH wrapper keeps the upstream executable explicit for subcommands:

```bash
taf-f5c f5c --help
taf-f5c f5c index --help
taf-f5c f5c call-methylation --help
```

For a typical SLOW5/BLOW5 analysis, prepare basecalled reads, a coordinate-sorted and indexed BAM, a reference FASTA, and the corresponding signal file:

```bash
taf-f5c f5c index --slow5 reads.blow5 reads.fastq

taf-f5c f5c call-methylation \
  -r reads.fastq \
  -b reads.sorted.bam \
  -g reference.fa \
  --slow5 reads.blow5 \
  -t 8 > methylation.tsv

taf-f5c f5c meth-freq \
  -i methylation.tsv \
  -o methylation-frequency.tsv
```

For event alignment:

```bash
taf-f5c f5c eventalign \
  -r reads.fastq \
  -b reads.sorted.bam \
  -g reference.fa \
  --slow5 reads.blow5 \
  --print-read-names \
  -t 8 > eventalign.tsv
```

f5c 1.7 also provides the experimental `--read-kmer` flag for TSV event
alignment. It appends `read_pos` and `read_kmer` columns; upstream recommends
caution while this interface remains experimental:

```bash
taf-f5c f5c eventalign \
  -r reads.fastq \
  -b reads.sorted.bam \
  -g reference.fa \
  --slow5 reads.blow5 \
  --print-read-names \
  --read-kmer \
  -t 8 > eventalign-with-read-kmers.tsv
```

For FAST5 input, replace the SLOW5 index command with a directory-based index:

```bash
taf-f5c f5c index -d fast5-directory reads.fastq
```

Files in the current working directory are available to the container through the normal TAFFISH runtime mapping. Use paths beneath that working directory, or configure an additional runtime bind mount when data live elsewhere.

Current TAFFISH automatic command mode reconstructs the container command as a
shell command line. Prefer paths without whitespace. If a path contains spaces,
pass literal single quotes as part of that argument so the generated command
preserves one path, for example:

```bash
taf-f5c f5c index \
  --slow5 "'data/reads signal.blow5'" \
  "'data/reads input.fastq'"
```

This literal-quote form has been verified through the generated wrapper; normal
shell quoting without the embedded single quotes is insufficient in the current
TAFFISH command-mode implementation.

### TAFFISH help

```sh
taf-f5c-v1.7-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/f5c/1.7-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Input and preprocessing boundaries

f5c does not basecall reads, align reads, sort/index BAM files, convert POD5 to FAST5/SLOW5, or convert FAST5 to SLOW5/BLOW5. Prepare those artifacts with appropriate upstream tools such as a basecaller, aligner, SAMtools, `slow5tools`, or `blue-crab`. The image does not silently invoke any of those executables and its HTSlib build intentionally disables remote URL/cloud input backends.

The reads file, signal file and BAM must describe the same read identifiers. A BAM index (`.bai`) and a reference FASTA index (`.fai`) are normally required by analysis commands. `f5c index` creates the reads database and the SLOW5/BLOW5 index when needed.

Modern FAST5 data may use ONT VBZ compression. This package includes ONT VBZ plugin 1.0.13 and sets `HDF5_PLUGIN_PATH` automatically. POD5 is not a direct f5c 1.7 input format.

### Output boundaries

- `call-methylation` writes per-read methylation calls, usually to stdout.
- `meth-freq` aggregates per-read calls into site/group frequencies.
- `eventalign` supports TSV plus upstream PAF, SAM and m6Anet-oriented modes.
- `resquiggle` supports TSV and PAF output.
- `freq-merge` merges two or more f5c methylation-frequency tables.

Output interpretation, thresholds, pore/model selection and scientific validation remain analysis-specific. See the [upstream command reference](https://hasindu2008.github.io/f5c/docs/commands) and [output documentation](https://hasindu2008.github.io/f5c/docs/output).

## Technical Details

Release: [v1.7-r1](https://github.com/taffish/f5c/tree/v1.7-r1) · [Package manifest](https://github.com/taffish/f5c/blob/66d386ea331877deb49ea176b4558ba06568ee33/taffish.toml) · Image: `ghcr.io/taffish/f5c:1.7-r1`

<details>
<summary>Package overview</summary>

TAFFISH package `1.7-r1` for [f5c 1.7](https://github.com/hasindu2008/f5c), a command-line toolkit for Oxford Nanopore signal indexing, methylation calling, event alignment, resquiggling, and methylation-frequency aggregation.

Package identity:

- name: `f5c`
- command: `taf-f5c`
- kind: `tool`
- version: `1.7-r1`
- image: `ghcr.io/taffish/f5c:1.7-r1`
- native platforms: `linux/amd64`, `linux/arm64`
- upstream release: `v1.7`
- runtime identity: `F5C 1.7`
- TAFFISH app license: Apache-2.0

</details>

<details>
<summary>Installation notes and alternatives</summary>

```bash
taf install f5c
```

</details>

<details>
<summary>What is included</summary>

- `f5c index`
- `f5c call-methylation`
- `f5c eventalign`
- `f5c resquiggle`
- `f5c meth-freq`
- `f5c freq-merge`
- FAST5 through HDF5, including the ONT VBZ HDF5 plugin
- SLOW5/BLOW5 with zstd support
- HTSlib-backed BAM/BAI and FASTA access
- Built-in R9, R10 and RNA004 model paths provided by f5c 1.7
- Experimental `eventalign --read-kmer` output with read positions and read k-mers

This release is a CPU build for native `linux/amd64` and `linux/arm64`. Upstream CUDA and experimental ROCm builds are separate accelerator variants and are not included in this image.

</details>

<details>
<summary>Testing scope</summary>

The offline smoke suite independently checks the exact runtime identity, every
public command interface, SLOW5/BLOW5 indexing, methylation calling,
event alignment including the experimental read-kmer columns, resquiggling, both frequency utilities, a real FAST5
methylation path, and ONT VBZ-compressed FAST5 access. Each formal smoke mode
creates its own inputs and outputs in a fresh container.

These tiny fixtures validate packaging and runtime integration. They do not
replace production-scale benchmarking, GPU validation, pore/model selection,
or study-level scientific validation.

</details>

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: MIT; bundled Scrappie-derived code and VBZ plugin components under MPL-2.0.

### Reproducibility and licensing

The image builds the exact `v1.7` source archive at commit `08441cd9dbc7e48f4a5a977da3a739625f612f12`, verifies source downloads by SHA-256, builds the upstream-selected HTSlib 1.9 locally with remote backends disabled, and uses a checksum-locked minimal HDF5 1.10.8 shared build for local FAST5/VBZ access. It records Debian package and source provenance inside `/opt/f5c/share/provenance/`.

The TAFFISH app repository is Apache-2.0. f5c and bundled slow5lib are MIT-licensed; f5c documents Scrappie-derived MPL-2.0 code, the bundled ONT VBZ plugin is MPL-2.0, and HDF5 retains its upstream license. License texts are retained in `/opt/f5c/share/licenses/`.

### Upstream

- Source: <https://github.com/hasindu2008/f5c>
- Release: <https://github.com/hasindu2008/f5c/releases/tag/v1.7>
- Manual: <https://hasindu2008.github.io/f5c/docs/commands>
- DOI: <https://doi.org/10.1186/s12859-020-03697-x>

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
