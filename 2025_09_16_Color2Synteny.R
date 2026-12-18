#### Getting started ####
# Libraries
library(tidyverse)
library(RColorBrewer)

# Set working dir
setwd("C:/Users/askel/OneDrive/Documents/Grindelia stuff/Summer 25/Circos/")

# Load my genepair file
genepairs <- read.delim("./genepair_w_align_num.txt",
                        header = FALSE,
                        col.names = c("Alignment_num", "Gene1", "Gene2"))

# Load my gff
gff <- read.delim("./Gciliata.gff",
                  header = FALSE,
                  col.names = c("Chrom_ID", "Gene_ID", "Start", "Stop"))

# Decide which chromosomes we will plot
Kept_chroms <- c("gc2","gc6","gc8","gc10","gc12","gc15","gc19","gc21",
                 "gc26","gc29","gc31","gc35","gc38","gc40","gc43","gc45",
                 "gc49","gc50","gc53","gc55","gc57","gc59","gc70",
                 "gc122","gc135","gc136","gc188","gc211")

# Join genepairs with gff info for Gene1
genepairs_with_pos <- genepairs %>%
  left_join(gff, by = c("Gene1" = "Gene_ID")) %>%
  rename(Chrom1 = Chrom_ID, Start1 = Start, Stop1 = Stop)

# Join again for Gene2
genepairs_with_pos <- genepairs_with_pos %>%
  left_join(gff, by = c("Gene2" = "Gene_ID")) %>%
  rename(Chrom2 = Chrom_ID, Start2 = Start, Stop2 = Stop)

# Remove Gene1 and Gene2 from genepairs_with_pos
genepairs_with_pos <- genepairs_with_pos %>% select(-c(Gene1, Gene2))

# Keep rows in genepairs_with_pos only if both Chrom1 and Chrom2 are in Kept_chroms
genepairs_reordered <- genepairs_with_pos %>%
  filter(Chrom1 %in% Kept_chroms & Chrom2 %in% Kept_chroms) %>%
  drop_na() %>%
  relocate(Alignment_num, .after = last_col())

#### Assigning colors ####
# Get all unique alignment numbers
uniq_aligns <- unique(genepairs_reordered$Alignment_num)

# Pick a palette large enough (Set3 is nice for categorical data, or Paired/Set1)
n_colors <- length(uniq_aligns)
color_palette <- brewer.pal(min(max(n_colors, 3), 12), "Set3")

# If more than 12 unique alignments, expand palette with colorRampPalette
if (n_colors > 12) {
  color_palette <- colorRampPalette(brewer.pal(12, "Set3"))(n_colors)
}

# Convert hex to R,G,B string (e.g., "141,211,199")
rgb_palette <- apply(col2rgb(color_palette), 2, function(x) paste(x, collapse = ","))

# Make a lookup table
align_colors <- tibble(
  Alignment_num = uniq_aligns,
  RGB = rgb_palette
)

# Add the RGB color to the dataframe
genepairs_colored <- genepairs_reordered %>%
  left_join(align_colors, by = "Alignment_num") %>%
  relocate(Alignment_num, .before = RGB)  # keep alignment number

# Write output
write.table(genepairs_colored,
            file = "./Inputs/LinkedRegionsFromR.txt",
            sep = "\t",
            quote = FALSE,
            row.names = FALSE,
            col.names = FALSE)

#### Filter GC Skew ####
GCSkew <- read.delim("./FastaWindowStats.txt.GCskew",
                        header = FALSE,
                        col.names = c("Contig_ID", "Start", "End", "Num"))

# Decide which contigs we will keep
Kept_contigs <- c("Contig 2","Contig 6","Contig 8","Contig 10","Contig 12",
                 "Contig 15","Contig 19","Contig 21","Contig 26","Contig 29",
                 "Contig 31","Contig 35","Contig 38","Contig 40","Contig 43",
                 "Contig 45","Contig 49","Contig 50","Contig 53","Contig 55",
                 "Contig 57","Contig 59","Contig 70","Contig 122","Contig 135",
                 "Contig 136","Contig 188","Contig 211")

GCSkew_filtered <- GCSkew %>%
  filter(Contig_ID %in% Kept_contigs)
  
write.table(GCSkew_filtered,
            file = "./Inputs/GCskew_filtered.txt",
            sep = "\t",
            quote = FALSE,
            row.names = FALSE,
            col.names = FALSE)

#### Filter gff3 ####
gff3 <- read.delim("./braker.gff3",
                     header = FALSE,
                     col.names = c("Contig_ID", "Method", "Type", "Start",
                                   "End", "Irre1", "Irre2", "Irre3", "Desc"))

gff3_filtered <- gff3 %>%
  filter(Contig_ID %in% Kept_contigs)

write.table(gff3_filtered,
            file = "./Inputs/gff3_filtered.txt",
            sep = "\t",
            quote = FALSE,
            row.names = FALSE,
            col.names = FALSE)

#### Filter Repeat Density Calculations ####
RepeatDens <- read.delim("./RepeatCounter/repeat_density_lowercase.txt",
                   header = FALSE,
                   col.names = c("Contig_ID", "Start", "End", "Irre1", "Irre2",
                                 "Num"))

RepeatDens_filtered <- RepeatDens %>%
  filter(Contig_ID %in% Kept_chroms) %>%
  select(-c("Irre1", "Irre2"))

hist(RepeatDens_filtered$Num)

write.table(RepeatDens_filtered,
            file = "./Inputs/RepeatDens_filtered.txt",
            sep = "\t",
            quote = FALSE,
            row.names = FALSE,
            col.names = FALSE)

#### Filter Gene Density Calculations ####
GeneDens <- read.delim("./Inputs/GenDens.txt",
                       header = FALSE,
                       col.names = c("Contig_ID", "Start", "End", "Num"))

GenDens_filtered <- GeneDens %>% 
  filter(Contig_ID %in% Kept_chroms)

hist(GenDens_filtered$Num)

write.table(GenDens_filtered,
            file = "./Inputs/GenDens_filtered.txt",
            sep = "\t",
            quote = FALSE,
            row.names = FALSE,
            col.names = FALSE)

#### Filter Heterozygosity ####
options(scipen = 999)
hetero <- read.delim("./Inputs/Gciliata.windowed.pi",
                     header = TRUE,
                     col.names = c("Contig_ID",	"BIN_START",	"BIN_END",
                     "N_VARIANTS",	"PI"))

hetero_filtered <- hetero %>% 
  filter(Contig_ID %in% Kept_chroms) %>%
  select(-c("N_VARIANTS"))

write.table(hetero_filtered,
            file = "./Inputs/Heterozygosity.txt",
            sep = "\t",
            quote = FALSE,
            row.names = FALSE,
            col.names = FALSE)
