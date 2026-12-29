#!/bin/bash
#SBATCH -A syb114
#SBATCH -J pasc2026_full_brain_proteins
#SBATCH -o logs/rwr_wrapper-%A_%a.out
#SBATCH -e logs/rwr_wrapper-%A_%a.err
#SBATCH -t 01:00:00
#SBATCH -p batch
#SBATCH -N 1
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=dhakalrr@ornl.gov

set -euo pipefail

module load cray-mpich
module load craype-accel-amd-gfx90a
module load rocm/6.2.4

export MPICH_GPU_SUPPORT_ENABLED=1
export OMP_NUM_THREADS=7

ROOT_DIR="/lustre/orion/syb114/proj-shared/Personal/smithkp/sandbox/rwr_hpc"
APP="${ROOT_DIR}/build_frontier/apps/rwr/rwr_wrapper"

SUPERLIST="/lustre/orion/syb114/proj-shared/Personal/rijan/sample_run/manifest_flist.txt"
OUT_DIR="/lustre/orion/syb114/proj-shared/Personal/rijan/output/mentor_ev/maslov_sneppen"
RUNTAG="rijan_test_run_for_AUD_${SLURM_ARRAY_JOB_ID}_${SLURM_ARRAY_TASK_ID}"

FLIST="$(sed -n "${SLURM_ARRAY_TASK_ID}p" "${SUPERLIST}")"

[[ -x "${APP}" ]] || { echo "ERROR: Cannot execute ${APP}"; exit 1; }
[[ -n "${FLIST}" ]] || { echo "ERROR: No line ${SLURM_ARRAY_TASK_ID} in ${SUPERLIST}"; exit 1; }
[[ -r "${FLIST}" ]] || { echo "ERROR: Cannot read ${FLIST}"; exit 1; }

srun -N 1 -n 8 -c 7 \
    --gpus-per-task=1 \
    --gpu-bind=closest \
    "${APP}" \
    -f "${FLIST}" \
    -o "${OUT_DIR}" \
    --runtag "${RUNTAG}"
