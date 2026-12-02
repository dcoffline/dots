# =============================================================================
# HOST-SPECIFIC RECIPES
# =============================================================================
# Imported optionally (import?) by ~/.justfile. Recipes here only make sense
# on particular machines; guard scripts must fail clearly on the wrong host.

# dell: repair ~/.local/bin/hermes after a hermes install/update clobbers the
# dots stow symlink with a real file. Keeps installer launcher as hermes.real,
# restows dots local/, smoke-tests the local agent.
hermes-fix:
    @hermes-fix
