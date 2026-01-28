#!/bin/bash
#SBATCH --job-name=MCScanXAssistant
#SBATCH --output=/scratch/haskeland/logs/MCScanXAssistant_%j.out
#SBATCH --error=/scratch/haskeland/logs/MCScanXAssistant_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=8G
#SBATCH --time=12:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

# Load Anaconda and activate Snakemake env
source /scratch/haskeland/software/anaconda3/etc/profile.d/conda.sh
conda activate snakemake

# Fixing the BioPerl environment
# Only create env if it doesn't already exist
if [ ! -d "/scratch/haskeland/software/anaconda3/envs/bioperl_env" ]; then
  echo "Creating BioPerl conda environment..."
  conda env create -f /scratch/haskeland/software/MCScanX_Assistant/envs/bioperl.yaml -n bioperl_env
fi
export PATH="/scratch/haskeland/software/anaconda3/envs/bioperl_env/bin:$PATH"

# Move to project directory
cd /scratch/haskeland/software/MCScanX_Assistant/

# Run pipelines
conda config --set channel_priority strict

echo "Starting Snakefile_Input_preparing pipe"
snakemake --use-conda --cores all -s workflow/ChatGPT_Snakefile_Input_Prep
echo "Finished Snakefile_Input_preparing pipe"

echo "Starting Snakefile_Ks_distribution_plot pipe"
snakemake --use-conda --cores all -s workflow/Snakefile_Ks_distribution_plot
echo "Finished Snakefile_Ks_distribution_plot pipe"
