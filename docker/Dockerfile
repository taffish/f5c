FROM debian:12-slim AS builder

ARG F5C_VERSION=1.6
ARG F5C_TAG=v1.6
ARG F5C_COMMIT=e8e3942e65a095c05412ca9b15035214cb509e1e
ARG F5C_SOURCE_SHA256=e44536fe23f4455d71ad686db43a01bcc5cb0d48c39c347cac201cc681a51020
ARG HTSLIB_VERSION=1.9
ARG HTSLIB_SOURCE_SHA256=e04b877057e8b3b8425d957f057b42f0e8509173621d3eccaedd0da607d9929a
ARG HDF5_VERSION=1_10_8
ARG HDF5_SOURCE_SHA256=6fcaf2e5f10bb758d2d5fafa7bd0fd560d4047faf6b397fe1278c06e4e9f3564
ARG VBZ_VERSION=1.0.13
ARG VBZ_AMD64_SHA256=76bf507f8fff654cb868f041b224d3b65ebbbaf0d0486747d19d6b7b01e6b8c2
ARG VBZ_ARM64_SHA256=d707f0652ea48cd780b5f1da8b8f6ae3219c67d1a57b63e23df7fc2d665489ee
ARG VBZ_LICENSE_SHA256=393eaf2b92b3d49bea139e39b6fd205b6e99c499999986aec5554586a830dfdd
ARG VBZ_FIXTURE_SHA256=cb575799882aa22bd561692e29863f2448c534d7fed0348aab34b4cb5218ccdf

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
        autoconf \
        automake \
        build-essential \
        bzip2 \
        ca-certificates \
        curl \
        libzstd-dev \
        pkg-config \
        zlib1g-dev; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/f5c-build

