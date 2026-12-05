#' @title Cider Object
#'
#' @description
#' Cider file parsing and manipulation.
#' @examples
#' cls <- Cider; tool <- "cider"
#' indir <- system.file("extdata/oa", tool, package = "tidywigits")
#' odir <- tempdir()
#' id <- paste0(tool, "_run1")
#' obj <- cls$new(indir)
#' obj$run(output_dir = odir, format = "parquet", input_id = id)
#' (lf <- list.files(odir, pattern = paste0(tool, "_.*parquet"), full.names = FALSE))
#' @testexamples
#' expect_equal(length(lf), 7)
#' lstat <- nemo::read_parquet_grep(odir, lf, "cider_locusstats")
#' expect_named(lstat, c("input_id", "locus", "reads_used", "reads_total", "downsampled",
#'   "sequences", "sequences_pass"))
#' expect_equal(nrow(lstat), 6L)
#' # two alignment_match versions (latest, v1.1): pick each by its columns
#' amf <- grep("_cider_alignmatch", lf, value = TRUE)
#' am_all <- lapply(file.path(odir, amf), arrow::read_parquet)
#' has <- function(col) vapply(am_all, function(d) col %in% names(d), logical(1))
#' am <- am_all[[which(has("full_seq"))]]
#' expect_named(am, c("input_id", "cdr3_seq", "full_seq", "match_type", "gene", "functionality",
#'   "layout_align_start", "layout_align_end", "align_score", "ref_contig", "ref_start", "ref_end",
#'   "strand", "ref_contig_length", "cigar", "edit_distance", "query_seq_start", "query_seq_end",
#'   "query_seq"))
#' # v1.1 (oncoanalyser v2.3.0): blastn-style columns, ref_contig after ref_end
#' am_v11 <- am_all[[which(has("p_ident"))]]
#' expect_named(am_v11, c("input_id", "cdr3_seq", "cdr3_aa", "match_type", "gene", "functionality",
#'   "p_ident", "align_start", "align_end", "align_score", "ref_strand", "ref_start", "ref_end",
#'   "ref_contig", "query_seq"))
#' expect_equal(nrow(am_v11), 10L)
#' bl <- nemo::read_parquet_grep(odir, lf, "cider_blastn")
#' expect_true("p_ident" %in% names(bl))
#' # three vdj versions (latest, v1.1, v1.0.0): pick each by its columns
#' vdjf <- grep("_cider_vdj", lf, value = TRUE)
#' vdj_all <- lapply(file.path(odir, vdjf), arrow::read_parquet)
#' vhas <- function(col) vapply(vdj_all, function(d) col %in% names(d), logical(1))
#' vdj_new <- vdj_all[[which(vhas("shm_status"))]]
#' expect_true(all(c("alignment_status", "v_gene_supplementary") %in% names(vdj_new)))
#' expect_false("d_pident" %in% names(vdj_new))
#' vdj_old <- vdj_all[[which(vhas("blastn_status"))]]
#' expect_true("d_pident" %in% names(vdj_old))
#' # v1.1 (oncoanalyser v2.3.0): alignment_status + *_gene_supplementary, keeps d_pident, no SHM/PIdent* extras
#' vdj_v11 <- vdj_all[[which(vhas("alignment_status") & !vhas("shm_status"))]]
#' expect_true(all(c("d_pident", "v_gene_supplementary", "j_gene_supplementary") %in% names(vdj_v11)))
#' expect_false(any(c("blastn_status", "v_pident_len") %in% names(vdj_v11)))
#' expect_equal(ncol(vdj_v11), 52L)
#' @export
Cider <- R6::R6Class(
  "Cider",
  cloneable = FALSE,
  inherit = Tool,
  public = list(
    #' @description Create a new Cider object.
    #' @param path (`character(1)`)\cr
    #' Output directory of tool. If `files_tbl` is supplied, this is ignored.
    #' @param files_tbl (`tibble(n)`)\cr
    #' Tibble of files from [nemo::list_files_dir()].
    initialize = function(path = NULL, files_tbl = NULL) {
      super$initialize(name = "cider", pkg = pkg_name, path = path, files_tbl = files_tbl)
    }
  )
)
