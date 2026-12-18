# Whole-Genome Distance Phylogeny of *Leptospira*

This repository documents a SLURM-based workflow for downloading reference bacterial genomes and estimating genomic relationships with **Mash** and **FastME**. The resulting tree is **distance-based**, not a core-genome SNP or maximum-likelihood phylogeny.

## Repository layout

```text
Phylogenetic_tree/
├── loading_refgenomes/
│   └── ref_genomes.sh       # NCBI reference genome retrieval
└── fastme_tree/
    ├── fastme_tree.sh       # Mash sketch, distance calculation, FastME
    └── mash_phylip.py      # Mash triangle to PHYLIP matrix
```

> The original shell script calls `Mash_Phylip.py`, whereas the repository screenshot shows `mash_phylip.py`. Linux is case-sensitive: use the actual filename consistently.

## Software and environment

| Stage | Tools | Environment in supplied script |
|---|---|---|
| Reference retrieval | NCBI Datasets CLI, `unzip`, Bash | Conda `base` |
| Genomic distance | Mash | Micromamba `phylo310` |
| Matrix conversion | Python 3 | Micromamba `phylo310` |
| Tree reconstruction | FastME | Micromamba `phylo310` |
| Scheduling | SLURM | Mantis HPC |

Versions of NCBI Datasets, Mash, FastME and Python were **not recorded** in the provided scripts. For reproducibility, capture `datasets version`, `mash --version`, `fastme --help` (or your installed version command), and `python3 --version`, along with the environment export.

## HPC resource requests

| Script | CPUs | Memory | Wall time | QOS |
|---|---:|---:|---:|---|
| `ref_genomes.sh` | 4 | 16 GB | 24 h | `general` |
| `fastme_tree.sh` | Not specified | Not specified | Not specified | `general` |

The FastME job therefore depends on site defaults. **Do not interpret these requests as measured resource consumption.** Retrieve actual job metrics where available:

```bash
sacct -j JOB_ID --format=JobID,JobName,Elapsed,AllocCPUS,ReqMem,MaxRSS,State
```

`MaxRSS` may be reported per job step rather than as a single peak for the whole job.

## 1. Download reference genomes

The reference script reads one NCBI assembly accession per line from:

```text
~/Genomic_Data/references/reference_list.txt
```

Accepted accession prefixes are `GCA` and `GCF`. Example list:

```text
GCF_000000000.1
GCA_000000000.1
```

**The accession numbers above are format examples, not real recommended references.** Replace them with verified NCBI accessions relevant to your study.

The script requests three NCBI Datasets products per accession:

- Genome FASTA (`.fna`) to `~/Genomic_Data/references/fasta/`
- GFF3 annotations (`.gff`) to `~/Genomic_Data/references/gff/`
- GenBank annotations (`.gbff`) to `~/Genomic_Data/references/gbk/`

Submit from a directory where the input list and output paths are accessible:

```bash
sbatch loading_refgenomes/ref_genomes.sh
```

### Fixes needed in the supplied reference script

1. Correct the Bash accession test: `[[ "$ACC" != GCA* && "$ACC" != GCF* ]]` (the original has missing spaces).
2. Skip blank lines and comments in `reference_list.txt`.
3. Set a real `--mail-user` address or remove the directive.
4. Verify that the NCBI Datasets CLI syntax and downloaded archive structure match the installed version.
5. Use quoted paths and a dedicated temporary download directory. The original uses relative ZIP/extraction paths and deletes them after copying.
6. Verify each `.fna`, `.gff`, and `.gbff` was actually copied; do not silently treat missing files as success.
7. Check whether the cluster permits downloads from compute nodes.

## 2. Compute genomic distances

The supplied `fastme_tree.sh` uses these commands:

```bash
mash sketch -o leptospira *.fasta *.fna
mash triangle leptospira.msh > mash.dist
python3 mash_phylip.py mash.dist mash.phylip
fastme -i mash.phylip -o mash_tree.nwk
```

Run from the directory containing the genome FASTA files and the conversion script, or update the paths explicitly. The wildcards must match at least one file, and sample names must be unique and traceable to accession IDs. Mash uses default sketch and k-mer parameters in this script; record the installed Mash version and defaults. No reference-based alignment is performed.

**Important:** The original FastME command ends with `mash_tree.nwk:`. Remove the trailing colon. The original script also uses `export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:$LD_LIBRARY_PATH`; with `set -u`, an unset `LD_LIBRARY_PATH` needs safe expansion such as `${LD_LIBRARY_PATH:-}`.

## 3. Convert Mash triangular output to PHYLIP

`mash_phylip.py` reads the number of genomes from the first line of `mash.dist`, fills a symmetric matrix from the lower triangle, and writes a PHYLIP-style distance matrix (`mash.phylip`).

Before using the matrix with FastME, check:

- The first line's genome count equals the number of matrix rows.
- Row `i` contains the expected number of triangular distances.
- Distances are finite, nonnegative, and symmetric after conversion.
- Diagonal values are zero.
- Labels are unique and acceptable to FastME; spaces are replaced with underscores, but long names may still require normalization.
- All input genomes are represented exactly once.

The supplied converter does **not** currently implement these validation checks. Its output should be reviewed before tree inference.

## 4. Reconstruct and view the tree

FastME reads `mash.phylip` and writes `mash_tree.nwk` in Newick format. The tree can be viewed in **iTOL**, **FigTree**, or R with **ape**.

The supplied script does not specify a FastME inference method or bootstrap procedure. Record the defaults for the installed FastME version. Do not report bootstrap support unless support was actually calculated.

## Outputs

| File | Meaning |
|---|---|
| `leptospira.msh` | Mash genome sketch |
| `mash.dist` | Mash triangular distance output |
| `mash.phylip` | Converted square distance matrix |
| `mash_tree.nwk` | FastME Newick tree |
| SLURM `.out` / `.err` | Run logs |

## Interpretation and limitations

- Mash estimates genomic dissimilarity from k-mer sketches. Mash distance is not ANI, a SNP count, or a calibrated time estimate.
- Poor assemblies, missing sequence, contamination, and uneven taxon sampling can affect distances and topology.
- A distance tree is useful for exploratory clustering and broad genomic relationships, but close-isolate inference may warrant a core-genome SNP or single-copy-orthologue phylogeny.
- Include suitable outgroups and reference diversity before interpreting rooting or species relationships. The script does not explicitly root the tree.
- Preserve accession versions, original FASTA files, software versions, matrix labels, and job logs.

## Reproducibility checklist

- [ ] Reference accession list and download date recorded
- [ ] All reference files verified
- [ ] Input assemblies quality checked
- [ ] Software versions and Mash defaults recorded
- [ ] FASTA sample labels unique
- [ ] PHYLIP matrix validated
- [ ] FastME settings recorded
- [ ] SLURM job ID and actual usage recorded
- [ ] Newick tree and intermediate matrices archived

## Author

**Rosemary Moyo** · University of Connecticut · GitHub: [Makiki69](https://github.com/Makiki69)
