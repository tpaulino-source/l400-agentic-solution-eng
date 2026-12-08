#!/bin/bash

####################################################################################
# Copyright 2026 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
# 
#     https://www.apache.org/licenses/LICENSE-2.0
# 
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
####################################################################################

####################################################################################
# README: This script will use "bash" to deploy the code
#         This will run the "terraform" folder entrypoint (uses service account impersonation)
#         This will create a new GCP project in Terraform
# TO RUN: "source deploy-active-billing.sh"
####################################################################################
#
# Required software (cloud shell has this installed):
#   - gcloud
#   - gcloud beta (sudo gcloud components install beta)
#   - terraform
#   - .jq (command line JSON parser)
#   - curl
#
# Author: Adam Paternostro
# Terraform for Google: https://registry.terraform.io/providers/hashicorp/google/latest/docs
####################################################################################

# Login to GCP by running BOTH below gcloud auth commands (you only need to do this once which is why they are commented out)
#      These command are not needed when running from a Cloud Shell
# gcloud auth login
# gcloud auth application-default login

# Get the account name who logged in above (prefer Argolis *.altostrat.com account if active gcloud is @google.com)
gcp_account_name=$(gcloud auth list --filter=status:ACTIVE --format="value(account)")
if [[ "${gcp_account_name}" == *"@google.com" ]]; then
  _argolis_acct=$(gcloud auth list --format="value(account)" 2>/dev/null | grep -i "altostrat.com" | head -n 1 || true)
  if [ -n "${_argolis_acct}" ]; then
    echo "Detected Argolis account ${_argolis_acct}; setting it as active for Terraform deployment."
    gcp_account_name="${_argolis_acct}"
    CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud config set account "${gcp_account_name}" --quiet >/dev/null 2>&1 || true
  fi
fi

# Verify Application Default Credentials (ADC) exist and match the Argolis account (not @google.com)
_adc_tok=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud auth application-default print-access-token --quiet 2>/dev/null || true)
_adc_email=""
if [ -n "${_adc_tok}" ]; then
  _adc_email=$(curl -fsSL "https://oauth2.googleapis.com/tokeninfo?access_token=${_adc_tok}" 2>/dev/null | python3 -c "import sys, json; print(json.load(sys.stdin).get('email', ''))" 2>/dev/null || true)
fi
if [ -z "${_adc_tok}" ] || { [[ "${gcp_account_name}" == *"altostrat.com"* ]] && [[ "${_adc_email}" == *"@google.com" ]]; }; then
  echo "⚠️  Application Default Credentials (ADC) are missing or signed in as '${_adc_email:-none}' instead of '${gcp_account_name}'."
  echo "   Terraform requires ADC authenticated with your Argolis account (${gcp_account_name})."
  if [ "${DEPLOY_AUTO_CONFIRM:-0}" != "1" ]; then
    echo "   Launching 'gcloud auth application-default login' — please sign in as ${gcp_account_name}:"
    gcloud auth application-default login
  fi
fi

# Clear any stale project / quota_project from a previous lab (e.g., l400-agentic-data-analytics or l400-agentic-data-eng)
# BEFORE querying organizations or billing accounts so gcloud never sends a disabled or deleted X-Goog-User-Project header.
_prev_gcloud_proj=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud config get-value project --quiet 2>/dev/null || true)
unset GOOGLE_CLOUD_PROJECT
unset CLOUDSDK_CORE_PROJECT
unset GOOGLE_CLOUD_QUOTA_PROJECT
unset CLOUDSDK_BILLING_PROJECT
CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud config unset project --quiet >/dev/null 2>&1 || true
CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud config unset billing/quota_project --quiet >/dev/null 2>&1 || true

# Get the Org Id (needed for org policies and creating the GCP project)
org_id=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud organizations list --account="${gcp_account_name}" --format="value(name)" --quiet 2>/dev/null | head -n 1)
if [ -z "${org_id}" ]
then
  echo "Org Id could not be automatically read."
  echo "Open this link: https://console.cloud.google.com/cloud-resource-manager/ and copy your org id."
  echo "Your org id will be in the format of xxxxxxxxxxxx"
  read -p "Please enter your org id:" org_id
