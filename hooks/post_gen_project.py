"""Post-generation hook: creates staging and prod environments from dev."""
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


def write_env_hcl(dst, target_env):
    env_hcl = os.path.join(dst, "env.hcl")
    lines = [
        "locals {",
        '  environment = "' + target_env + '"',
        '  region      = "' + REGION + '"',
        '  project     = "' + PROJECT_SLUG + '"',
        "}",
        "",
    ]
    with open(env_hcl, "w") as f:
        f.write(chr(10).join(lines))


def generate_env(target_env, node_min, node_max, node_desired):
    src = os.path.join(ENV_DIR, "dev")
    dst = os.path.join(ENV_DIR, target_env)

    if os.path.exists(dst):
        shutil.rmtree(dst)
    shutil.copytree(src, dst)

    for root, dirs, files in os.walk(dst):
        for fname in files:
            fpath = os.path.join(root, fname)
            with open(fpath, "r") as f:
                content = f.read()

            content = content.replace(PROJECT_SLUG + "-dev", PROJECT_SLUG + "-" + target_env)
            content = content.replace('environment = "dev"', 'environment = "' + target_env + '"')
            content = content.replace('Environment = "dev"', 'Environment = "' + target_env + '"')
            content = content.replace("min_size       = " + NODE_MIN_DEV, "min_size       = " + node_min)
            content = content.replace("max_size       = " + NODE_MAX_DEV, "max_size       = " + node_max)
            content = content.replace("desired_size   = " + NODE_DESIRED_DEV, "desired_size   = " + node_desired)

            with open(fpath, "w") as f:
                f.write(content)

    write_env_hcl(dst, target_env)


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
