#!/bin/bash
#SBATCH --job-name=eggnog
#SBATCH --output=eggnog_%j.out
#SBATCH --error=eggnog_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=5G
#SBATCH --time=48:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

module purge
module load SQLite/3.43.1-GCCcore-13.2.0
module load Biopython/1.78-foss-2020b
module load Python/3.11.5-GCCcore-13.2.0

export PATH=/scratch/haskeland/software/eggnog-mapper-2.1.12:/scratch/haskeland/software/eggnog-mapper-2.1.12/eggnogmapper/bin/:"$PATH"
export EGGNOG_DATA_DIR=/scratch/haskeland/software/eggnog-mapper-2.1.12/data/
export PYTHONPATH=$HOME/.local/lib/python3.11/site-packages:$PYTHONPATH

/scratch/haskeland/software/eggnog-mapper-2.1.12/emapper.py \
  -m diamond \
  --itype proteins \
  -i /scratch/haskeland/braker_output/braker.aa \
  -o test \
  --output_dir /scratch/haskeland/EGGnog/ \
  --tax_scope Viridiplantae \
  --pfam_realign realign \
  --cpu 8

