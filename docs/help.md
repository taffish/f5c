f5c 1.7-r1 - nanopore signal analysis

USAGE
  taf-f5c f5c COMMAND [OPTIONS]
  taf-f5c -- --help
  taf-f5c -- --version

COMMANDS
  index              link basecalled reads to FAST5 or SLOW5/BLOW5 signals
  call-methylation   produce per-read methylation calls
  meth-freq          aggregate calls into methylation frequencies
  eventalign         align raw signal events to reference k-mers
  freq-merge         merge two or more frequency tables
  resquiggle         align raw signal directly to basecalled reads

REQUIRED INPUT LOGIC
  1. Basecall the nanopore data to FASTA or FASTQ.
  2. Align reads to a reference, then coordinate-sort and index the BAM.
  3. Supply matching raw signals as FAST5 or SLOW5/BLOW5.
  4. Run f5c index before call-methylation or eventalign.

  Read identifiers must agree across reads, BAM and signal files.
  Analysis commands normally need BAM + BAI and reference FASTA + FAI.

SLOW5/BLOW5 EXAMPLE
  taf-f5c f5c index --slow5 reads.blow5 reads.fastq

  taf-f5c f5c call-methylation \
    -r reads.fastq -b reads.sorted.bam -g reference.fa \
    --slow5 reads.blow5 -t 8 > methylation.tsv

  taf-f5c f5c meth-freq \
    -i methylation.tsv -o methylation-frequency.tsv

EVENT ALIGNMENT
  taf-f5c f5c eventalign \
    -r reads.fastq -b reads.sorted.bam -g reference.fa \
    --slow5 reads.blow5 --print-read-names -t 8 > eventalign.tsv

  Experimental read-kmer output adds read_pos and read_kmer columns:
    taf-f5c f5c eventalign \
      -r reads.fastq -b reads.sorted.bam -g reference.fa \
      --slow5 reads.blow5 --print-read-names --read-kmer \
      -t 8 > eventalign-with-read-kmers.tsv

FAST5 EXAMPLE
  taf-f5c f5c index -d fast5-directory reads.fastq

  Modern VBZ-compressed FAST5 is supported by the bundled ONT VBZ plugin.
  HDF5_PLUGIN_PATH is configured automatically.

OTHER OUTPUTS
  eventalign also exposes upstream PAF, SAM and m6Anet-oriented modes.
  resquiggle can write TSV or PAF.
  freq-merge accepts at least two f5c frequency tables.

PATHS AND FILES
  Work with data beneath the current directory so TAFFISH can map it into
  the container. For data elsewhere, configure an additional bind mount.
  Commands write files to paths you provide or stream results to stdout.
  TAFFISH can select Docker, Podman or Apptainer when available.
  Prefer paths without spaces. For a path containing spaces, pass literal
  single quotes inside the shell argument, for example:
    taf-f5c f5c index --slow5 "'reads signal.blow5'" \
      "'reads input.fastq'"

BOUNDARIES
  This is a CPU-only build for native linux/amd64 and linux/arm64.
  CUDA and experimental ROCm upstream variants are not included.
  POD5 is not a direct f5c 1.7 input format.
  f5c does not basecall, align, sort/index BAM, or convert signal formats.
  Prepare those inputs with suitable basecalling, alignment, SAMtools,
  slow5tools or blue-crab workflows before running this app.
  Remote HTS/cloud input backends are disabled; use local mounted files.

HELP
  taf-f5c f5c --help
  taf-f5c f5c COMMAND --help

WRAPPER OPTIONS
  taf-f5c --help       Show this TAFFISH help.
  taf-f5c --version    Show the TAFFISH package version.
  taf-f5c --compile    Print the generated runner shell.
  taf-f5c -- --help    Pass --help to the default f5c command.

UPSTREAM
  https://hasindu2008.github.io/f5c/docs/commands
