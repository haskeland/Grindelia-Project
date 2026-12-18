#!/bin/bash
#SBATCH --job-name=Jellyfish
#SBATCH --output=/scratch/haskeland/logs/Jellyfish_%j.out
#SBATCH --error=/scratch/haskeland/logs/Jellyfish_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=120G
#SBATCH --time=4:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

# Load Jellyfish module
module load Jellyfish/2.3.0-GCCcore-7.3.0

# File locations
base="/scratch/haskeland/G_ciliata_genome_data/"
CHI_602_R2="${base}/DTG-CHI-602_R2_001.fastq.gz"
CHI_602_R1="${base}/DTG-CHI-602_R1_001.fastq.gz"
CHI_603_R2="${base}/DTG-CHI-603_R2_001.fastq.gz"
CHI_603_R1="${base}/DTG-CHI-603_R1_001.fastq.gz"
HiC_749_R2="${base}/DTG-HiC-749_R2_001.fastq.gz"
HiC_749_R1="${base}/DTG-HiC-749_R1_001.fastq.gz"
HiC_750_R2="${base}/DTG-HiC-750_R2_001.fastq.gz"
HiC_750_R1="${base}/DTG-HiC-750_R1_001.fastq.gz"

# Output paths
counts="/scratch/haskeland/Jellyfish/mer_count.jf"
histo="/scratch/haskeland/Jellyfish/IlluminaReads31_1e6.histo"
citation="/scratch/haskeland/Jellyfish/how_to_cite.txt"
time_log="/scratch/haskeland/logs/jellyfish_count_time_${SLURM_JOB_ID}.log"

# Build array of process-substituted read inputs
# reads=(
#   "${CHI_602_R2}" "${CHI_602_R1}"
#   "${CHI_603_R2}" "${CHI_603_R1}"
#   "${HiC_749_R2}" "${HiC_749_R1}"
#   "${HiC_750_R2}" "${HiC_750_R1}"
# )
# 
# psubs=()
# for f in "${reads[@]}"; do
#   psubs+=( "<(zcat ${f})" )
# done
# 
# # Run jellyfish count with resource usage monitoring
# eval "/usr/bin/time -v jellyfish count -C -m 31 -s 10G -t 16 ${psubs[*]} -o ${counts}" \
#   2> "${time_log}"

# Generate histogram with a higher cap:
jellyfish histo -h 1000000 -t 16 ${counts} > ${histo}

# Get citation
jellyfish cite -b -o ${citation}

# Optionally, log SLURM resource usage
echo -e "\n[SLURM Resource Usage]" >> /scratch/haskeland/logs/Jellyfish_${SLURM_JOB_ID}.out
sacct -j ${SLURM_JOB_ID} --format=JobID,JobName,MaxRSS,Elapsed,ExitCode >> /scratch/haskeland/logs/Jellyfish_${SLURM_JOB_ID}.out