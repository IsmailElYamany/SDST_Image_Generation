#!/bin/bash
set -e  # Exit on error

# --------------------------
# Default values (optional)
# --------------------------
CONFIG="configs/infer_config.yaml"
GUIDANCE_SCALE=7.5
SEED=3154
SPLIT_RATIO=0.4
INFER_STEPS=50
SIM_THRESHOLD=0.99
OUTPUT_ROOT="outputs/"
SD_VERSION="2.1-base"

# --------------------------
# Parse arguments
# --------------------------
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --config) CONFIG="$2"; shift ;;
        --guidance_scale) GUIDANCE_SCALE="$2"; shift ;;
        --seed) SEED="$2"; shift ;;
        --split_ratio) SPLIT_RATIO="$2"; shift ;;
        --infer_steps) INFER_STEPS="$2"; shift ;;
        --sim_threshold) SIM_THRESHOLD="$2"; shift ;;
        --target_prompt) TARGET_PROMPT="$2"; shift ;;
        --subject_prompt) SUBJECT_PROMPT="$2"; shift ;;
        --subject_img_path) SUBJECT_IMG_PATH="$2"; shift ;;
        --output_root) OUTPUT_ROOT="$2"; shift ;;
        --sty_fn) STYLE_IMG="$2"; shift ;;
        --sd_version) SD_VERSION="$2"; shift ;;
        *) echo "❌ Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

# --------------------------
# Validate required arguments
# --------------------------
missing_arg=false
if [ -z "$TARGET_PROMPT" ]; then echo "❌ Missing required: --target_prompt"; missing_arg=true; fi
if [ -z "$SUBJECT_PROMPT" ]; then echo "❌ Missing required: --subject_prompt"; missing_arg=true; fi
if [ -z "$SUBJECT_IMG_PATH" ]; then echo "❌ Missing required: --subject_img_path"; missing_arg=true; fi
if [ -z "$STYLE_IMG" ]; then echo "❌ Missing required: --sty_fn"; missing_arg=true; fi

if [ "$missing_arg" = true ]; then
  echo "❗ Usage: $0 --target_prompt \"...\" --subject_prompt \"...\" --subject_img_path path --sty_fn path [other optional args]"
  exit 1
fi

# --------------------------
# Run inference
# --------------------------
python infer.py \
    --config "$CONFIG" \
    --guidance_scale "$GUIDANCE_SCALE" \
    --seed "$SEED" \
    --split_ratio "$SPLIT_RATIO" \
    --infer_steps "$INFER_STEPS" \
    --sim_threshold "$SIM_THRESHOLD" \
    --target_prompt "$TARGET_PROMPT" \
    --subject_prompt "$SUBJECT_PROMPT" \
    --subject_img_path "$SUBJECT_IMG_PATH" \
    --output_root "$OUTPUT_ROOT"

# --------------------------
# Build cnt_fn path
# --------------------------
FOLDER_NAME="${TARGET_PROMPT}_seed_${SEED}"
CNT_FN="${OUTPUT_ROOT}/${FOLDER_NAME}/subject_driven.png"

# --------------------------
# Run style transfer
# --------------------------
python run_styleid_diffusers.py \
    --cnt_fn "$CNT_FN" \
    --sty_fn "$STYLE_IMG" \
    --sd_version "$SD_VERSION" \
    --save_dir "${OUTPUT_ROOT}/${FOLDER_NAME}"
