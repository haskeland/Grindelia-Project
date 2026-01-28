#!/bin/bash
#SBATCH --job-name=busco
#SBATCH --output=/scratch/haskeland/logs/busco_%j.out.log
#SBATCH --error=/scratch/haskeland/logs/busco_%j.err.log
#SBATCH --time=12:00:00
#SBATCH --mem=24G
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

module purge

#### ---- Create a new environment with a compatible Python version ----
# conda install busco
# Create a new environment with Python 3.10 (well-supported by BUSCO)
# conda create -n busco_env python=3.10 -y
# 
# # Activate the environment
# conda activate busco_env
# 
# # Install BUSCO with all required channels
# conda install -c conda-forge -c bioconda busco

# Activate the busco environment
conda activate busco_env

# Create necessary directories
mkdir -p /scratch/haskeland/busco_lineages/
mkdir -p /scratch/haskeland/BUSCO/

# Download lineage dataset
busco --download eudicotyledons_odb12 --download_path /scratch/haskeland/busco_lineages

# Run BUSCO on protein sequences
busco -i /scratch/haskeland/braker_output/braker.aa \
	-m proteins \
	-l eudicotyledons_odb12 \
	-c 20 \
	--download_path /scratch/haskeland/busco_lineages \
	--out_path /scratch/haskeland/BUSCO/ \
	-o Grindelia_anno

# Citations:
# BUSCO & odb_12
# Fredrik Tegenfeldt, Dmitry Kuznetsov, Mosè Manni, Matthew Berkeley, Evgeny M Zdobnov, Evgenia V Kriventseva, OrthoDB and BUSCO update: annotation of orthologs with wider sampling of genomes
# Miniprot
# Li, H. (2023) Protein-to-genome alignment with miniprot. Bioinformatics, 39, btad014 [PMID: 36648328].
# Metaeuk
# Levy Karin E, Mirdita M and Soeding J. MetaEuk – sensitive, high-throughput gene discovery and annotation for large-scale eukaryotic metagenomics. Microbiome. 2020; 8:48
# Augustus
# Mario Stanke, Mark Diekhans, Robert Baertsch, David Haussler (2008). Using native and syntenically mapped cDNA alignments to improve de novo gene finding. Bioinformatics, 24(5), pages 637–644, doi: 10.1093/bioinformatics/btn013
# Prodigal
# Hyatt D, Chen GL, LoCascio PF, Land ML, Larimer FW, Hauser LJ. Prodigal: prokaryotic gene recognition and translation initiation site identification. BMC Bioinformatics. 2010 Mar 8;11:119. doi: 10.1186/1471-2105-11-119. PMID: 20211023; PMCID: PMC2848648.
# HMMER
# hmmer.org
# Eddy SR. (2011) Accelerated Profile HMM Searches. PLoS Comput Biol 7(10): e1002195. doi: 10.1371/journal.pcbi.1002195
# BLAST+
# Camacho C, Coulouris G, Avagyan V, Ma N, Papadopoulos J, Bealer K, Madden TL. BLAST+: architecture and applications. BMC Bioinformatics. 2009 Dec 15;10:421. doi: 10.1186/1471-2105-10-421. PMID: 20003500; PMCID: PMC2803857.
# SEPP
# Mirarab S, Nguyen N, Warnow T. SEPP: SATÃ©-enabled phylogenetic placement. Pac Symp Biocomput. 2012:247-58. PMID: 22174271; PMCID: PMC3243193.