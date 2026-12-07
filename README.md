# variant-calling-benchmark

A reproducible germline variant-calling pipeline (BWA-MEM, samtools, bcftools) benchmarked against a known truth set on simulated human chr20 data.

## Question
How does sequencing coverage affect SNP calling accuracy?

## Method
1. Reference: GRCh38 chr20 (UCSC)
2. Simulate 150 bp paired-end reads with wgsim, planting known SNPs and indels (truth set recorded)
3. Align with BWA-MEM, sort and index with samtools
4. Call variants with bcftools mpileup | call
5. Convert planted variants to a truth VCF and compare with bcftools isec

## Results (SNPs only, chr20)

| Coverage | True pos. | False pos. | False neg. | Precision | Recall | F1 |
|---|---|---|---|---|---|---|
| ~4.6x | 31,975 | 1,208 | 31,907 | 96.4% | 50.1% | 65.9% |
| ~9x | 46,544 | 48 | 17,338 | 99.9% | 72.9% | 84.3% |
| ~18x | 58,347 | 0 | 5,535 | 100.0% | 91.3% | 95.5% |

![Coverage benchmark](figures/coverage_benchmark.png)

## What I learned
- Each doubling of coverage raised recall: 50% to 73% to 91% because more reads cover each planted SNP.
- False positives fell from 1,208 to 48: with more reads, random sequencing errors are outvoted.
- Recall stays below 100% mainly because heterozygous SNPs need more depth than homozygous ones.
- Recall kept rising at 18x (91.3%) with zero false positives, so even 18x has not reached a plateau.
- An empty VCF usually means a problem upstream, so check the BAM first.

## Limitations
- Simulated reads, not real sequencing data; real data will be harder.
- Only SNPs were benchmarked. Indels were too few to evaluate.
- Exact allele matching only; no genotype comparison.

- Both depths share one truth set: 4.6x is a half-subsample (samtools -s) of the seeded 9x reads (wgsim -S 42).

## Tools
BWA 0.7.19, samtools, bcftools, wgsim, Python/matplotlib, Conda.

## Next steps
Compare callers (bcftools vs GATK/DeepVariant), and benchmark on real GIAB HG002 data with hap.py.

## How to reproduce

```bash
conda activate smk2   # needs bwa, samtools, bcftools, wgsim, snakemake, matplotlib
snakemake --cores 4   # simulates reads (seed 42), aligns, calls, scores 4.6x/9x/18x
python make_chart.py
```

All depths are scored against one truth set (wgsim -S 42); 4.6x is a half-subsample of the 9x BAM. The 18x alignment is the slowest step (about 20 minutes).
