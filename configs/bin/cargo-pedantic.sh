#!/usr/bin/env bash

# simple use: cargo pedantic
# complex use: cargo +nightly pedantic --all-features --fix --allow-staged

# cargo lints: https://doc.rust-lang.org/stable/cargo/reference/lints.html
# clippy lints: https://clippy.rust-lang.org/stable/index.html
# rustc lints: https://doc.rust-lang.org/rustc/lints/listing/allowed-by-default.html
# rustdoc lints: https://doc.rust-lang.org/rustdoc/lints.html

# When used as a cargo subcommand the first argument is the subcommand which should be removed
if [[ -n $1 ]] && [[ "$0" == *"$1" ]]; then
	shift 1
fi

set -eu -o pipefail

exec nice cargo clippy --keep-going "$@" -- \
	-W clippy::alloc_instead_of_core \
	-W clippy::allow_attributes \
	-W clippy::as_underscore \
	-W clippy::assertions_on_result_states \
	-W clippy::create_dir \
	-W clippy::decimal_literal_representation \
	-W clippy::definition_in_module_root \
	-W clippy::deref_by_slicing \
	-W clippy::doc_paragraphs_missing_punctuation \
	-W clippy::else_if_without_else \
	-W clippy::empty_drop \
	-W clippy::empty_enum_variants_with_brackets \
	-W clippy::empty_structs_with_brackets \
	-W clippy::field_scoped_visibility_modifiers \
	-W clippy::filetype_is_file \
	-W clippy::float_cmp_const \
	-W clippy::fn_to_numeric_cast_any \
	-W clippy::format_push_string \
	-W clippy::if_then_some_else_none \
	-W clippy::impl_trait_in_params \
	-W clippy::inline_trait_bounds \
	-W clippy::iter_over_hash_type \
	-W clippy::large_include_file \
	-W clippy::let_underscore_untyped \
	-W clippy::lossy_float_literal \
	-W clippy::map_err_ignore \
	-W clippy::map_with_unused_argument_over_ranges \
	-W clippy::min_ident_chars \
	-W clippy::missing_assert_message \
	-W clippy::mixed_read_write_in_expression \
	-W clippy::module_name_repetitions \
	-W clippy::multiple_inherent_impl \
	-W clippy::needless_raw_strings \
	-W clippy::non_zero_suggestions \
	-W clippy::partial_pub_fields \
	-W clippy::pathbuf_init_then_push \
	-W clippy::precedence_bits \
	-W clippy::redundant_test_prefix \
	-W clippy::redundant_type_annotations \
	-W clippy::rest_pat_in_fully_bound_structs \
	-W clippy::rest_pattern_accessible_field \
	-W clippy::return_and_then \
	-W clippy::same_name_method \
	-W clippy::self_named_module_files \
	-W clippy::semicolon_inside_block \
	-W clippy::str_to_string \
	-W clippy::string_lit_chars_any \
	-W clippy::string_slice \
	-W clippy::try_err \
	-W clippy::uninhabited_references \
	-W clippy::unnecessary_rest_pattern \
	-W clippy::unnecessary_safety_comment \
	-W clippy::unnecessary_self_imports \
	-W clippy::unseparated_literal_suffix \
	-W clippy::unused_result_ok \
	-W clippy::unused_trait_names \
	-W clippy::verbose_file_reads \
	-W ambiguous_negative_literals \
	-W closure_returning_async_block \
	-W explicit_outlives_requirements \
	-W impl_trait_redundant_captures \
	-W meta_variable_misuse \
	-W non_ascii_idents \
	-W raw_borrows_via_references \
	-W redundant_imports \
	-W redundant_lifetimes \
	-W single_use_lifetimes \
	-W trivial_casts \
	-W trivial_numeric_casts \
	-W unit_bindings \
	-W unused_extern_crates \
	-W unused_lifetimes \
	-W unused_macro_rules \
	-W unused_qualifications \
	-W variant_size_differences \
	-W rust_2024_compatibility \
	-A edition-2024-expr-fragment-specifier \
	-A if-let-rescope \
	-A tail-expr-drop-order \
	-W clippy::nursery \
	-W clippy::pedantic