else
  org_id_length=$(echo -n "${org_id}" | wc -m)
  org_id_length_int=$(expr ${org_id_length} + 0)
  if [ ${org_id_length_int} -gt 13 ]
  then
    echo "You have more than one org id, please manually enter the correct one."
    echo "Your org id will be in the format of xxxxxxxxxxxx"
    read -p "Please enter your org id:" org_id
  else
    echo "Org Id was automatically retrieved."
  fi
fi

# Discover active projects inside the student's OWN Argolis organization (preferring non-l400 seed projects first
# because prior labs like l400-agentic-data-analytics or l400-agentic-data-eng may not have enabled cloudbilling.googleapis.com).
_raw_org_projects=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud projects list --account="${gcp_account_name}" --filter="parent.id=${org_id} AND lifecycleState=ACTIVE" --format="value(projectId)" --limit=25 --quiet 2>/dev/null || true)
if [ -z "${_raw_org_projects}" ]; then
  _raw_org_projects=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud projects list --account="${gcp_account_name}" --filter="lifecycleState=ACTIVE" --format="value(projectId)" --limit=20 --quiet 2>/dev/null || true)
fi
_seed_first=$(echo "${_raw_org_projects}" | grep -v '^l400-' || true)
_l400_rest=$(echo "${_raw_org_projects}" | grep '^l400-' || true)
_org_projects=$(printf "%s\n%s\n" "${_seed_first}" "${_l400_rest}" | awk 'NF && !seen[$0]++')

# Get the Billing Account (needed for creating the GCP project)
# Strategy 0: Honor explicit BILLING_ACCOUNT_ID environment variable if set
billing_account="${BILLING_ACCOUNT_ID:-}"
_verified_billing_proj=""

