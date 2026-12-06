#!/usr/bin/env bash
# Rebuild the hg19 and approximate hg38 MGI V5 BED files from UCSC sources.
# Requires: curl, bigBedToBed, liftOver, awk, sort.
# Run end to end once on macOS (bioconda liftOver). hg19 md5 reproduced; hg38 md5 may vary
# with the liftOver version. Compare counts and sizes with CHECKSUMS.txt.
set -euo pipefail

BB=MGI_Exome_Capture_V5.bb
CHAIN=hg19ToHg38.over.chain.gz

# 1. hg19 source (UCSC, unmodified)
[ -f "$BB" ]    || curl -fO https://hgdownload.soe.ucsc.edu/gbdb/hg19/exomeProbesets/$BB
[ -f "$CHAIN" ] || curl -fO https://hgdownload.soe.ucsc.edu/goldenPath/hg19/liftOver/$CHAIN
bigBedToBed "$BB" MGI_Exome_Capture_V5.hg19.bed

# 2. liftOver. -multiple needs a unique name in column 4.
awk 'BEGIN{OFS="\t"} {print $1,$2,$3,"r"NR}' MGI_Exome_Capture_V5.hg19.bed > hg19.named.bed
liftOver -multiple hg19.named.bed "$CHAIN" hg38.raw.bed hg38.unmapped.bed

# 3. keep primary contigs, drop alt/random/unplaced, 3 columns, sort, merge overlaps
cut -f1-3 hg38.raw.bed \
 | grep -E '^chr([0-9]+|X|Y|M)[[:space:]]' \
 | sort -k1,1 -k2,2n \
 | awk 'BEGIN{OFS="\t"} $1!=p||$2>e{if(p!="")print p,b,e; p=$1;b=$2;e=$3;next} $3>e{e=$3} END{print p,b,e}' \
 > MGI_Exome_Capture_V5.hg38.lifted.merged.bed

wc -l MGI_Exome_Capture_V5.hg19.bed hg38.unmapped.bed MGI_Exome_Capture_V5.hg38.lifted.merged.bed
awk '{s+=$3-$2} END{print s/1e6 " Mb (hg38 merged)"}' MGI_Exome_Capture_V5.hg38.lifted.merged.bed
