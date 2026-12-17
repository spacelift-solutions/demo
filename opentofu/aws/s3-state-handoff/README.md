# Keep OpenTofu state in your own S3 bucket

Seed a state file from a laptop, let Spacelift pick it up, and confirm that a Spacelift apply writes another version of the same object.
The workload uses `terraform_data`, so the only AWS resources are the state bucket and its access controls.

- **`s3-state-handoff-storage`** provisions the private, encrypted, versioned bucket.
  This stack uses Spacelift-managed state.
- **`s3-state-handoff-workload`** runs OpenTofu with **Manage state** off.
  The S3 backend uses temporary credentials from the Solutions demo AWS integration and creates a `.tflock` object beside the state while it holds the lock.

See the documentation for [Spacelift state management](https://docs.spacelift.io/vendors/terraform/state-management) and the [OpenTofu S3 backend](https://opentofu.org/docs/v1.10/language/settings/backends/s3/).

## Before presenting

1. Apply the admin stack's changes from [`admin/s3_state_handoff.tf`](../../../admin/s3_state_handoff.tf).
   Both demo stacks track `main` by default.
   To stage a reviewed branch, set `TF_VAR_s3_state_handoff_branch` on the admin stack to that branch before applying the admin changes.
2. Run and confirm `s3-state-handoff-storage`.
   Check that it finishes and that the bucket's versioning status is **Enabled**.
   Both stacks use the existing `demo` AWS integration.
3. Use OpenTofu 1.10.6 locally to match the stacks.
   Authenticate to the same AWS sandbox using a profile with access to the demo state and lock objects, then copy the three values from the storage stack's Outputs tab.
   Start from a fresh checkout of the branch the stacks track.

   ```sh
   export TF_VAR_state_bucket='<state_bucket output>'
   export TF_VAR_state_key='<state_key output>'
   export TF_VAR_state_region='<state_region output>'
   workload=opentofu/aws/s3-state-handoff/workload

   tofu -chdir="$workload" init
   tofu -chdir="$workload" apply -var='revision=v1'
   tofu -chdir="$workload" output -raw release_id
   ```

4. In the workload stack, leave `TF_VAR_revision` unset until the live update.
   Trigger a tracked run and save its URL after it finishes with **No changes**.
   Keep that run open so you can start the demo with a finished result.

## Live walkthrough

1. Open the workload stack's settings and point out **Manage state** is off.
   Open the workload [backend block](workload/main.tf) and show the S3 key and native locking.
   In S3, open the demo bucket and show the current version of `demo/terraform.tfstate`.
2. Open the completed **No changes** run.
   The laptop created the release, and Spacelift found it in the same state without importing or recreating anything.
3. In the stack's Environment tab, add `TF_VAR_revision=v2`.
   Trigger a tracked run, show **0 to add, 1 to change, 0 to destroy**, then confirm it.
4. Refresh the S3 object's versions.
   Show the earlier version and the new current version.
   In the workload stack's Outputs tab, show revision `v2` and compare `release_id` with the ID from the local seed.

To display the S3 version metadata and verify the update from the laptop:

```sh
aws --region "$TF_VAR_state_region" s3api list-object-versions \
  --bucket "$TF_VAR_state_bucket" --prefix "$TF_VAR_state_key" \
  --query "Versions[?Key=='${TF_VAR_state_key}'].[VersionId,IsLatest,LastModified]" \
  --output table
tofu -chdir="$workload" output -raw revision
tofu -chdir="$workload" output -raw release_id
```

Keep the rehearsal run and S3 versions open as a fallback if a live run queues.
After rehearsing, remove `TF_VAR_revision` from the workload stack and confirm a tracked run that returns the state to `v1`.
Leave the bucket's version history in place for the demo.

## Tear down

Finish or discard any workload runs, then disable new runs on that stack.
If you're finished with the demo, empty the dedicated bucket in the S3 console, including object versions and delete markers, then run **Destroy** on the storage stack.
Bucket deletion stays blocked while objects or versions remain.
The admin stack owns both stack definitions.
