#!/bin/bash
#SBATCH --job-name=gFACs
#SBATCH --output=gFACs_%j.out
#SBATCH --error=gFACs_%j.err
#SBATCH --ntasks=1
#SBATCH --mem=16G
#SBATCH --time=48:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/gFACs/

# Load Perl if needed
module purge
module load Perl/5.36.0-GCCcore-12.2.0
module load BioPerl/1.7.2-GCCcore-8.3.0 

# Define input file paths
BRAKER_GFF="/scratch/haskeland/braker_output/braker.gff3"
GENOME_FASTA="/scratch/haskeland/RepeatMasker/Gciliata_final_assembly_jelly.unmasked.fasta.masked"
ENTAP_ANNOT="/scratch/haskeland/Entap/final_results/annotated.tsv"
GFACS_SCRIPT="/scratch/haskeland/software/gFACs/gFACs.pl"

# Options
options1="--splice-rescue \
--statistics \
--statistics-at-every-step \
--splice-table \
--distributions \		
		exon_lengths \
        intron_lengths \
        CDS_lengths \
        gene_lengths \
        exon_position \
        exon_position_data \
        intron_position \
        intron_position_data \
--log \
--keep-name \
--create-gtf"

options2="--splice-rescue \
--statistics \
--statistics-at-every-step \
--splice-table \
--unique-genes-only \
--get-fasta-without-introns \
--get-fasta-with-introns \
--min-intron-size 10 \
--min-exon-size 10 \
--min-CDS-size 300 \
--rem-start-introns \
--rem-end-introns \
--get-protein-fasta \
--distributions \		
		exon_lengths \
        intron_lengths \
        CDS_lengths \
        gene_lengths \
        exon_position \
        exon_position_data \
        intron_position \
        intron_position_data \
--log \
--keep-name \
--create-gtf"

# Documentation
# gFACs.pl -f <format> [options] -O <output directory> <input_file>

# Run unfiltered gFACs with appropriate flags from documentation
echo "Running unfiltered gFACs: $(date)"
perl $GFACS_SCRIPT \
  -f braker_2.05_gff3 \
  -p Grindelia_unfiltered \
  $options1 \
  --fasta $GENOME_FASTA \
  --entap-annotation $ENTAP_ANNOT \
  -O gfacs_run_unfiltered \
  $BRAKER_GFF


# Run filtered gFACs with appropriate flags from documentation
echo "Running filtered gFACs: $(date)"
perl $GFACS_SCRIPT \
  -f braker_2.05_gff3 \
  -p Grindelia_filtered \
  $options2 \
  --fasta $GENOME_FASTA \
  --entap-annotation $ENTAP_ANNOT \
  -O gfacs_run_filtered \
  $BRAKER_GFF
  
# https://gitlab.com/PlantGenomicsLab/annotationtool/-/tree/master/data-gathering/12_gFACs