RUN set -eux; \
    curl --http1.1 -fSL --retry 5 --retry-delay 2 --retry-all-errors \
      "https://github.com/HDFGroup/hdf5/archive/refs/tags/hdf5-${HDF5_VERSION}.tar.gz" \
      -o hdf5.tar.gz; \
    echo "${HDF5_SOURCE_SHA256}  hdf5.tar.gz" | sha256sum -c -; \
    mkdir hdf5-src; \
    tar -xzf hdf5.tar.gz -C hdf5-src --strip-components=1; \
    cd hdf5-src; \
    ./configure \
      --prefix=/opt/hdf5 \
      --enable-shared \
      --disable-static \
      --disable-hl \
      --disable-hltools \
      --disable-tests \
      --enable-tools \
      --disable-fortran \
      --disable-cxx \
      --disable-parallel \
      --disable-direct-vfd \
      --disable-mirror-vfd \
      --disable-ros3-vfd \
      --with-zlib=/usr \
      --without-szlib; \
    make -j2; \
    make install; \
    install -Dm0644 COPYING /opt/f5c/share/licenses/hdf5/COPYING; \
    cd ..; \
    curl --http1.1 -fSL --retry 5 --retry-delay 2 --retry-all-errors \
      "https://github.com/hasindu2008/f5c/archive/refs/tags/${F5C_TAG}.tar.gz" \
      -o f5c.tar.gz; \
    echo "${F5C_SOURCE_SHA256}  f5c.tar.gz" | sha256sum -c -; \
    mkdir src; \
    tar -xzf f5c.tar.gz -C src --strip-components=1; \
    test "$(sed -n 's/^#define F5C_VERSION "\([^"]*\)"/\1/p' src/src/f5c.h)" = "${F5C_VERSION}"; \
    curl --http1.1 -fSL --retry 5 --retry-delay 2 --retry-all-errors \
      "https://github.com/samtools/htslib/releases/download/${HTSLIB_VERSION}/htslib-${HTSLIB_VERSION}.tar.bz2" \
      -o htslib.tar.bz2; \
    echo "${HTSLIB_SOURCE_SHA256}  htslib.tar.bz2" | sha256sum -c -; \
    mkdir src/htslib; \
    tar -xjf htslib.tar.bz2 -C src/htslib --strip-components=1; \
    cd src/htslib; \
    ./configure \
      --enable-bz2=no \
      --enable-lzma=no \
      --with-libdeflate=no \
      --enable-libcurl=no \
      --enable-gcs=no \
      --enable-s3=no; \
    make -j2; \
    cd ..; \
    autoreconf -fi; \
    CPPFLAGS="-I/opt/hdf5/include" \
      LDFLAGS="-L/opt/hdf5/lib -Wl,-rpath,/opt/f5c/lib" \
      ./configure; \
    make -j2 zstd=1; \
    strip --strip-unneeded f5c; \
    install -Dm0755 f5c /opt/f5c/bin/f5c; \
    mkdir -p /opt/f5c/lib; \
    cp -a /opt/hdf5/lib/libhdf5.so* /opt/f5c/lib/; \
    install -Dm0644 LICENSE /opt/f5c/share/licenses/f5c/LICENSE; \
    install -Dm0644 slow5lib/LICENSE /opt/f5c/share/licenses/slow5lib/LICENSE; \
    install -Dm0644 slow5lib/thirdparty/streamvbyte/LICENSE \
      /opt/f5c/share/licenses/streamvbyte/LICENSE; \
    install -Dm0644 README.md /opt/f5c/share/doc/f5c/README.md; \
    install -Dm0644 docs/f5c.1 /opt/f5c/share/doc/f5c/f5c.1; \
    install -Dm0644 test/ecoli_2kb_region/reads.blow5 \
      /opt/f5c/share/testdata/reads.blow5; \
    install -Dm0644 test/ecoli_2kb_region/draft.fa \
      /opt/f5c/share/testdata/draft.fa; \
    install -Dm0644 test/ecoli_2kb_region/draft.fa.fai \
      /opt/f5c/share/testdata/draft.fa.fai; \
    install -Dm0644 test/ecoli_2kb_region/single_read/read1.fasta \
      /opt/f5c/share/testdata/read1.fasta; \
    install -Dm0644 test/ecoli_2kb_region/single_read/read1.sorted.bam \
      /opt/f5c/share/testdata/read1.sorted.bam; \
    install -Dm0644 test/ecoli_2kb_region/single_read/read1.sorted.bam.bai \
      /opt/f5c/share/testdata/read1.sorted.bam.bai; \
    install -Dm0644 test/ecoli_2kb_region/single_read/meth.exp \
      /opt/f5c/share/testdata/meth-records.tsv; \
    install -Dm0644 \
      test/ecoli_2kb_region/fast5_files/odw_genlab4209_20161213_FN_MN16303_sequencing_run_sample_id_32395_ch85_read2098_strand.fast5 \
      /opt/f5c/share/testdata/read1.fast5

RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "${arch}" in \
      amd64) vbz_sha256="${VBZ_AMD64_SHA256}" ;; \
      arm64) vbz_sha256="${VBZ_ARM64_SHA256}" ;; \
      *) echo "unsupported Debian architecture: ${arch}" >&2; exit 1 ;; \
    esac; \
    vbz_deb="ont-vbz-hdf-plugin_${VBZ_VERSION}_${arch}.deb"; \
    curl --http1.1 -fSL --retry 5 --retry-delay 2 --retry-all-errors \
      "https://github.com/nanoporetech/vbz_compression/releases/download/${VBZ_VERSION}/${vbz_deb}" \
      -o "${vbz_deb}"; \
    echo "${vbz_sha256}  ${vbz_deb}" | sha256sum -c -; \
    dpkg-deb -x "${vbz_deb}" vbz-root; \
    install -Dm0755 vbz-root/usr/local/hdf5/lib/plugin/libvbz_hdf_plugin.so \
      /opt/f5c/hdf5/lib/plugin/libvbz_hdf_plugin.so; \
    curl --http1.1 -fSL --retry 5 --retry-delay 2 --retry-all-errors \
      "https://raw.githubusercontent.com/nanoporetech/vbz_compression/${VBZ_VERSION}/LICENCE.txt" \
      -o vbz-LICENCE.txt; \
    echo "${VBZ_LICENSE_SHA256}  vbz-LICENCE.txt" | sha256sum -c -; \
    install -Dm0644 vbz-LICENCE.txt \
      /opt/f5c/share/licenses/vbz/LICENCE.txt; \
    curl --http1.1 -fSL --retry 5 --retry-delay 2 --retry-all-errors \
      "https://raw.githubusercontent.com/nanoporetech/vbz_compression/${VBZ_VERSION}/test_data/multi_fast5_vbz.fast5" \
      -o vbz.fast5; \
    echo "${VBZ_FIXTURE_SHA256}  vbz.fast5" | sha256sum -c -; \
    install -Dm0644 vbz.fast5 /opt/f5c/share/testdata/vbz.fast5; \
    HDF5_PLUGIN_PATH=/opt/f5c/hdf5/lib/plugin \
      /opt/hdf5/bin/h5dump -d /read_0000173c-bf67-44e7-9a9c-1ad0bc728e74/Raw/Signal \
      -s 0 -c 1 /opt/f5c/share/testdata/vbz.fast5 >/tmp/vbz-probe.txt; \
    grep -F 'DATA {' /tmp/vbz-probe.txt >/dev/null; \
    mkdir -p /opt/f5c/share/provenance; \
    { \
      printf 'upstream_repo=https://github.com/hasindu2008/f5c\n'; \
      printf 'upstream_tag=%s\n' "${F5C_TAG}"; \
      printf 'upstream_commit=%s\n' "${F5C_COMMIT}"; \
      printf 'source_url=https://github.com/hasindu2008/f5c/archive/refs/tags/%s.tar.gz\n' "${F5C_TAG}"; \
      printf 'source_sha256=%s\n' "${F5C_SOURCE_SHA256}"; \
      printf 'htslib_version=%s\n' "${HTSLIB_VERSION}"; \
      printf 'htslib_source_sha256=%s\n' "${HTSLIB_SOURCE_SHA256}"; \
      printf 'slow5lib=bundled upstream subdirectory\n'; \
      printf 'zstd=enabled\n'; \
      printf 'hdf5_version=%s\n' "${HDF5_VERSION}"; \
      printf 'hdf5_source_sha256=%s\n' "${HDF5_SOURCE_SHA256}"; \
      printf 'hdf5=minimal local shared build with local-file VFDs and zlib\n'; \
      printf 'vbz_plugin_version=%s\n' "${VBZ_VERSION}"; \
      printf 'vbz_fixture_sha256=%s\n' "${VBZ_FIXTURE_SHA256}"; \
      printf 'accelerator=CPU-only; CUDA and experimental ROCm not compiled\n'; \
      printf 'compiler=%s\n' "$(g++ --version | sed -n '1p')"; \
    } > /opt/f5c/share/provenance/source.txt

