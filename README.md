# MGI Exome Capture V5: how to get the BED in hg19 and (approximate) hg38

This repository documents how to obtain a BED file for the **MGIEasy Exome Capture V5 Probe Set** and how an hg38 version was derived from it. It contains a recipe, checksums and notes. It does **not** contain an official MGI file.

## Read this first: what this is and is not

- **Not an official MGI file.** The hg19 source is the UCSC Genome Browser table `MGI_Exome_Capture_V5` (track `exomeProbesets`, database hg19), which UCSC credits to MGI Tech. UCSC lists its data as last updated **2021-01-05**. It may not be the newest V5 design.
- **hg19 file: unmodified UCSC data.** 211,857 regions, 69.08 Mb (69,076,550 bp). Coordinates are 0-based BED.
- **hg38 file: an approximation.** It is the hg19 file converted with UCSC liftOver, then merged and restricted to chr1-22, X, Y, M. The lifted file has a net 184 fewer regions (0.09%) than the source; the exact number of unmapped regions was not checked. 223 overlapping regions appeared after lifting and were merged, and about 42 regions on alt/random/unplaced contigs were dropped. Probe or target edges can shift by a few bases. The merged result has 211,379 regions and 69.32 Mb.
- **Probe or target?** It is not confirmed whether this UCSC table holds the probe footprint or the target regions. UCSC's track description says target regions are the ones normally used for coverage analysis. For Picard CollectHsMetrics you need bait and target files separately, and this repository cannot supply them.
- **Build check.** The hg19 build was inferred from coordinates (largest chr1 end 249,212,581 exceeds hg38 chr1 length 248,956,422), not from a statement in the file. A BED file has no build field.
- **Not for clinical use or reporting.** For anything official, ask MGI / Complete Genomics for the design files for your kit lot and genome build.
- **Redistribution.** No licence for the MGI design data was found. The BED files are therefore not included here. Generate them yourself from the source with the recipe below, and check UCSC and MGI terms before redistributing them.
- **Recipe not run by the author on this exact script.** The hg38 file was made with the UCSC LiftOver web tool (hg19 to hg38, "allow multiple output regions" ticked, minimum remap ratio 0.95). `make_hg38.sh` reproduces those steps on the command line, but it has not been run end to end. Compare your output with `CHECKSUMS.txt`; small differences are possible.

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

See `CHECKSUMS.txt`. The hg38 total after merging was 69.32 Mb. An independent 2025 comparison of exome kits (University of Southampton, https://eprints.soton.ac.uk/505280/) reports a V5 target size of 69,335,731 bp. This is close but is not proof that the two files are the same design. Check that reference before relying on it.

## Sources

- UCSC Table Browser, database hg19, track Exome Probesets, table `MGI_Exome_Capture_V5`
- UCSC LiftOver, chain file `hg19ToHg38.over.chain.gz`
- MGI product page: MGIEasy Exome Capture V5 Probe Set (stated design size 69 Mb)
