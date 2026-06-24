"""Post-gen: creates staging/prod from dev with adjusted env.hcl."""
import os
import shutil

PROJECT_SLUG = "{{ cookiecutter.project_slug }}"
REGION = "{{ cookiecutter.aws_region }}"
NODE_MIN_DEV = "{{ cookiecutter.node_min_size_dev }}"
NODE_MAX_DEV = "{{ cookiecutter.node_max_size_dev }}"
NODE_DESIRED_DEV = "{{ cookiecutter.node_desired_size_dev }}"
NODE_MIN_PROD = "{{ cookiecutter.node_min_size_prod }}"
NODE_MAX_PROD = "{{ cookiecutter.node_max_size_prod }}"
NODE_DESIRED_PROD = "{{ cookiecutter.node_desired_size_prod }}"
DEPLOY_STAGING = "{{ cookiecutter.deploy_staging }}"
DEPLOY_PROD = "{{ cookiecutter.deploy_prod }}"

ENV_DIR = "environments"


def write_env_hcl(dst, env, node_min, node_max, node_desired):
    lines = [
        "locals {",
        '  environment = "' + env + '"',
        "  node_min    = " + node_min,
        "  node_max    = " + node_max,
        "  node_desired = " + node_desired,
        "}",
        "",
    ]
    with open(os.path.join(dst, "env.hcl"), "w") as f:
        f.write(chr(10).join(lines))


def generate_env(target_env, node_min, node_max, node_desired):
    src = os.path.join(ENV_DIR, "dev")
    dst = os.path.join(ENV_DIR, target_env)
    if os.path.exists(dst):
        shutil.rmtree(dst)
    shutil.copytree(src, dst)
    write_env_hcl(dst, target_env, node_min, node_max, node_desired)


if DEPLOY_STAGING == "yes":
    generate_env("staging", NODE_MIN_DEV, NODE_MAX_DEV, NODE_DESIRED_DEV)
    print("Generated: staging")
else:
    print("Skipped: staging")

if DEPLOY_PROD == "yes":
    generate_env("prod", NODE_MIN_PROD, NODE_MAX_PROD, NODE_DESIRED_PROD)
    print("Generated: prod")
else:
    print("Skipped: prod")

script = os.path.join("scripts", "create-backend.sh")
if os.path.exists(script):
    os.chmod(script, 0o755)

print("EKS boilerplate ready: " + PROJECT_SLUG)
