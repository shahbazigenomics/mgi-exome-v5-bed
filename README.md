# MGI Exome Capture V5: how to get the BED in hg19 and (approximate) hg38

This repository documents how to obtain a BED file for the **MGIEasy Exome Capture V5 Probe Set** and how an hg38 version was derived from it. It contains a recipe, checksums and notes. It does **not** contain an official MGI file.

## Read this first: what this is and is not

- **Not an official MGI file.** The hg19 source is the UCSC Genome Browser table `MGI_Exome_Capture_V5` (track `exomeProbesets`, database hg19), which UCSC credits to MGI Tech. UCSC lists its data as last updated **2021-01-05**. It may not be the newest V5 design.
- **hg19 file: unmodified UCSC data.** 211,857 regions, 69.08 Mb (69,076,550 bp). Coordinates are 0-based BED.
- **hg38 file: an approximation.** It is the hg19 file converted with UCSC liftOver (chain `hg19ToHg38.over.chain.gz`, `-multiple`), then restricted to chr1-22, X, Y, M and merged. Command-line run of `make_hg38.sh` (macOS, bioconda liftOver): 163 of 211,857 regions (0.08%) did not map; 211,703 regions after lifting (a few regions split); after dropping alt/random/unplaced contigs and merging overlaps: **211,388 regions, 69,323,579 bp (69.32 Mb)**. An earlier run with the UCSC LiftOver web tool gave slightly different numbers (211,379 regions, 69,323,066 bp), so the hg38 file and its md5 depend on the liftOver version and settings. Probe or target edges can shift by a few bases.
- **Probe or target?** It is not confirmed whether this UCSC table holds the probe footprint or the target regions. UCSC's track description says target regions are the ones normally used for coverage analysis. For Picard CollectHsMetrics you need bait and target files separately, and this repository cannot supply them.
- **Build check.** The hg19 build was inferred from coordinates (largest chr1 end 249,212,581 exceeds hg38 chr1 length 248,956,422), not from a statement in the file. A BED file has no build field.
- **Not for clinical use or reporting.** For anything official, ask MGI / Complete Genomics for the design files for your kit lot and genome build.
- **Redistribution.** No licence for the MGI design data was found. The BED files are therefore not included here. Generate them yourself from the source with the recipe below, and check UCSC and MGI terms before redistributing them.
- **Recipe run once.** `make_hg38.sh` was run end to end once on macOS. The hg19 md5 reproduced exactly. The hg38 md5 may differ on your machine (see above). Compare region counts and total size with `CHECKSUMS.txt`; small differences are expected.

## Only use it if the genome build matches your data

The BED must come from the same assembly as the reference your BAMs were aligned to. A mismatch gives no error, only wrong depth and on-target numbers. Check your BAM:

```
samtools view -H sample.bam | grep -w "SN:chr1"
# LN:249250621 = hg19    LN:248956422 = hg38
```

## Recipe

Requires the UCSC tools `bigBedToBed` and `liftOver`, plus `curl` and `awk`. (`samtools` is only needed for the BAM build check above.) If `hgdownload.soe.ucsc.edu` is unreachable from your network, try the mirror `hgdownload.cse.ucsc.edu` or download the two files in a browser into the same folder; the script skips files that already exist.

```
bash make_hg38.sh
```

## Expected values (from the author's run)

See `CHECKSUMS.txt`. The hg38 files from `make_hg38.sh` total about 69.32 Mb after dropping alt/random/unplaced contigs and merging.

**Cross-check with a published value.** An independent 2025 comparison of exome kits (University of Southampton, https://eprints.soton.ac.uk/505280/) lists "Easy Exome Capture V5" (MGI) with a target size of **69,335,731 bp**. The UCSC LiftOver web-tool hg38 file, merged with all contigs kept (including alt/random), totals exactly **69,335,731 bp**, the same figure to the base. The files made by `make_hg38.sh` are slightly smaller only because they drop alt/random/unplaced contigs. This supports that the UCSC table is the same V5 design the paper used. It does **not** show that the file is an official MGI file: the paper says its BED files came from the manufacturer's website or a data-sharing contact, and its authors may have produced the hg38 coordinates the same way.

## Sources

- UCSC Table Browser, database hg19, track Exome Probesets, table `MGI_Exome_Capture_V5`
- UCSC LiftOver, chain file `hg19ToHg38.over.chain.gz`
- MGI product page: MGIEasy Exome Capture V5 Probe Set (stated design size 69 Mb)

## Licence

The README and `make_hg38.sh` are released under the MIT licence (see `LICENSE`). The licence covers only the text and script in this repository. It does **not** cover the MGI probe design or UCSC data that the script downloads; those remain under their owners' terms.
