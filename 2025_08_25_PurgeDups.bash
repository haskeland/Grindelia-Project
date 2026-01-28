#!/bin/bash
#SBATCH --job-name=Purge_Dups
#SBATCH --output=/scratch/haskeland/logs/Purge_Dups_%j.out
#SBATCH --error=/scratch/haskeland/logs/Purge_Dups_%j.err
#SBATCH --ntasks=1
#SBATCH --mem=8G
#SBATCH --time=4:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

# Load modules
module load minimap2/2.26-GCCcore-12.2.0
module load Python/3.11.5-GCCcore-13.2.0 
module load matplotlib/3.5.2-foss-2022a
module load SAMtools/1.16.1-GCC-11.3.0

# 1. Set paths
ASM=/scratch/haskeland/PurgeHaplotigs/Gciliata_final_assembly_jelly.unmasked.fasta
WRK=/scratch/haskeland/PurgeHaplotigs/
cd "$WRK"

# 2. Convert PacBio subreads BAM → FASTQ (gz) and concatenate
for b in /scratch/haskeland/Sequencing_Assembly/G_ciliata_genome_data/DTG-DNA-390_cell*.subreads.bam; do
  base=$(basename "$b" .subreads.bam)
  samtools fastq -@ 8 "$b" | gzip > ${base}.fastq.gz
  echo "Converted base bam -> FASTQ"
done
cat DTG-DNA-390_cell*.fastq.gz > pacbio_subreads.all.fastq.gz

# 3. Map PacBio reads to your final assembly → coverage stats
minimap2 -x map-pb -t 24 "$ASM" pacbio_subreads.all.fastq.gz > pb_reads.paf
echo "Created PacBio reads alignment file (PAF)"

# --> derive coverage cutoffs
/scratch/haskeland/software/purge_dups/bin/pbcstat pb_reads.paf                      # produces PB.stat and PB.base.cov
/scratch/haskeland/software/purge_dups/bin/calcuts PB.stat > cutoffs
echo "Created coverage cutoffs and stats"

# 4. Self-align the assembly
/scratch/haskeland/software/purge_dups/bin/split_fa "$ASM" > asm.split.fa
minimap2 -x asm5 -DP -t 24 asm.split.fa asm.split.fa | gzip > self.paf.gz
echo "Aligned the assembly with the pafs"

# 5. Purge duplicated/haplotypic regions and extract sequences
/scratch/haskeland/software/purge_dups/bin/purge_dups -2 -T cutoffs -c PB.base.cov self.paf.gz > dups.bed
/scratch/haskeland/software/purge_dups/bin/get_seqs -e dups.bed "$ASM"
echo "Purged duplicated/haplotypic regions. Created purged.fa (primary), hap.fa (removed/haplotig sequences)"
# You’ll get: purged.fa (primary), hap.fa (removed/haplotig sequences)

# 6. Produce the coverage histogram
python /scratch/haskeland/software/purge_dups/scripts/hist_plot.py -c cutoffs PB.stat PB.cov.png