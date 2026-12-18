#!/bin/bash
#SBATCH --job-name=BCF
#SBATCH --output=/scratch/haskeland/logs/BCF_%j.out.log
#SBATCH --error=/scratch/haskeland/logs/BCF_%j.err.log
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32
#SBATCH --mem=64G
#SBATCH --time=12:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

# ---- Load Modules and Environments ----
source /scratch/haskeland/software/anaconda3/etc/profile.d/conda.sh
conda create -n bcftools_env -c bioconda -c conda-forge \
    bcftools
conda activate bcftools_env
module load minimap2/2.26-GCCcore-12.2.0
module load SAMtools/1.16.1-GCC-11.3.0

# ---- Set Up Input and Output Directories ----
BASE="/scratch/haskeland/BCF"
OUTPUT_DIR="${BASE%/}/output"
INPUT_DIR="${BASE%/}/input"
mkdir -p "$INPUT_DIR" "$OUTPUT_DIR"

# ---- Set Up Input Variables ----
GENOME_BASE="/scratch/haskeland/G_ciliata_genome_data"
CHI_602_R1="${GENOME_BASE}/DTG-CHI-602_R1_001.fastq.gz"
CHI_602_R2="${GENOME_BASE}/DTG-CHI-602_R2_001.fastq.gz"
CHI_603_R1="${GENOME_BASE}/DTG-CHI-603_R1_001.fastq.gz"
CHI_603_R2="${GENOME_BASE}/DTG-CHI-603_R2_001.fastq.gz"
HiC_749_R1="${GENOME_BASE}/DTG-HiC-749_R1_001.fastq.gz"
HiC_749_R2="${GENOME_BASE}/DTG-HiC-749_R2_001.fastq.gz"
HiC_750_R1="${GENOME_BASE}/DTG-HiC-750_R1_001.fastq.gz"
HiC_750_R2="${GENOME_BASE}/DTG-HiC-750_R2_001.fastq.gz"
PACBIO="${GENOME_BASE}/ccs_output/all_subreads.bam"

REF="$INPUT_DIR/Gciliata_final_assembly_jelly.unmasked.fasta"
BAM_SORTED="$INPUT_DIR/Gciliata.sorted.bam"
THREADS=32

# ---- Set Up Output File Paths ----
raw_calls_bcf="$OUTPUT_DIR/Gciliata.bcf"
raw_calls_vcf="$OUTPUT_DIR/Gciliata.vcf"
filtered_vcf="$OUTPUT_DIR/Gciliata_filtered.vcf"

# ---- Align Illumina Reads and Sort ----
# minimap2 -t $THREADS -ax sr "$REF" "$CHI_602_R1" "$CHI_602_R2" | \
#   samtools sort -@ $THREADS -o "$INPUT_DIR/CHI_602.sorted.bam"
# 
# minimap2 -t $THREADS -ax sr "$REF" "$CHI_603_R1" "$CHI_603_R2" | \
#   samtools sort -@ $THREADS -o "$INPUT_DIR/CHI_603.sorted.bam"
# 
# minimap2 -t $THREADS -ax sr "$REF" "$HiC_749_R1" "$HiC_749_R2" | \
#   samtools sort -@ $THREADS -o "$INPUT_DIR/HiC_749.sorted.bam"
# 
# minimap2 -t $THREADS -ax sr "$REF" "$HiC_750_R1" "$HiC_750_R2" | \
#   samtools sort -@ $THREADS -o "$INPUT_DIR/HiC_750.sorted.bam"

# ---- Align PacBio Reads and Sort ----
# minimap2 -t 32 -ax map-hifi "$REF" "$PACBIO" 2> "$INPUT_DIR/minimap2_pacbio.log" | \
#   samtools sort -@ 32 -o "$INPUT_DIR/PacBio.sorted.bam"
# samtools index "$INPUT_DIR/PacBio.sorted.bam"
# 
# # ---- Merge All BAMs ----
# samtools merge -@ $THREADS "$BAM_SORTED" "$INPUT_DIR"/*.sorted.bam
# samtools index "$BAM_SORTED"
# 
# # ---- Index Reference Genome ----
# samtools faidx "$REF"

# ---- Variant Calling with bcftools ----
bcftools mpileup -Ou -f "$REF" "$BAM_SORTED" | \
  bcftools call -mv -Ob -o "$raw_calls_bcf"

# ---- Convert BCF to VCF ----
bcftools view "$raw_calls_bcf" -Ov -o "$raw_calls_vcf"

# ---- Filter Variants ----
bcftools filter -s LowQual -e '%QUAL<20 || DP<10' "$raw_calls_vcf" > "$filtered_vcf"