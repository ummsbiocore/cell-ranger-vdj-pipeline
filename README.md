The cellranger (v9.0.0) vdj pipeline can be used to analyze sequencing data produced from Chromium Single Cell 5' V(D)J libraries. It takes FASTQ files from V(D)J libraries and performs sequence assembly and paired clonotype calling. It uses the Chromium cellular barcodes and UMIs to assemble V(D)J transcripts per cell. Clonotypes and CDR3 sequences are output as a .vloupe file which can be loaded into Loupe V(D)J Browser.

**Suggested pipelines based on library type: **

| library type | Cell Ranger Pipeline |
| -------- | -------- |
| 3' Gene Expression     | count     |
| 3' Gene Expression + Antibody/CRISPR Guide Capture     | count     |
| Antibody Capture only     | count     |
| 3' Gene Expression + Cell Multiplexing (+ Antibody/CRISPR Guide Capture)     | multi     |
| Flex Gene Expression (+ Antibody/CRISPR Guide Capture)    | multi     |
| 5' V(D)J only     | vdj     |
| 5' Gene Expression only    | count     |
| Antibody Capture (+ Gene Expression)     | count     |
| CRISPR (FB) + Gene Expression     | count     |
| 5' Gene Expression + V(D)J (+ FB)    | multi     |
| 5' Gene Expression + V(D)J + Antigen Capture (BEAM) (+ Antibody Capture)     | multi     |


Steps:
  1. Cellranger vdj for main analysis
	2. FastQC and MultiQC for read quality metrics.
  
Please check following web site for detailed information: <a href="https://www.10xgenomics.com/support/software/cell-ranger/latest/analysis/running-pipelines/cr-5p-vdj" target="_blank">10x Genomics - Cell Ranger VDJ</a>

Inputs: 
  - R1, R2 as paired collection


Program Versions:
  - Cell Ranger ATAC (v9.0.0)