FROM debian:12-slim

LABEL org.opencontainers.image.title="f5c" \
      org.opencontainers.image.description="TAFFISH wrapper for f5c nanopore methylation calling and event alignment" \
      org.opencontainers.image.source="https://github.com/hasindu2008/f5c" \
      org.opencontainers.image.licenses="Apache-2.0 AND MIT AND MPL-2.0 AND HDF5"

ARG F5C_VERSION=1.6

ENV DEBIAN_FRONTEND=noninteractive \
    PATH=/opt/f5c/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    LD_LIBRARY_PATH=/opt/f5c/lib \
    HDF5_PLUGIN_PATH=/opt/f5c/hdf5/lib/plugin

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
        coreutils \
        grep \
        libc-bin \
        libgcc-s1 \
        libstdc++6 \
        libzstd1 \
        mawk \
        zlib1g; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

COPY --from=builder /opt/f5c /opt/f5c
COPY docker/f5c-smoke.sh /opt/f5c/share/testdata/f5c-smoke.sh

RUN set -eux; \
    chmod 0755 /opt/f5c/share/testdata/f5c-smoke.sh; \
    dpkg-query -W -f='${Package}\t${Version}\n' \
      > /opt/f5c/share/provenance/debian-packages.tsv; \
    test "$(f5c --version)" = "F5C ${F5C_VERSION}"; \
    f5c --help 2>&1 | grep -F 'call-methylation' >/dev/null; \
    ldd "$(command -v f5c)" > /tmp/f5c-ldd.txt; \
    if grep -F 'not found' /tmp/f5c-ldd.txt; then exit 1; fi; \
    /opt/f5c/share/testdata/f5c-smoke.sh buildtime /tmp/taf-f5c-buildtime; \
    rm -f /tmp/f5c-ldd.txt

ENV TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=f5c \
    TAFFISH_VERSION=${F5C_VERSION} \
    TAFFISH_RELEASE=1

WORKDIR /work
