#!/bin/bash
#SBATCH --job-name=RepeatCounter
#SBATCH --output=/scratch/haskeland/logs/RepeatCounter_%j.out
#SBATCH --error=/scratch/haskeland/logs/RepeatCounter_%j.err
#SBATCH --ntasks=1
#SBATCH --mem=6G
#SBATCH --time=24:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

# Load modules
module load BEDTools/2.27.1-foss-2018b
module load SAMtools/1.9-foss-2018b

# Set paths
cd /scratch/haskeland/RepeatCounter/
fasta="Gciliata_final_assembly_jelly.unmasked.fasta.masked"
faidx="${fasta}.fai"
contigs_file="kept_contigs.txt"
genome_file="kept_contigs.genome"
windows_bed="sliding_windows.bed"
repeat_density_out="repeat_density_windows.tsv"
fasta_windows_out="windows.fa"
lowercase_out="repeat_density_lowercase.txt"
circos_out="repeat_density_10kb_1kb.filtered.txt"

# Step 1: Index FASTA if needed
if [ ! -f "$faidx" ]; then
  echo "Indexing FASTA..."
  samtools faidx "$fasta"
fi

# Step 2: Extract contigs of interest
echo "Filtering contigs..."
grep -Ff "$contigs_file" "$faidx" > "$genome_file"

# Step 3: Create sliding windows (10kb windows, 1kb step)
echo "Generating sliding windows..."
bedtools makewindows -g "$genome_file" -w 10000 -s 1000 > "$windows_bed"

# Step 4: Extract sequences for each window
echo "Extracting window sequences..."
bedtools getfasta -fi "$fasta" -bed "$windows_bed" -fo "$fasta_windows_out"

# Step 5: Calculate repeat density as fraction of lowercase bases
echo "Calculating lowercase repeat content..."
awk '/^>/ {if(seq) print seq; print; seq=""} /^[^>]/ {seq=seq $0} END {print seq}' "$fasta_windows_out" \
| awk 'BEGIN{OFS="\t"} /^>/ {header=$0; next} \
{ len = length($0); \
  lower = gsub("[acgt]", "", $0); \
  # gsub returns count of matches
  print header, 0, len, lower / len }' > "$lowercase_out"

# Optional: Step 6 — if using bedtools nuc output instead (legacy fallback)
# NOTE: This only works if you're using BEDTools ≥2.29.0 and your FASTA has lowercase
# awk 'BEGIN{OFS="\t"} NR>1 {print $1, $2, $3, $14}' "$repeat_density_out" > "$circos_out"

echo "Repeat density calculation complete."
