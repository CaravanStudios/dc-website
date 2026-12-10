#!/bin/bash
# Copyright 2023 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.


# Convenience script for updating git submodules
# Each submodule is synced with the latest master branch from datacommonsorg.
# Submodules without a datacommonsorg remote (custom ones) are synced with
# 'origin' and the branch set in .gitmodules (default: master).
#
# Requires: git to be installed
#
# Usage: ./scripts/update_git_submodules.sh from root directory
#
# After it runs, commit the new submodule commits (e.g. git add mixer import).


# Helper function to pull the latest branch for the current submodule.
# Uses $name and $toplevel, set by 'git submodule foreach'.
pull_upstream_master() {
  # Find the name of the remote associated with the datacommonsorg repo for the current submodule
  # If there are multiple remotes with 'datacommonsorg' in their URL, pick the first one
  upstream_remote=$(git remote -v | awk '/datacommonsorg/ && /\(push\)/ {print $1; exit}')
  branch=master
  if [ -z "$upstream_remote" ]; then
    upstream_remote=origin
    branch=$(git config -f "$toplevel/.gitmodules" "submodule.$name.branch" || echo master)
  fi
  echo "Pulling '${branch}' from remote '${upstream_remote}'"
  git pull "$upstream_remote" "$branch"
}
export -f pull_upstream_master

# Init submodules first: 'git submodule update' checks out the commits stored
# in this repo, so running it after the pull would undo the pull.
git submodule update --init --recursive
git submodule foreach 'bash -c pull_upstream_master'
