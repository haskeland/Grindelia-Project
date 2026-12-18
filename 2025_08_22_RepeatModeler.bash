#!/bin/bash
#SBATCH --job-name=RepeatModeler
#SBATCH --output=/scratch/haskeland/logs/RepeatModeler_%j.out
#SBATCH --error=/scratch/haskeland/logs/RepeatModeler_%j.err
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=24
#SBATCH --mem=60G
#SBATCH --time=5-00:00:00
#SBATCH --partition=longjobs
#SBATCH --chdir=/scratch/haskeland/RepeatModeler/

set -euo pipefail

# -------------------- Config --------------------
CONTAINER="/scratch/haskeland/containers/dfam-tetools-latest.sif"   # Apptainer SIF
WORKDIR="/scratch/haskeland/RepeatModeler"                           # Final results dir
FASTA="${WORKDIR}/Gciliata_final_assembly_jelly.unmasked.fasta"      # Input genome
DBNAME="Gciliata"                                                    # RepeatModeler DB name
THREADS=24
RSYNC_OPTS="-avh --partial --inplace"

# ----------------- Local scratch ----------------
# Use node-local scratch if available (TMPDIR), else make one under /tmp
LOCAL_SCRATCH="${TMPDIR:-/tmp/${USER}.${SLURM_JOB_ID}}"
mkdir -p "${LOCAL_SCRATCH}"
echo "[INFO] Using local scratch: ${LOCAL_SCRATCH}"

# Ensure cleanup & copy-back even if the job exits early
cleanup() {
  echo "[INFO] Copying results back to ${WORKDIR}"
  mkdir -p "${WORKDIR}"
  # copy known outputs and logs if present
  rsync ${RSYNC_OPTS} "${LOCAL_SCRATCH}/" "${WORKDIR}/" || true
}
trap cleanup EXIT

# Stage inputs to local scratch
echo "[INFO] Staging inputs to local scratch..."
rsync ${RSYNC_OPTS} "${FASTA}" "${LOCAL_SCRATCH}/"
cd "${LOCAL_SCRATCH}"

# ------------------ Build DB --------------------
echo "[STEP] BuildDatabase"
apptainer exec "${CONTAINER}" BuildDatabase -name "${DBNAME}" "$(basename "${FASTA}")"

# ---------------- RepeatModeler -----------------
echo "[STEP] RepeatModeler (-LTRStruct)"
apptainer exec "${CONTAINER}" RepeatModeler -database "${DBNAME}" -LTRStruct -threads "${THREADS}"

# Figure out which library to use for RepeatMasker:
# Prefer the standard output 'consensi.fa.classified'; if absent, fall back to a DB-specific families file if present.
REPEAT_LIB=""
if [[ -s "consensi.fa.classified" ]]; then
  REPEAT_LIB="consensi.fa.classified"
elif [[ -s "${DBNAME}-families.fa" ]]; then
  REPEAT_LIB="${DBNAME}-families.fa"
else
  echo "[WARN] Could not find a consensus library (consensi.fa.classified or ${DBNAME}-families.fa). Will skip RepeatMasker."
fi

# ---------------- RepeatMasker ------------------
if [[ -n "${REPEAT_LIB}" ]]; then
  echo "[STEP] RepeatMasker (-xsmall) using ${REPEAT_LIB}"
  apptainer exec "${CONTAINER}" RepeatMasker -pa "${THREADS}" -xsmall -lib "${REPEAT_LIB}" "$(basename "${FASTA}")"
else
  echo "[INFO] RepeatMasker step skipped due to missing library."
fi

# ----------------- Copy-back --------------------
# (Also handled by trap on EXIT, but we do an explicit final copy here for clarity.)
echo "[INFO] Final copy-back to ${WORKDIR}"
mkdir -p "${WORKDIR}"
rsync ${RSYNC_OPTS} "${LOCAL_SCRATCH}/" "${WORKDIR}/"

echo "[DONE] Pipeline complete. Outputs are in ${WORKDIR}"
