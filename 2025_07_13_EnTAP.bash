#!/bin/bash
#SBATCH --job-name=entap
#SBATCH --output=entap_%j.out
#SBATCH --error=entap_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=60G
#SBATCH --time=48:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

# Load Apptainer
module purge
module load Perl/5.36.0-GCCcore-12.2.0

# Set paths
SIF=/scratch/haskeland/containers/entap.sif
CONFIG=/scratch/haskeland/Entap/2025_07_09_confi.ini
PARAM=/scratch/haskeland/Entap/entap_run.params
INPUT=/scratch/haskeland/braker_output/Augustus/augustus.hints.aa
EGGNOG_DATA=/scratch/haskeland/software/eggnog-mapper-2.1.12/data
CLEANED_INPUT=/scratch/haskeland/braker_output/Augustus/augustus.hints.clean.aa

# Run EnTAP
apptainer exec \
  --bind /scratch/haskeland:/scratch/haskeland \
  --bind ${EGGNOG_DATA}:${EGGNOG_DATA} \
  ${SIF} \
  EnTAP \
    --entap-ini ${CONFIG} \
    --run-ini ${PARAM} \
    --database /scratch/haskeland/software/plant.protein.faa.dmnd \
	--database /scratch/haskeland/software/uniprot_sprot.dmnd \
    --run \
    --threads 16 \
    --input ${CLEANED_INPUT} \
    --out-dir /scratch/haskeland/Entap/