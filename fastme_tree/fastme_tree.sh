#!/bin/bash
#SBATCH --job-name=phylot
#SBATCH --output=masht.out
#SBATCH --error=masht.err
#SBATCH --qos=general


eval "$(/home/FCAM/rmoyo/bin/micromamba shell hook --shell bash)"
micromamba activate phylo310
export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:$LD_LIBRARY_PATH

mash sketch -o leptospira *.fasta *.fna

mash triangle leptospira.msh > mash.dist

python3 Mash_Phylip.py mash.dist mash.phylip

fastme -i mash.phylip -o mash_tree.nwk
