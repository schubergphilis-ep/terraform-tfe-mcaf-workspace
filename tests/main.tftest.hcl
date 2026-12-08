run "setup" {
  module {
    source = "./tests/setup"
  }
}

mock_provider "tfe" {}

// The default test checks logic in module when using it's default values when creating a plan.
// Additional tests below check individual variables and changes to their defaults. Try not to
// create assertions for resource fields that reference just the variable.

run "default" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                   = "basic-workspace-${run.setup.random_string}"
    terraform_organization = "my-test-org"
  }

  assert {
    condition     = tfe_workspace.default.name == "basic-workspace-${run.setup.random_string}"
    error_message = "Expected workspace name to be \"basic-workspace-${run.setup.random_string}\""
  }

  assert {
    condition     = tfe_workspace.default.allow_destroy_plan == true
    error_message = "Expected allow_destroy_plan to be true"
  }

  assert {
    condition     = tfe_workspace.default.assessments_enabled == true
    error_message = "Expected assessments_enabled to be true"
  }

  assert {
    condition     = tfe_workspace.default.auto_apply == false
    error_message = "Expected auto_apply to be false"
  }

  assert {
    condition     = tfe_workspace.default.file_triggers_enabled == false
    error_message = "Expected file_triggers_enabled to be false"
  }

  assert {
    condition     = tfe_workspace.default.trigger_patterns == null
    error_message = "Expected trigger_patterns to be null"
  }

  assert {
    condition     = tfe_workspace.default.organization == "my-test-org"
    error_message = "Expected organization to be \"my-test-org\""
  }

  assert {
    condition     = tfe_workspace.default.queue_all_runs == true
    error_message = "Expected queue_all_runs to be true"
  }

  assert {
    condition     = tfe_workspace.default.terraform_version == "latest"
    error_message = "Expected terraform_version to be \"latest\""
  }

  assert {
    condition     = tfe_workspace_settings.default.execution_mode == "remote"
    error_message = "Expected execution_mode to be \"remote\""
  }
}

run "no_repository_identifier_ignores_working_directory" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                   = "basic-workspace-${run.setup.random_string}"
    terraform_organization = "my-test-org"

    working_directory = "terraform/dev"
  }

  assert {
    condition     = tfe_workspace.default.working_directory == null
    error_message = "Expected working_directory to be null when no repository is connected and working_directory_without_vcs is false"
  }
}

run "set_working_directory_without_vcs" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                   = "basic-workspace-${run.setup.random_string}"
    terraform_organization = "my-test-org"

    working_directory             = "terraform/dev"
    working_directory_without_vcs = true
  }

  assert {
    condition     = tfe_workspace.default.working_directory == "terraform/dev"
    error_message = "Expected working_directory to be \"terraform/dev\" when working_directory_without_vcs is true"
  }

  assert {
    condition     = length(tfe_workspace.default.vcs_repo) == 0
    error_message = "Expected no VCS repository to be connected"
  }

  assert {
    condition     = tfe_workspace.default.file_triggers_enabled == false
    error_message = "Expected file_triggers_enabled to be false when no repository is connected"
  }
}

run "set_repository_identifier" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                   = "basic-workspace-${run.setup.random_string}"
    terraform_organization = "my-test-org"

    oauth_token_id        = "ot-xxxxxxxxxxxxxxxx"
    repository_identifier = "test/test"
  }

  assert {
    condition     = tfe_workspace.default.file_triggers_enabled == true
    error_message = "Expected file_triggers_enabled to be true"
  }

  assert {
    condition     = length(tfe_workspace.default.trigger_patterns) == 2
    error_message = "Expected trigger_patterns to contain 2 elements"
  }

  assert {
    condition     = contains(tfe_workspace.default.trigger_patterns, "terraform/*")
    error_message = "Expected trigger_patterns to contain \"terraform/*\""
  }

  assert {
    condition     = contains(tfe_workspace.default.trigger_patterns, "modules/**/*")
    error_message = "Expected trigger_patterns to contain \"modules/**/*\""
  }
}


