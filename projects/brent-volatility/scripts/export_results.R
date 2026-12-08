# Source after the complete notebook, which defines build_dir.
local({
  stopifnot(
    is.character(build_dir), length(build_dir) == 1L, nzchar(build_dir),
    identical(part5_intervals[final_forecast_columns], final_prediction_lock$intervals),
    identical(evaluation$Model, part5_intervals$Model),
    held_out$date == final_prediction_lock$target
  )

  results_dir <- file.path(build_dir, "results")
  dir.create(results_dir, recursive = TRUE, showWarnings = FALSE)

  write_result <- function(rows, name) {
    # Preserve round-trip precision for double columns and ISO dates in CSV.
    rows[] <- lapply(rows, function(column) {
      if (inherits(column, "Date")) {
        format(column, "%Y-%m-%d")
      } else {
        column
      }
    })
    text_columns <- which(vapply(rows, is.character, logical(1)))
    rows[] <- lapply(rows, function(column) {
      if (is.double(column)) {
        ifelse(is.na(column), NA_character_, sprintf("%.17g", column))
      } else {
        column
      }
    })
    utils::write.csv(rows, file.path(results_dir, paste0(name, ".csv")),
                     row.names = FALSE, na = "", quote = text_columns,
                     fileEncoding = "UTF-8")
  }

  mean_models <- data.frame(
    model = arima_comparison$Model,
    mean_term = arima_comparison[["Mean term"]],
    log_likelihood = arima_comparison[["Log-likelihood"]],
    parameters = arima_comparison[["Parameters (k)"]],
    effective_observations = effective_n,
    aicc = arima_comparison$AICc,
    delta_aicc = arima_comparison[["Delta AICc"]],
    status = arima_comparison$Status
  )
  mean_models$selected <- with(mean_models,
    model == arima_spec$model & mean_term == arima_spec$mean_term)

  variance_models <- data.frame(
    model = variance_table$Model,
    q_used_in_aicc = variance_table$q,
    log_likelihood = variance_table$LogL,
    aicc_effective_observations = N,
    aicc = variance_table$AICc,
    delta_aicc = variance_table$Delta,
    optimizer_status = default_status,
    notes = variance_notes,
    selected = variance_table$Model == variance_names[winner]
  )
  stopifnot(sum(mean_models$selected) == 1L, sum(variance_models$selected) == 1L)

  one_step <- data.frame(
    forecast_origin = final_prediction_lock$origin,
    forecast_date = final_prediction_lock$target,
    model = part5_intervals$Model,
    point_forecast_log = part5_intervals$Point,
    standard_error_log = part5_intervals$SE,
    lower_95_log = part5_intervals$Lower,
    upper_95_log = part5_intervals$Upper,
    interval_width_log = part5_intervals$Width,
    conditional_fifth_percentile_log = c(NA_real_, q05),
    width_change_percent_vs_arima = c(NA_real_, width_change)
  )

  holdout <- data.frame(
    forecast_origin = final_prediction_lock$origin,
    observation_date = held_out$date,
    model = evaluation$Model,
    actual_usd_per_barrel = held_out$P,
    actual_log = evaluation$Actual_log,
    point_forecast_log = final_prediction_lock$intervals$Point,
    lower_95_log = evaluation$Lower,
    upper_95_log = evaluation$Upper,
    interval_width_log = evaluation$Width,
    covered = evaluation$Covered,
    absolute_error_log = absolute_error,
    error_as_fraction_of_half_width = relative_error
  )

  metric_rows <- function(section, series, metrics) {
    data.frame(section = section, series = series,
               metric = names(metrics), value = unname(metrics))
  }
  moment_rows <- lapply(seq_len(nrow(part8_moments)), function(i) {
    metric_rows("Part 8", part8_moments$Series[i], c(
      observations = part8_moments$N[i],
      mean = part8_moments$Mean[i],
      standard_deviation = part8_moments$SD[i],
      excess_kurtosis = part8_moments$Excess_kurtosis[i]
    ))
  })
  diagnostics <- do.call(rbind, c(list(
    metric_rows("Part 2", arima_spec$model, c(
      stats::coef(arima_fit), innovation_variance = arima_fit$sigma2
    )),
    metric_rows("Part 4", variance_names[winner], c(
      omega = a0, alpha_1 = a1, beta_1 = b1,
      persistence = persistence, unconditional_variance = marginal_variance
    ))
  ), moment_rows, list(
    metric_rows("Part 8", "Standardized residuals", c(
      jarque_bera_statistic = unname(part8_jb$statistic),
      jarque_bera_degrees_of_freedom = unname(part8_jb$parameter),
      # tseries computes 1 - CDF, which rounds this p-value to zero.
      jarque_bera_p_value = unname(stats::pchisq(part8_jb$statistic, part8_jb$parameter,
                                                lower.tail = FALSE))
    )),
    metric_rows("Part 9", "Historical 95% intervals", with(part9_results, c(
      observations = N, failures = failures, below_lower = below, above_upper = above,
      failure_percent = failure_pct, coverage_percent = coverage_pct
    )))
  )))

  write_result(mean_models, "mean_model_comparison")
  write_result(variance_models, "variance_model_comparison")
  write_result(one_step, "one_step_forecasts")
  write_result(holdout, "holdout_evaluation")
  write_result(diagnostics, "diagnostics")
  writeLines(capture.output(utils::sessionInfo()), file.path(build_dir, "session-info.txt"))
})
