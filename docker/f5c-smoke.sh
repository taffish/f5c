#!/bin/sh
set -eu

mode=${1:-}
work=${2:-/tmp/taf-f5c-smoke}
data=/opt/f5c/share/testdata

reset_work() {
    rm -rf "$work"
    mkdir -p "$work"
    trap 'rm -rf "$work"' 0 1 2 3 15
}

copy_signal_case() {
    cp "$data/read1.fasta" "$work/reads.fasta"
    cp "$data/reads.blow5" "$work/reads.blow5"
    cp "$data/draft.fa" "$work/ref.fa"
    cp "$data/draft.fa.fai" "$work/ref.fa.fai"
    cp "$data/read1.sorted.bam" "$work/reads.sorted.bam"
    cp "$data/read1.sorted.bam.bai" "$work/reads.sorted.bam.bai"
}

case "$mode" in
    buildtime)
        reset_work
        test "$(f5c --version)" = 'F5C 1.7'
        f5c --help 2>&1 | grep -F 'call-methylation' >/dev/null
        printf 'chromosome\tstart\tend\tread_name\tlog_lik_ratio\tlog_lik_methylated\tlog_lik_unmethylated\tnum_calling_strands\tnum_cpgs\tsequence\n' \
          > "$work/meth.tsv"
        cat "$data/meth-records.tsv" >> "$work/meth.tsv"
        f5c meth-freq -i "$work/meth.tsv" -o "$work/freq.tsv"
        test -s "$work/freq.tsv"
        ;;
    identity)
        reset_work
        test "$(f5c --version)" = 'F5C 1.7'
        test -s /opt/f5c/share/licenses/f5c/LICENSE
        test -s /opt/f5c/share/licenses/slow5lib/LICENSE
        test -s /opt/f5c/share/licenses/streamvbyte/LICENSE
        test -s /opt/f5c/share/licenses/hdf5/COPYING
        test -s /opt/f5c/share/licenses/vbz/LICENCE.txt
        test -x /opt/f5c/hdf5/lib/plugin/libvbz_hdf_plugin.so
        grep -Fx 'upstream_commit=08441cd9dbc7e48f4a5a977da3a739625f612f12' \
          /opt/f5c/share/provenance/source.txt >/dev/null
        grep -Fx 'hdf5_source_sha256=6fcaf2e5f10bb758d2d5fafa7bd0fd560d4047faf6b397fe1278c06e4e9f3564' \
          /opt/f5c/share/provenance/source.txt >/dev/null
        ldd "$(command -v f5c)" > "$work/ldd.txt"
        ! grep -F 'not found' "$work/ldd.txt" >/dev/null
        ;;
    interfaces)
        reset_work
        f5c --help 2>&1 | grep -F 'call-methylation' >/dev/null
        f5c index --help 2>&1 | grep -F -- '--slow5 FILE' >/dev/null
        f5c call-methylation --help 2>&1 | grep -F 'methylation' >/dev/null
        f5c eventalign --help 2>&1 | grep -F -- '--m6anet' >/dev/null
        f5c eventalign --help 2>&1 | grep -F -- '--read-kmer' >/dev/null
        f5c meth-freq --help 2>&1 | grep -F 'methcalls.tsv' >/dev/null
        f5c freq-merge --help 2>&1 | grep -F 'input1.tsv' >/dev/null
        f5c resquiggle --help 2>&1 | grep -F 'signals.blow5' >/dev/null
        ;;
    index)
        reset_work
        cp "$data/read1.fasta" "$work/reads.fasta"
        cp "$data/reads.blow5" "$work/reads.blow5"
        f5c index --slow5 "$work/reads.blow5" "$work/reads.fasta" -t 1
        test -s "$work/reads.fasta.index"
        test -s "$work/reads.fasta.index.fai"
        test -s "$work/reads.fasta.index.gzi"
        test -s "$work/reads.blow5.idx"
        ;;
    call-methylation)
        reset_work
        copy_signal_case
        f5c index --slow5 "$work/reads.blow5" "$work/reads.fasta" -t 1
        f5c call-methylation \
          -r "$work/reads.fasta" -b "$work/reads.sorted.bam" -g "$work/ref.fa" \
          --slow5 "$work/reads.blow5" --secondary=yes --min-mapq=0 \
          -t 1 -K 8 -B 100K > "$work/methylation.tsv"
        head -n 1 "$work/methylation.tsv" | grep -F 'log_lik_ratio' >/dev/null
        grep -F 'fa9ad683-35c5-4dad-a3af-de7a86b1ffa8' "$work/methylation.tsv" >/dev/null
        ;;
    eventalign)
        reset_work
        copy_signal_case
        f5c index --slow5 "$work/reads.blow5" "$work/reads.fasta" -t 1
        f5c eventalign \
          -r "$work/reads.fasta" -b "$work/reads.sorted.bam" -g "$work/ref.fa" \
          --slow5 "$work/reads.blow5" --secondary=yes --min-mapq=0 \
          --print-read-names --read-kmer -t 1 -K 8 -B 100K > "$work/eventalign.tsv"
        test "$(wc -l < "$work/eventalign.tsv")" -gt 1
        head -n 1 "$work/eventalign.tsv" | grep -F 'reference_kmer' >/dev/null
        head -n 1 "$work/eventalign.tsv" | grep -F 'read_pos' >/dev/null
        head -n 1 "$work/eventalign.tsv" | grep -F 'read_kmer' >/dev/null
        grep -F 'fa9ad683-35c5-4dad-a3af-de7a86b1ffa8' "$work/eventalign.tsv" >/dev/null
        ;;
    resquiggle)
        reset_work
        cp "$data/read1.fasta" "$work/reads.fasta"
        cp "$data/reads.blow5" "$work/reads.blow5"
        f5c index --slow5 "$work/reads.blow5" "$work/reads.fasta" -t 1
        f5c resquiggle "$work/reads.fasta" "$work/reads.blow5" \
          -t 1 -K 8 -B 100K -o "$work/resquiggle.tsv"
        test -s "$work/resquiggle.tsv"
        grep -F 'fa9ad683-35c5-4dad-a3af-de7a86b1ffa8' "$work/resquiggle.tsv" >/dev/null
        ;;
    meth-freq)
        reset_work
        printf 'chromosome\tstart\tend\tread_name\tlog_lik_ratio\tlog_lik_methylated\tlog_lik_unmethylated\tnum_calling_strands\tnum_cpgs\tsequence\n' \
          > "$work/meth.tsv"
        cat "$data/meth-records.tsv" >> "$work/meth.tsv"
        f5c meth-freq -i "$work/meth.tsv" -o "$work/freq.tsv"
        test "$(wc -l < "$work/freq.tsv")" -gt 1
        head -n 1 "$work/freq.tsv" | grep -F 'methylated_frequency' >/dev/null
        grep -F 'tig00000118' "$work/freq.tsv" >/dev/null
        ;;
    freq-merge)
        reset_work
        printf 'chromosome\tstart\tend\tnum_cpgs_in_group\tcalled_sites\tcalled_sites_methylated\tmethylated_frequency\tgroup_sequence\nchr1\t10\t10\t1\t2\t1\t0.500\tACGTA\n' > "$work/a.tsv"
        printf 'chromosome\tstart\tend\tnum_cpgs_in_group\tcalled_sites\tcalled_sites_methylated\tmethylated_frequency\tgroup_sequence\nchr1\t10\t10\t1\t3\t2\t0.667\tACGTA\n' > "$work/b.tsv"
        f5c freq-merge -o "$work/merged.tsv" "$work/a.tsv" "$work/b.tsv"
        test "$(wc -l < "$work/merged.tsv")" -eq 2
        awk -F '\t' 'NR==2 {exit !($5==5 && $6==3)}' "$work/merged.tsv"
        ;;
    fast5)
        reset_work
        mkdir -p "$work/fast5"
        cp "$data/read1.fast5" "$work/fast5/read1.fast5"
        cp "$data/read1.fasta" "$work/reads.fasta"
        cp "$data/draft.fa" "$work/ref.fa"
        cp "$data/draft.fa.fai" "$work/ref.fa.fai"
        cp "$data/read1.sorted.bam" "$work/reads.sorted.bam"
        cp "$data/read1.sorted.bam.bai" "$work/reads.sorted.bam.bai"
        f5c index -d "$work/fast5" "$work/reads.fasta" -t 1
        test -s "$work/reads.fasta.index.readdb"
        grep -F 'fa9ad683-35c5-4dad-a3af-de7a86b1ffa8' \
          "$work/reads.fasta.index.readdb" >/dev/null
        f5c call-methylation \
          -r "$work/reads.fasta" -b "$work/reads.sorted.bam" -g "$work/ref.fa" \
          --secondary=yes --min-mapq=0 -t 1 -K 8 -B 100K \
          > "$work/methylation.tsv"
        head -n 1 "$work/methylation.tsv" | grep -F 'log_lik_ratio' >/dev/null
        grep -F 'fa9ad683-35c5-4dad-a3af-de7a86b1ffa8' \
          "$work/methylation.tsv" >/dev/null
        ;;
    vbz)
        reset_work
        mkdir -p "$work/fast5"
        cp "$data/vbz.fast5" "$work/fast5/vbz.fast5"
        printf '>0000173c-bf67-44e7-9a9c-1ad0bc728e74\nACGTACGTACGTACGTACGT\n' \
          > "$work/reads.fasta"
        f5c index -d "$work/fast5" "$work/reads.fasta" -t 1
        test -s "$work/reads.fasta.index.readdb"
        grep -F '0000173c-bf67-44e7-9a9c-1ad0bc728e74' \
          "$work/reads.fasta.index.readdb" >/dev/null
        ;;
    *)
        echo 'usage: f5c-smoke.sh {buildtime|identity|interfaces|index|call-methylation|eventalign|resquiggle|meth-freq|freq-merge|fast5|vbz} [workdir]' >&2
        exit 2
        ;;
esac
