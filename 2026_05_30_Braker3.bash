#!/bin/bash
#SBATCH --job-name=braker
#SBATCH --output=braker_%j.out
#SBATCH --error=braker_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --mem=30G
#SBATCH --time=7-00:00:00
#SBATCH --partition=longjobs
#SBATCH --chdir=/scratch/haskeland/braker_output/

module purge
module load Python/3.11.5-GCCcore-13.2.0
module load SAMtools/1.16.1-GCC-11.3.0

export BRAKER_SIF=/scratch/haskeland/containers/braker3.sif
export TMPDIR=/scratch/haskeland/apptainer_tmp/

# List of BAMs
SAMPLES=("17_S2" "18_S3" "21B_S5" "13_S1" "RNA_22b" "RNA_23" "36_S12" "20_S4" "32_S8")

echo "==> Started constructing merged BAM file"

# Construct BAM file paths
BAM_LIST=()
for SAMPLE in "${SAMPLES[@]}"; do
  BAM_PATH="/scratch/haskeland/hisat/output_align/${SAMPLE}.sorted.bam"
  if [[ -f "$BAM_PATH" ]]; then
    BAM_LIST+=("$BAM_PATH")
  else
    echo "Warning: BAM not found for sample $SAMPLE: $BAM_PATH"
  fi
done

# Output merged BAM
MERGED_BAM="/scratch/haskeland/braker_output/merged.bam"

# Merge BAMs
samtools merge -@ 20 "$MERGED_BAM" "${BAM_LIST[@]}"
samtools index "$MERGED_BAM"

echo "==> Finished constructing merged BAM file"

# Run BRAKER3
apptainer exec \
  --bind /scratch/haskeland \
  "$BRAKER_SIF" \
  braker.pl \
  --genome=/scratch/haskeland/RepeatMasker/Gciliata_final_assembly_jelly.unmasked.fasta.masked \
  --bam="$MERGED_BAM" \
  --prot_seq=/scratch/haskeland/protein_hints/Viridiplantae.fa \
  --species=Grindelia_ciliata \
  --softmasking \
  --threads=20 \
  --workingdir=/scratch/haskeland/braker_output \
  --gff3