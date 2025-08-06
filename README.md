# SDST Image Generation

**SDST_Image_Generation** is a project for **Subject‑Driven and Style Transfer image generation**.  
It combines [**EZIGen**](https://github.com/ZichengDuan/EZIGen) (for subject identity preservation) and [**StyleID**](https://github.com/jiwoogit/StyleID) (for artistic style transfer) to generate images guided by:

- 🖼️ **A subject reference image**
- 🎨 **A style reference image**
- ✏️ **A textual target prompt describing the scene**

---

## 🚀 Features

- **Subject‑Driven Generation**: Condition on a reference image of your subject  
- **Style Transfer**: Apply an artistic style from a style reference image  
- **Scene Control**: Use a target prompt to describe the final output  
- **Composable Workflow**: Mix subject, style, and target scene seamlessly  
- **GPU Acceleration**: Optimized for CUDA devices 

## 📦 Installation

```bash
git clone https://github.com/IsmailElYamany/SDST_Image_Generation.git
cd SDST_Image_Generation
conda create -n sdst python=3.10 -y && conda activate sdst
pip install -r requirements.txt
```


# Inference
We provide inference code for both subject-driven generation tasks and subject-driven image editing.

## Download pre-trained checkpoints
Download the checkpoint(`checkpoint-200000.zip`) from [Google Drive](https://drive.google.com/file/d/1uucz9IQFT2NbwLvazdnOX2vAROn-0nxU/view?usp=sharing), unzip it to your local folder.


Please first turn to `config/infer_config.yaml` to assign a correct checkpoint folder path (e.g. `checkpoint-200000/`).
## Subject-Driven generation
The script for subject-driven generation and human content generation is provided in `infer_generation.sh`:
```
# infer_generation.sh
python infer.py \
    --config configs/infer_config.yaml \
    --guidance_scale 7.5\
    --seed 3154 \
    --split_ratio 0.4 \
    --infer_steps 50 \
    --sim_threshold 0.99 \
    --target_prompt "a dog in police outfit" \
    --subject_prompt "a dog" \
    --subject_img_path "example_images/subjects/dog6.png" \
    --output_root "outputs/" \
    # --num_interations 6
```
Some explanations for the arguments:
1. `split_ratio=0.4` means that we leave the last 40% of timesteps for Appearance Transfer, the first 60% steps for Layout Generation Process. the value ranges from 0 to 1 in which large value indicates more Appearance Transfer.

2. `sim_threshold` is the CLIP similarity threshold for autostop. `subject_prompt` acts as a placeholder, however, it's always recommended to type in the correct class name of the subject image for best subject feature extraction. 

3. `# --num_interations 6` is by default set to -1 to give way to the autostop mechanism (with a minimum of 3 and maximum of 10 iterations), however, you can uncomment this line and assign the desired iteration number.

Some subjects are presented in `example_images/subjects`.


## Style Transfer
This is implementation of StyleID based on [diffusers](https://github.com/huggingface/diffusers) library.

For running StyleID, run:

```
python run_styleid_diffusers.py --cnt_fn <content_img_path> --sty_fn <style_img_path>
```
For running default configuration in sample image files, run:
```
python run_styleid_diffusers.py --cnt_fn data/cnt.png --sty_fn data/sty.png --gamma 0.75 --T 1.5  # default
python run_styleid_diffusers.py --cnt_fn data/cnt.png --sty_fn data/sty.png --gamma 0.3 --T 1.5   # high style fidelity
python run_styleid_diffusers.py --cnt_fn data/cnt.png --sty_fn data/sty.png --sd_version 2.1-base  #stable diffusion 2.1-base
```

To fine-tune the parameters, you have control over the following aspects in the style transfer:

- **Attention-based style injection** is removed by the `--without_attn_injection` parameter.
- **Query preservation** is controlled by the `--gamma` parameter.
  (A higher value enhances content fidelity but may result a lack of style fidelity).
- **Attention temperature scaling** is controlled through the `--T` parameter.
- **Initial latent AdaIN** is removed by the `--without_init_adain` parameter.
- **Stable Difussion Version** the version for stable diffusion you are infering


Some subjects are presented in `example_images/styles`.


## Combine both Subject-Driven and Style Transfer
The infer_subject_style.sh script handles the complete generation process. It first performs subject-driven image generation using EZIGen, then applies the desired style to the generated image using StyleID.

```
bash infer_subject_style.sh --target_prompt "a dog in fancy royal king's outfit" --subject_prompt "a dog"   --subject_img_path "example_images/subjects/dog6.png" --sty_fn "example_images/styles/image_01_02.jpg" --seed 3030
```

---

## 🧩 Parameters Reference

| Parameter            | Default Value                 | Description                                                                 |
|----------------------|-------------------------------|-----------------------------------------------------------------------------|
| `--config`           | `configs/infer_config.yaml`   | Path to YAML configuration file for Subject-Driven Generation containing default model and generation settings |
| `--guidance_scale`   | `7.5`                         | Controls how strongly the model follows the prompt *(higher = more guidance)* |
| `--seed`             | `3154`                        | Random seed for reproducibility                                             |
| `--split_ratio`      | `0.4`                         | Ratio used to split content (e.g., blending between subject and style)      |
| `--infer_steps`      | `50`                          | Number of inference (denoising) steps during generation                     |
| `--sim_threshold`    | `0.99`                        | Similarity threshold to filter generated images based on subject identity   |
| `--target_prompt`    | *Required*                    | Full scene description (e.g., `"a dog in fancy royal king's outfit"`)       |
| `--subject_prompt`   | *Required*                    | Class-level subject label (e.g., `"a dog"`) used to help the model localize identity |
| `--subject_img_path` | *Required*                    | Path to reference image for the subject (e.g., `example_images/subjects/dog6.png`) |
| `--output_root`      | `outputs/`                    | Directory where output images will be saved                                 |
| `--sty_fn`           | *Required*                    | Path to reference image for the style (e.g., `example_images/styles/image_01_02.jpg`) |
| `--sd_version`       | `2.1-base`                    | Stable Diffusion version to use internally (`1.5`, `2.1`, etc.)             |



## Citation
```BibTeX
@article{chung2023style,
  title={Style Injection in Diffusion: A Training-free Approach for Adapting Large-scale Diffusion Models for Style Transfer},
  author={Chung, Jiwoo and Hyun, Sangeek and Heo, Jae-Pil},
  journal={arXiv preprint arXiv:2312.09008},
  year={2023}
}

@article{duan2024ezigen,
  title={EZIGen: Enhancing zero-shot personalized image generation with precise subject encoding and decoupled guidance},
  author={Duan, Zicheng and Ding, Yuxuan and Gou, Chenhui and Zhou, Ziqin and Smith, Ethan and Liu, Lingqiao},
  journal={arXiv preprint arXiv:2409.08091},
  year={2024}
}
```