run "set_repository_identifier_and_set_file_triggers_enabled_false" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                   = "basic-workspace-${run.setup.random_string}"
    terraform_organization = "my-test-org"

    oauth_token_id        = "ot-xxxxxxxxxxxxxxxx"
    repository_identifier = "test/test"
    file_triggers_enabled = false
  }

  assert {
    condition     = tfe_workspace.default.file_triggers_enabled == false
    error_message = "Expected file_triggers_enabled to be false"
  }

  assert {
    condition     = tfe_workspace.default.trigger_patterns == null
    error_message = "Expected trigger_patterns to be null"
  }
}

run "set_repository_identifier_and_set_multiple_trigger_patterns" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                   = "basic-workspace-${run.setup.random_string}"
    terraform_organization = "my-test-org"

    oauth_token_id        = "ot-xxxxxxxxxxxxxxxx"
    repository_identifier = "test/test"
    trigger_patterns      = ["path1/*.tf", "path2/*.tf"]
  }

  assert {
    condition     = length(tfe_workspace.default.trigger_patterns) == 3
    error_message = "Expected trigger_patterns to contain 3 elements"
  }

  assert {
    condition     = tfe_workspace.default.trigger_patterns[0] == "path1/*.tf"
    error_message = "Expected trigger_patterns[1] to be \"path1/*.tf\""
  }

  assert {
    condition     = tfe_workspace.default.trigger_patterns[1] == "path2/*.tf"
    error_message = "Expected trigger_patterns[2] to be \"path2/*.tf\""
  }

  assert {
    condition     = tfe_workspace.default.trigger_patterns[2] == "terraform/*"
    error_message = "Expected trigger_patterns[0] to be \"terraform/*\""
  }
}

run "set_repository_identifier_and_set_trigger_patterns_working_directory_recursive_to_true" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                   = "basic-workspace-${run.setup.random_string}"
    terraform_organization = "my-test-org"

    oauth_token_id                               = "ot-xxxxxxxxxxxxxxxx"
    repository_identifier                        = "test/test"
    trigger_patterns_working_directory_recursive = true
  }

  assert {
    condition     = length(tfe_workspace.default.trigger_patterns) == 2
    error_message = "Expected trigger_patterns to contain 2 elements"
  }

  assert {
    condition     = contains(tfe_workspace.default.trigger_patterns, "terraform/**/*")
    error_message = "Expected trigger_patterns to contain \"terraform/**/*\""
  }
}

run "set_repository_identifier_custom_working_directory_and_recursive_patterns" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                   = "basic-workspace-${run.setup.random_string}"
    terraform_organization = "my-test-org"

    oauth_token_id        = "ot-xxxxxxxxxxxxxxxx"
    repository_identifier = "test/test"

    working_directory                            = "infra"
    trigger_patterns                             = ["path1/*.tf"]
    trigger_patterns_working_directory_recursive = true
  }

  assert {
    condition     = tfe_workspace.default.file_triggers_enabled == true
    error_message = "Expected file_triggers_enabled to be true when repository is connected and triggers are configured"
  }

  assert {
    condition     = length(tfe_workspace.default.trigger_patterns) == 2
    error_message = "Expected trigger_patterns to contain 2 elements (custom pattern + infra/**/*)"
  }

  assert {
    condition     = contains(tfe_workspace.default.trigger_patterns, "path1/*.tf")
    error_message = "Expected trigger_patterns to contain \"path1/*.tf\""
  }

  assert {
    condition     = contains(tfe_workspace.default.trigger_patterns, "infra/**/*")
    error_message = "Expected trigger_patterns to contain \"infra/**/*\" when recursive is true and working_directory is \"infra\""
  }

  assert {
    condition     = tfe_workspace.default.working_directory == "infra"
    error_message = "Expected working_directory to be \"infra\""
  }
}

run "run_triggers" {
  command = plan

  module {
    source = "./"
  }

  variables {
    name                             = "run-trigger-workspace-${run.setup.random_string}"
    terraform_organization           = "my-test-org"
    run_trigger_source_workspace_ids = ["ws-source1", "ws-source2"]
  }

  assert {
    condition     = length(tfe_run_trigger.default) == 2
    error_message = "Expected 2 run triggers to be created"
  }

  assert {
    condition     = tfe_run_trigger.default["ws-source1"].sourceable_id == "ws-source1"
    error_message = "Expected run trigger sourceable_id to be \"ws-source1\""
  }
}
