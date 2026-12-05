#' @title Virusinterpreter Object
#'
#' @description
#' Virusinterpreter file parsing and manipulation.
#' @examples
#' cls <- Virusinterpreter; tool <- "virusinterpreter"
#' indir <- system.file("extdata/oa", tool, package = "tidywigits")
#' odir <- tempdir()
#' id <- paste0(tool, "_run1")
#' obj <- cls$new(indir)
#' obj$run(output_dir = odir, format = "parquet", input_id = id)
#' (lf <- list.files(odir, pattern = paste0(tool, "_.*parquet"), full.names = FALSE))
#' @testexamples
#' expect_equal(length(lf), 2)
#' # two versions (latest, v1.4): pick each by its columns
#' vi_all <- lapply(file.path(odir, lf), arrow::read_parquet)
#' has <- function(col) vapply(vi_all, function(d) col %in% names(d), logical(1))
#' vi <- vi_all[[which(has("blacklisted"))]]
#' expect_named(vi, c("input_id", "taxid", "name", "qc_status", "integrations", "interpretation",
#'   "percentage_covered", "mean_coverage", "expected_clonal_coverage", "reported",
#'   "blacklisted", "driver_likelihood"))
#' expect_equal(nrow(vi), 1L)
#' # v1.4 (VI v1.2-v1.4; oncoanalyser v1.0.0 ships v1.3): no blacklisted column
#' vi_v14 <- vi_all[[which(!has("blacklisted"))]]
#' expect_equal(setdiff(names(vi), names(vi_v14)), "blacklisted")
#' expect_equal(nrow(vi_v14), 1L)
#' @export
Virusinterpreter <- R6::R6Class(
  "Virusinterpreter",
  cloneable = FALSE,
  inherit = Tool,
  public = list(
    #' @description Create a new Virusinterpreter object.
    #' @param path (`character(1)`)\cr
    #' Output directory of tool. If `files_tbl` is supplied, this is ignored.
    #' @param files_tbl (`tibble(n)`)\cr
    #' Tibble of files from [nemo::list_files_dir()].
    initialize = function(path = NULL, files_tbl = NULL) {
      super$initialize(
        name = "virusinterpreter",
        pkg = pkg_name,
        path = path,
        files_tbl = files_tbl
      )
    }
  )
)
