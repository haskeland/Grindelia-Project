#!/bin/bash
#SBATCH --job-name=hisat2_RADseq
#SBATCH --output=/scratch/haskeland/hisat2_%j.out
#SBATCH --error=/scratch/haskeland/hisat2_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --mem=64G
#SBATCH --time=48:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/Radtags/

# Load modules
module load HISAT2/2.2.1-gompi-2022a
module load SAMtools/1.16.1-GCC-11.3.0

# HISAT2 index prefix
INDEX_PREFIX="/scratch/haskeland/hisat/output_index/Gciliata"

# Directory list
Directories1=("Gc1_radtags" "Gc2_radtags" "Gc3_radtags")
Directories2=("A" "B" "C" "D")

# Loop through all sample folders
for dir1 in "${Directories1[@]}"; do
  for dir2 in "${Directories2[@]}"; do
    echo "Searching in ${dir1}/${dir2}..."

    for R1 in /scratch/haskeland/Radtags/${dir1}/${dir2}/*.fq.gz; do
      # Skip if it's actually an R2 file
      [[ "$R1" == *.2.fq.gz ]] && continue

      [[ -e "$R1" ]] || { echo "No R1 files in ${dir1}/${dir2}, skipping..."; break; }

      R2="${R1/.fq.gz/.2.fq.gz}"
      SAMPLE=$(basename "$R1" .fq.gz)

      if [[ ! -f "$R2" ]]; then
        echo "Missing R2 for $SAMPLE in ${dir1}/${dir2}, skipping..."
        continue
      fi

      echo "Aligning $SAMPLE..."
      SAM="${SAMPLE}.sam"
      BAM="${SAMPLE}.sorted.bam"

      hisat2 -p 20 -x "$INDEX_PREFIX" -1 "$R1" -2 "$R2" -S "$SAM"
      samtools view -@ 20 -bS "$SAM" | samtools sort -@ 20 -o "$BAM"
      samtools index "$BAM"
      rm "$SAM"
    done
  done
done