# Strategy 1: Inspect billingAccountName attached to the user's active projects in their Argolis org (seed projects first)
if [ -z "${billing_account}" ]; then
  for _bp in ${_org_projects}; do
    _bname=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud billing projects describe "${_bp}" --account="${gcp_account_name}" --billing-project="${_bp}" --format="value(billingAccountName)" --quiet 2>/dev/null || CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud beta billing projects describe "${_bp}" --account="${gcp_account_name}" --billing-project="${_bp}" --format="value(billingAccountName)" --quiet 2>/dev/null || true)
    if [[ "${_bname}" == billingAccounts/* ]]; then
      billing_account="${_bname#billingAccounts/}"
      _verified_billing_proj="${_bp}"
      echo "Recovered Billing Account (${billing_account}) from existing project ${_bp}."
      break
    fi
  done
fi

# Strategy 2: Try listing open billing accounts using each org project as the billing/quota project
if [ -z "${billing_account}" ]; then
  for _bp in ${_org_projects}; do
    billing_account=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud billing accounts list --account="${gcp_account_name}" --billing-project="${_bp}" --filter="open=true" --format="value(ACCOUNT_ID)" --limit=1 --quiet 2>/dev/null || true)
    if [ -n "${billing_account}" ]; then
      _verified_billing_proj="${_bp}"
      echo "Recovered Billing Account (${billing_account}) via quota project ${_bp}."
      break
    fi
  done
fi

# Strategy 3: If all existing projects in the org had cloudbilling.googleapis.com disabled (e.g., coming straight from
# l400-agentic-data-analytics or l400-agentic-data-eng without a seed project that enabled Cloud Billing API),
# automatically enable cloudbilling.googleapis.com on the first active org project and read its billingAccountName.
if [ -z "${billing_account}" ] && [ -n "${_org_projects}" ]; then
  _first_bp=$(echo "${_org_projects}" | head -n 1)
  if [ -n "${_first_bp}" ]; then
    echo "Enabling cloudbilling.googleapis.com on existing project ${_first_bp} to auto-discover Billing Account..."
    CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud services enable cloudbilling.googleapis.com --project="${_first_bp}" --account="${gcp_account_name}" --quiet >/dev/null 2>&1 || true
    for _retry in 1 2 3; do
      _bname=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud billing projects describe "${_first_bp}" --account="${gcp_account_name}" --billing-project="${_first_bp}" --format="value(billingAccountName)" --quiet 2>/dev/null || true)
      if [[ "${_bname}" == billingAccounts/* ]]; then
        billing_account="${_bname#billingAccounts/}"
        _verified_billing_proj="${_first_bp}"
        echo "Recovered Billing Account (${billing_account}) after enabling Cloud Billing API on ${_first_bp}."
        break
      fi
      billing_account=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud billing accounts list --account="${gcp_account_name}" --billing-project="${_first_bp}" --filter="open=true" --format="value(ACCOUNT_ID)" --limit=1 --quiet 2>/dev/null || true)
      if [ -n "${billing_account}" ]; then
        _verified_billing_proj="${_first_bp}"
        echo "Recovered Billing Account (${billing_account}) after enabling Cloud Billing API on ${_first_bp}."
        break
      fi
      sleep 2
    done
  fi
fi

# Strategy 4: Direct open billing accounts list (without --billing-project, for brand-new orgs with zero projects)
if [ -z "${billing_account}" ]; then
  billing_account=$(CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud billing accounts list --account="${gcp_account_name}" --filter="open=true" --format="value(ACCOUNT_ID)" --limit=1 --quiet 2>/dev/null || CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud beta billing accounts list --account="${gcp_account_name}" --format="value(ACCOUNT_ID)" --limit=1 --quiet 2>/dev/null || true)
fi

# Point gcloud's active project and billing/quota_project at the verified working project (until Terraform creates the new project)
if [ -n "${_verified_billing_proj}" ]; then
  CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud config set project "${_verified_billing_proj}" --quiet >/dev/null 2>&1 || true
  CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud config set billing/quota_project "${_verified_billing_proj}" --quiet >/dev/null 2>&1 || true
elif [ -n "${_prev_gcloud_proj}" ] && [ "${_prev_gcloud_proj}" != "(unset)" ] && echo "${_org_projects}" | grep -qx "${_prev_gcloud_proj}"; then
  CLOUDSDK_CORE_DISABLE_PROMPTS=1 gcloud config set project "${_prev_gcloud_proj}" --quiet >/dev/null 2>&1 || true
fi

if [ -z "${billing_account}" ]
then
  echo "Billing Account could not be automatically read."
  echo "Tip: If your gcloud CLI was pointed at another user's project, reset it to your seed project with:"
  echo "  gcloud config unset billing/quota_project && gcloud auth application-default set-quota-project <YOUR_SEED_PROJECT_ID>"
  echo "Open this link: https://console.cloud.google.com/billing/ and copy your billing account."
  echo "Your billing account will be in the format of xxxxxx-xxxxxx-xxxxxx"
  read -p "Please enter your billing account:" billing_account
else
  billing_account_length=$(echo -n "${billing_account}" | wc -m)
  billing_account_length_int=$(expr ${billing_account_length} + 0)
  if [ ${billing_account_length_int} != 20 ]
  then
    echo "You have more than one billing account, please manually enter the correct one."
    echo "Your billing account will be in the format of xxxxxx-xxxxxx-xxxxxx"
    read -p "Please enter your billing account:" billing_account
  else
    echo "Billing Account was automatically retrieved."
  fi
fi

echo "gcp_account_name: ${gcp_account_name}"
echo "billing_account:  ${billing_account}"
echo "org_id:           ${org_id}"

echo "*********************************************************"
read -p "Press [Enter] key if all the above items are set (gcp_account_name, org_id, billing_account). If not press Ctrl+C ..."
echo "*********************************************************"


####################################################################################
# Deploy Terraform
####################################################################################
currentDir=$(pwd -P)
export TF_LOG=INFO
export TF_LOG_PATH="${currentDir}/tf.log"

cd "./terraform"

# Initialize Terraform
terraform init

# Validate
terraform validate

start=$(date)

echo "terraform apply -var=\"gcp_account_name=${gcp_account_name}\" -var=\"org_id=${org_id}\" -var=\"billing_account=${billing_account}\" -var=\"project_id=DEMO-NAME\""

# Strip any stale quota_project_id from a temporary ADC copy so the impersonated
# service account in the new project never sends X-Goog-User-Project for an old project.
unset GOOGLE_CLOUD_QUOTA_PROJECT
_adc_src="${GOOGLE_APPLICATION_CREDENTIALS:-${HOME}/.config/gcloud/application_default_credentials.json}"
_adc_tmp=""
if [ -f "${_adc_src}" ]; then
  _adc_tmp="$(mktemp)"
  python3 -c '
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
d.pop("quota_project_id", None)
json.dump(d, open(sys.argv[2], "w", encoding="utf-8"))
' "${_adc_src}" "${_adc_tmp}" 2>/dev/null || cp "${_adc_src}" "${_adc_tmp}"
  chmod 600 "${_adc_tmp}"
fi

# Run the Terraform Apply
if [ -n "${_adc_tmp}" ] && [ -f "${_adc_tmp}" ]; then
  GOOGLE_APPLICATION_CREDENTIALS="${_adc_tmp}" terraform apply -auto-approve \
    -var="gcp_account_name=${gcp_account_name}" \
    -var="org_id=${org_id}" \
    -var="billing_account=${billing_account}" \
    -var="project_id=DEMO-NAME"
  terraform_exit_code=$?
  rm -f "${_adc_tmp}"
else
  terraform apply -auto-approve \
    -var="gcp_account_name=${gcp_account_name}" \
    -var="org_id=${org_id}" \
    -var="billing_account=${billing_account}" \
    -var="project_id=DEMO-NAME"
  terraform_exit_code=$?
fi
echo "Terraform exit code: ${terraform_exit_code}"

echo "Terraform Times"
stop=$(date)
echo "Start time: ${start}"
echo "Stop  time: ${stop}"
echo ""

if [ $terraform_exit_code -eq 0 ]
then
  
  # Write out the output variables 
  terraform output -json > tf-output.json

  # Get the name of the bucket the user specified to upload the output file
  terraform_output_bucket=$(terraform output -raw terraform-output-bucket)
  echo "terraform_output_bucket: ${terraform_output_bucket}"

  # Copy TF Output - Check to see if the user did not specify an output bucket
  if [[ $terraform_output_bucket == *"Error"* ]]; 
  then
    echo "No terraform_output_bucket specified.  Not copying tf-output.json"
  else
    echo "Copying tf-output.json: gsutil cp tf-output.json gs://${terraform_output_bucket}/terraform/output/"
    gsutil cp tf-output.json "gs://${terraform_output_bucket}/terraform/output/"
  fi

  # # Copy the EMPTY org policies over the existing one
  # # Run Terraform apply again to then revert the org policies back to "inherit from parent"
  # if [ -f "../terraform-modules/org-policies/org-policies-original.txt" ]; then
  #   echo "The Org Policies file has already been replaced"
  # else
  #   echo "Replacing the Org Policies file and revoking the policy exceptions used during the deployment"
  #   mv ../terraform-modules/org-policies/org-policies.tf ../terraform-modules/org-policies/org-policies-original.txt
  #   cp ../terraform-modules/org-policies-destroy/org-policies.tf ../terraform-modules/org-policies/org-policies.tf

  #   echo "Start Terraform (Org Policies Revoke)"
  #   echo $(date)
  #   echo ""

  #   start=$(date)

  #   # Run the Terraform Apply (to destroy the org policies)
  #   terraform apply -auto-approve \
  #     -var="gcp_account_name=${gcp_account_name}" \
  #     -var="org_id=${org_id}" \
  #     -var="billing_account=${billing_account}" \
  #     -var="project_id=DEMO-NAME"

  #   # Move the files back so Git does not check in the wrong file
  #   # Also, if we do another deployment we want to disable the policies so we do not interfere with the deployment
  #   # and then re-enable them.
  #   rm ../terraform-modules/org-policies/org-policies.tf
  #   mv ../terraform-modules/org-policies/org-policies-original.txt ../terraform-modules/org-policies/org-policies.tf

  #   echo "Terraform Times"
  #   stop=$(date)
  #   echo "Start time: ${start}"
  #   echo "Stop  time: ${stop}"
  #   echo ""

  # fi  
fi

cd ..

echo "terraform apply -var=\"gcp_account_name=${gcp_account_name}\" -var=\"org_id=${org_id}\" -var=\"billing_account=${billing_account}\" -var=\"project_id=DEMO-NAME\""

echo "*********************************************************"
echo "Done"
echo "*********************************************************"
