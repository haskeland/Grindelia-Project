#!/bin/bash
#SBATCH --job-name=mkCircosInputs
#SBATCH --output=/scratch/haskeland/logs/mkCircosInputs_%j.out
#SBATCH --error=/scratch/haskeland/logs/mkCircosInputs_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --time=24:00:00
#SBATCH --partition=normal
#SBATCH --chdir=/scratch/haskeland/

# ---------- Environment Setup ----------
export PERL5LIB="$HOME/perl5/lib/perl5:$PERL5LIB"
export PATH="$HOME/perl5/bin:$PATH"

module load Perl/5.30.0-GCCcore-8.3.0
module load BioPerl/1.7.2-GCCcore-8.3.0
module load ClustalW2/2.1-goolf-1.4.10
module load Java/17.0.6

# ---------- Input Files ----------
gff="/scratch/haskeland/software/MCScanX_8.3.0/data/Gciliata.gff"
MCScanX_8_path="/scratch/haskeland/software/MCScanX_8.3.0/data/Gciliata"
match_sizes=(M5 M10 M20 M50)

# ---------- Loop over Match Sizes ----------
for size in "${match_sizes[@]}"; do
    collinearity="${MCScanX_8_path}${size}.collinearity"
    outprefix="${MCScanX_8_path}${size}"

    echo "Running mkCircosInputs for match size $size..."
    perl /scratch/haskeland/software/MCScanX_12.2.0/downstream_analyses/mkCircosInputs_edited.pl \
        "$gff" "$collinearity" -o "$outprefix"
done
