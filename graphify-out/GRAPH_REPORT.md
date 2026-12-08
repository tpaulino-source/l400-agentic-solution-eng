# Graph Report - agentic-solution-template  (2026-11-14)

## Corpus Check
- 62 files · ~69,885 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 4)

## Summary
- 498 nodes · 839 edges · 30 communities (21 shown, 9 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 18 edges (avg confidence: 0.86)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Terraform Root & Org Policies
- Specification Ledger Indexer
- Core Infrastructure & Networking
- GCP API Enablement
- Skill Optimization & Evaluation Loop
- Governance Rules & Skill Creator
- Eval Viewer & Review Server
- Agent Routing & Template Docs
- BigQuery Stored Procedures & Routines
- GitHub Actions CI Workflow
- Colab Enterprise Notebook Generation
- Colab Enterprise Notebook Deployment
- IAM & Service Account Impersonation
- Benchmark Aggregation & Metrics
- Dependabot Dependency Automation
- Architecture Diagram & Context Pillars
- Skill Packaging & Validation
- GCP Project Provisioning
- Primary Deployment Script
- Active Billing Deployment Script
- Lab Verification Proxy
- System Initialization Module
- Org Policies Teardown
- Environment Cleanup Script
- Existing-Project Deployment Script

## God Nodes (most connected - your core abstractions)
1. `var.project_id` - 39 edges
2. `module.resources` - 26 edges
3. `module.sql-scripts` - 23 edges
4. `var.project_id` - 21 edges
5. `index_design_specs()` - 20 edges
6. `module.service-account` - 14 edges
7. `module.project` - 13 edges
8. `local.local_project_id` - 13 edges
9. `run_loop()` - 11 edges
10. `local_file.local_file_colab_enterprise_notebooks` - 11 edges

## Surprising Connections (you probably didn't know these)
- `Master Agentic Prompt & 7-Layer Workspace Protocol` --semantically_similar_to--> `7-Layer Repository Map`  [INFERRED] [semantically similar]
  docs/requirements/MASTER_AGENTIC_PROMPT.md → AGENTIC-PROJECT-STRUCTURE.md
- `module.project` --module_source--> `Terraform module: terraform-modules/project`  [EXTRACTED]
  terraform/main.tf → terraform-modules/project/project.tf
- `module.service-account` --module_source--> `Terraform module: terraform-modules/service-account`  [EXTRACTED]
  terraform/main.tf → terraform-modules/service-account/service-account.tf
- `module.apis-batch-enable` --module_source--> `Terraform module: terraform-modules/apis-batch-enable`  [EXTRACTED]
  terraform/main.tf → terraform-modules/apis-batch-enable/batch-enable-apis.tf
- `module.resources` --module_source--> `Terraform module: terraform-modules/resources`  [EXTRACTED]
  terraform/main.tf → terraform-modules/resources/resources.tf

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Skill Creator Quantitative Grading, Benchmarking & Review Pipeline** — _agents_skills_skill_creator_skill_skill_creator, _agents_skills_skill_creator_agents_grader_grader_agent, _agents_skills_skill_creator_agents_analyzer_benchmark_pattern_analyzer, _agents_skills_skill_creator_references_schemas_evals_and_grading_schema, _agents_skills_skill_creator_references_schemas_benchmark_and_comparison_schema, _agents_skills_skill_creator_eval_viewer_viewer_eval_viewer_ui [EXTRACTED 1.00]
- **Blind A/B Comparison & Post-hoc Analysis Workflow** — _agents_skills_skill_creator_skill_skill_creator, _agents_skills_skill_creator_agents_comparator_blind_comparator, _agents_skills_skill_creator_agents_analyzer_post_hoc_analyzer, _agents_skills_skill_creator_references_schemas_benchmark_and_comparison_schema [EXTRACTED 1.00]
- **Agent Configuration Synchronization & Dynamic Skill Consumption (agent-config.json)** — _agents_rules_terraform_standards_post_deploy_agent_config_sync, _agents_rules_agent_skills_standards_dynamic_agent_config_pattern, _agents_skills_spec_ledger_skill_spec_ledger [INFERRED 0.95]
- **Unified Agentic Symlink Entrypoint Mesh** — agents_system_instructions, claude_system_instructions_symlink, gemini_system_instructions_symlink, using_this_template_prompt_scaffolding_workflow [EXTRACTED 1.00]
- **7-Layer Intent-Driven Governance & PoC Synthesis Architecture** — agentic_project_structure_seven_layer_map, docs_requirements_master_agentic_prompt_architect_protocol, docs_llms_system_architecture_context, run_graphify_execution_instructions [EXTRACTED 1.00]
- **Template Scaffolding & GCP Infrastructure Bootstrap Pipeline** — using_this_template_manual_setup_guide, using_this_template_prompt_scaffolding_workflow, readme_agentic_gcp_template, logging_into_gcloud_auth_bootstrap [INFERRED 0.85]

## Communities (30 total, 9 thin omitted)

### Community 0 - "Terraform Root & Org Policies"
Cohesion: 0.09
Nodes (58): Terraform module: terraform, local.code_bucket, local.dataflow_staging_bucket, local.DEMO-NAME-UNDERSCORE_bucket, local.local_impersonation_account, local.local_project_id, module.apis-batch-enable, module.org-policies (+50 more)

### Community 1 - "Specification Ledger Indexer"
Cohesion: 0.06
Nodes (28): build_workspace_file_index(), compute_sha256_short(), count_existing_targets(), discover_known_datasets(), discover_target_files_from_body(), add_candidate(), extract_api_endpoints(), extract_design_deltas() (+20 more)

### Community 2 - "Core Infrastructure & Networking"
Cohesion: 0.11
Nodes (43): Terraform module: terraform-modules/resources, google_bigquery_connection.biglake_connection, google_bigquery_connection.vertex_ai_connection, google_bigquery_dataset.google_bigquery_dataset_DEMO-NAME-UNDERSCORE, google_compute_firewall.subnet_firewall_rule, google_compute_network.default_network, google_compute_router_nat.nat-config-distinct-regions, google_compute_router.nat-router-distinct-regions (+35 more)

### Community 3 - "GCP API Enablement"
Cohesion: 0.09
Nodes (41): Terraform module: terraform-modules/apis-batch-enable, google_project_service.geminidataanalytics, google_project_service.iam, google_project_service.iamcredentials, google_project_service.knowledgegraph, google_project_service.managedkafka, google_project_service.service-aiplatform, google_project_service.service-analyticshub (+33 more)

### Community 4 - "Skill Optimization & Evaluation Loop"
Cohesion: 0.09
Nodes (13): generate_html(), main(), _call_claude(), improve_description(), main(), find_project_root(), main(), run_eval() (+5 more)

### Community 5 - "Governance Rules & Skill Creator"
Cohesion: 0.09
Nodes (17): Agent Skills & Python Scripting Standards, Antigravity CLI Skill Directory Structure, Lab Governance & Evaluation Boundaries, Post-Deployment agent-config.json Synchronization, Google Cloud Argolis Terraform Standards, Benchmark Results Pattern Analyzer, Post-hoc Analyzer Agent, Blind Comparator Agent (+9 more)

### Community 6 - "Eval Viewer & Review Server"
Cohesion: 0.14
Nodes (10): build_run(), embed_file(), find_runs(), _find_runs_recursive(), generate_html(), get_mime_type(), _kill_port(), load_previous_iteration() (+2 more)

### Community 7 - "Agent Routing & Template Docs"
Cohesion: 0.13
Nodes (15): 7-Layer Repository Map, Agentic Project Structure & Workspace Architecture, AGENTS.md Global System Instructions, Project Authors & Contributors (Google LLC, Adam Paternostro), Project Change Log, CLAUDE.md Agent System Instructions, Contribution Guidelines & Google CLA, Machine-Readable System Architecture & Context (llms.txt) (+7 more)

### Community 8 - "BigQuery Stored Procedures & Routines"
Cohesion: 0.14
Nodes (21): Terraform module: terraform-modules/sql-scripts, google_bigquery_routine.clean_llmgemini_pro_result_as_json_json, google_bigquery_routine.gemini_pro_result_as_string, google_bigquery_routine.initialize, null_resource.call_sp_initialize, var.appengine_region, var.bigquery_DEMO-NAME-UNDERSCORE_dataset, var.bigquery_non_multi_region (+13 more)

### Community 9 - "GitHub Actions CI Workflow"
Cohesion: 0.11
Nodes (17): runs-on, steps, timeout-minutes, concurrency, cancel-in-progress, group, jobs, build (+9 more)

### Community 10 - "Colab Enterprise Notebook Generation"
Cohesion: 0.21
Nodes (17): Terraform module: terraform-modules/colab-deployment-create-files, google_dataform_repository.notebook_repo, local.colab_enterprise_notebooks, local_file.local_file_colab_enterprise_notebooks, local_file.local_file_colab_enterprise_notebooks_base64, local.notebook_names, var.bigquery_DEMO-NAME-UNDERSCORE_dataset, var.dataflow_service_account (+9 more)

### Community 11 - "Colab Enterprise Notebook Deployment"
Cohesion: 0.15
Nodes (16): Terraform module: terraform-modules/colab-deployment-deploy, local.DEMO-NAME-UNDERSCORE_notebooks, local.notebook_names, null_resource.commit_DEMO-NAME-UNDERSCORE_notebooks, var.bigquery_DEMO-NAME-UNDERSCORE_dataset, var.dataflow_service_account, var.dataflow_staging_bucket, var.dataform_region (+8 more)

### Community 12 - "IAM & Service Account Impersonation"
Cohesion: 0.31
Nodes (14): Terraform module: terraform-modules/service-account, google_organization_iam_member.organization, google_project_iam_member.gcp_account_owner, google_project_iam_member.impersonation_account_owner, google_project_iam_member.service_account_cloud_function_v2, google_project_iam_member.service_account_owner, google_service_account_iam_member.service_account_impersonation, google_service_account.service_account (+6 more)

### Community 13 - "Benchmark Aggregation & Metrics"
Cohesion: 0.21
Nodes (6): aggregate_results(), calculate_stats(), generate_benchmark(), generate_markdown(), load_run_results(), main()

### Community 14 - "Dependabot Dependency Automation"
Cohesion: 0.15
Nodes (12): default-days, patterns, dependencies, interval, updates, cooldown, directory, groups (+4 more)

### Community 15 - "Architecture Diagram & Context Pillars"
Cohesion: 0.22
Nodes (12): agent-config.json (State), AGENTS.md (The Router), AI Agent Core, Contextual Pillars, Intent-Driven Engineering Agentic Workflows Architecture Diagram, Evals & Verification Loop, Execution Stage, Google Cloud Platform (GCP) (+4 more)

### Community 16 - "Skill Packaging & Validation"
Cohesion: 0.23
Nodes (4): main(), package_skill(), should_exclude(), validate_skill()

### Community 17 - "GCP Project Provisioning"
Cohesion: 0.48
Nodes (6): Terraform module: terraform-modules/project, google_project.project, output.output-project-number, var.billing_account, var.org_id, var.project_id

### Community 18 - "Primary Deployment Script"
Cohesion: 0.50
Nodes (3): deploy.sh script, TF_LOG, TF_LOG_PATH

### Community 19 - "Active Billing Deployment Script"
Cohesion: 0.50
Nodes (3): deploy-active-billing.sh script, TF_LOG, TF_LOG_PATH

### Community 21 - "System Initialization Module"
Cohesion: 0.50
Nodes (3): Terraform module: terraform-modules/initialize-system, var.bigquery_DEMO-NAME-UNDERSCORE_dataset, var.project_id

## Knowledge Gaps
- **13 isolated node(s):** `TF_LOG`, `TF_LOG_PATH`, `TF_LOG`, `TF_LOG_PATH`, `Apache License 2.0 (Copyright 2026 Anthropic, PBC)` (+8 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 169 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `module.resources` connect `Terraform Root & Org Policies` to `Core Infrastructure & Networking`?**
  _High betweenness centrality (0.059) - this node is a cross-community bridge._
- **What connects `TF_LOG`, `TF_LOG_PATH`, `TF_LOG` to the rest of the system?**
  _13 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Terraform Root & Org Policies` be split into smaller, more focused modules?**
  _Cohesion score 0.08688524590163935 - nodes in this community are weakly interconnected._
- **Why does `Terraform module: terraform-modules/resources` connect `Core Infrastructure & Networking` to `Terraform Root & Org Policies`?**
  _High betweenness centrality (0.051) - this node is a cross-community bridge._
- **Should `Specification Ledger Indexer` be split into smaller, more focused modules?**
  _Cohesion score 0.05747126436781609 - nodes in this community are weakly interconnected._
- **Why does `module.apis-batch-enable` connect `Terraform Root & Org Policies` to `GCP API Enablement`?**
  _High betweenness centrality (0.051) - this node is a cross-community bridge._
- **Should `Core Infrastructure & Networking` be split into smaller, more focused modules?**
  _Cohesion score 0.10676532769556026 - nodes in this community are weakly interconnected._