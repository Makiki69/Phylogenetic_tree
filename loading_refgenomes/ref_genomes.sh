#!/bin/bash
#SBATCH --job-name=ref_genome
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=1-00:00:00
#SBATCH --qos=general
#SBATCH --output=%x-%j.out
#SBATCH --mail-user=user_email
#SBATCH --mail-type=ALL

source ~/miniforge3/bin/activate
conda activate base

REFDIR=~/Genomic_Data/references
FASTA_DIR=$REFDIR/fasta
GFF_DIR=$REFDIR/gff
GBK_DIR=$REFDIR/gbk

mkdir -p $FASTA_DIR $GFF_DIR $GBK_DIR

REFERENCE_LIST=$REFDIR/reference_list.txt

echo "Starting FTP Downloads"

while read -r ACC; do

        ACC=$(echo "$ACC" | tr -d '\r')

        echo "Processing $ACC"

        [[$ACC != GCA* && $ACC != GCF* ]] && echo "Skipping $ACC" && continue

        datasets download genome accession "$ACC" \
                --include genome \
                --include gff3 \
                --include gbff \
                --filename "${ACC}.zip"

        unzip -q "${ACC}.zip" -d "${ACC}_data"

        FA=$(find "${ACC}_data"/ncbi_dataset/data/*/*.fna* -maxdepth 1 -type f -name "*.fna*")
        [[ -n "$FA" ]] && cp "$FA" "${FASTA_DIR}/${ACC}.fna"

        GF=$(find "${ACC}_data"/ncbi_dataset/data/*/*.gff* -maxdepth 1 -type f -name "*.gff*")
        [[ -n "$GF" ]] && cp "$GF" "${GFF_DIR}/${ACC}.gff"

        GB=$(find "${ACC}_data"/ncbi_dataset/data/*/* -maxdepth 1 -type f -name "*.gbff*")
        [[ -n "$GB" ]] && cp "$GB" "${GBK_DIR}/${ACC}.gbff"

        rm -rf "${ACC}_data" "${ACC}.zip"
        echo "Finished $ACC"

done < "$REFERENCE_LIST"
