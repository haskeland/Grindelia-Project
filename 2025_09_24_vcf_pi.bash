#!/bin/bash
#SBATCH --job-name=vcf_pi
#SBATCH --output=/scratch/haskeland/logs/vcf_pi_%j.out
#SBATCH --error=/scratch/haskeland/logs/vcf_pi_%j.err
#SBATCH --ntasks=1
#SBATCH --mem=24G
#SBATCH --time=24:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

# ---- Prepare environment ----#
BASE="/scratch/haskeland/vcf_pi/"
mkdir -p ${BASE}
cp /scratch/haskeland/BCF/output/Gciliata_filtered.vcf ${BASE}

# Modules
module load VCFtools/0.1.16-foss-2017b-Perl-5.26.1 

# Set up input variables
VCF="${BASE}/Gciliata_filtered.vcf"
PI_WINDOWS="${BASE}/Gciliata"

vcftools --vcf ${VCF} \
    --window-pi 10000 \
    --window-pi-step 1000 \
    --out ${PI_WINDOWS}