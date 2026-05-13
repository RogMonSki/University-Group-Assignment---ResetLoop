# Performance

This document identifies application features at risk of performance degradation at scale and describes the benchmarking infrastructure used to guard against regressions.

## Performance risk areas

The following features are most likely to experience issues when larger volumes of data are present. Each is covered by a performance spec that asserts both execution time and query count.

| Feature | Location | Risk | Reason |
|---|---|---|---|
| `ScheduleDailyRemindersJob` | `app/jobs/schedule_daily_reminders_job.rb` | Medium-High | Scans all users with reminder preferences using JSON text column filters (unindexable). Each matching user triggers a `perform_later` INSERT into `delayed_jobs`. |
| `User#overall_completion_rate` | `app/models/concerns/user_progress.rb` | Medium | Iterates all charters, calling `total_goals_count` and `completed_goals_count` per charter, producing 2N COUNT queries. |
| `User#purge_expired_check_ins` | `app/models/user.rb` | Medium | `destroy_all` instantiates each record and cascades through `dependent: :destroy` associations (`check_in_goals`, `content_reports`), generating per-record DELETE queries. |
| `CheckIn.progressive_for_user` | `app/models/check_in.rb` | Medium | Multi-step query: goal lookup with GROUP BY → ID pluck with JOIN → final SELECT. Multiple queries with JOINs. |
| `User#goals_completed_this_week` | `app/models/concerns/user_progress.rb` | Medium | Loads all charters via associations, then queries goals with a polymorphic `owner` scope. |
| `ScheduleResetRemindersJob` | `app/jobs/schedule_reset_reminders_job.rb` | Medium | Iterates 3 user scopes with `find_each`. Each matching user triggers `perform_later` (INSERT into `delayed_jobs`) and `update!`. |
| `User#current_streak` | `app/models/concerns/user_progress.rb` | Low (was N+1) | Refactored from O(streak_length) `exists?` queries to a single `pluck` + Ruby iteration. |
| `User#longest_streak` | `app/models/concerns/user_progress.rb` | Low | Single `pluck` query; pure Ruby iteration. |
| `CheckIn.for_charter` | `app/models/check_in.rb` | Low | Single JOIN query with WHERE clauses. |
| `CheckIn#report!` | `app/models/check_in.rb` | Low | INSERT + UPDATE; row lock contention risk under concurrent access. |
| `User.active_customers` | `app/models/user.rb` | Low | JOIN + DISTINCT on `check_ins.created_at`; index-supported. |
| `CheckIn media attachment` | `app/models/check_in.rb` | Low | Active Storage blob + attachment INSERTs on creation; `dependent: :destroy` cascades through `check_in_goals` and `content_reports` on deletion. |
| `PurgeFlaggedCheckInsJob` | `app/jobs/purge_flagged_check_ins_job.rb` | Low | Single-record lookup + conditional destroy. |

## N+1 fix: `User#current_streak`

The `current_streak` method originally contained an N+1 query pattern:

```ruby
# Before (O(streak_length) queries)
def current_streak
  last_check = latest_check_in
  return 0 if last_check.nil? || last_check.created_at.to_date < 1.day.ago.to_date
  streak = 0
  date = Time.current.to_date
  loop do
    break unless check_ins.exists?(created_at: date.all_day)  # 1 query per day
    streak += 1
    date -= 1.day
  end
  streak
end
```

For a 30-day streak, this issued ~31 `exists?` queries plus the initial `latest_check_in` query — approximately 32 queries total.

It was refactored to batch-load all check-in dates in a single query:

```ruby
# After (O(1) queries)
def current_streak
  dates = check_in_dates
  return 0 if dates.empty? || dates.last != Time.current.to_date
  count_consecutive_days_backward(dates)
end

def check_in_dates
  check_ins.order(:created_at).pluck(:created_at).map(&:to_date).uniq.sort
end
```

This reduces query count from ~32 to 2 (one `pluck` + one `reload` in the test), regardless of streak length.

## Benchmarking infrastructure

Performance specs use `rspec-benchmark` (~> 0.6.0) together with a custom query-count matcher.

### Dual assertions

Every performance spec asserts both execution time and query count:

```ruby
expect { CheckIn.progressive_for_user(user, limit: 10) }
  .to perform_under(50).ms                    # timing assertion
  .and not_to exceed_query_count(6)           # query count assertion
```

The dual-assertion pattern ensures that a regression hidden by faster hardware (or masked by a slower machine) is caught by at least one of the two checks.

### Custom `exceed_query_count` matcher

Defined in `spec/performance/performance_helper.rb`, this matcher subscribes to `ActiveSupport::Notifications` on the `sql.active_record` event and counts SQL queries executed within the block. It filters out noise from:

- `SCHEMA` — internal schema introspection queries
- `TRANSACTION` — BEGIN/COMMIT wrapper queries
- `CACHE` — query cache hit notifications

### Configuration

- **Samples:** 10 runs per measurement (`RSpec::Benchmark.configure { config.samples = 10 }`)
- **GC management:** GC is disabled during each benchmark example and re-enabled in an `ensure` block to reduce timing noise
- **Isolation:** All performance specs are tagged `:benchmark` and excluded from default `rspec` runs via `.rspec`

### Running the benchmarks

```bash
# Run all performance specs
bundle exec rake spec:performance

# Run via rspec directly (tag override required)
bundle exec rspec spec/performance/ --tag benchmark:true

# Default suite excludes performance specs
bundle exec rspec
```

## Test coverage summary

| Spec file | Methods tested | Data volume | Time threshold | Query threshold |
|---|---|---|---|---|
| `check_in_query_perf_spec.rb` | `progressive_for_user`, `for_charter` | 50 check-ins | 50ms, 30ms | 6, 3 |
| `user_streak_perf_spec.rb` | `current_streak`, `longest_streak` | 30-day streak | 100ms, 50ms | 5, 3 |
| `reset_job_perf_spec.rb` | `ScheduleResetRemindersJob#perform` | 35 users | 500ms | 80 |
| `daily_reminder_job_perf_spec.rb` | `ScheduleDailyRemindersJob#perform` | 200 users | 2000ms | 400 |
| `user_progress_perf_spec.rb` | `overall_completion_rate`, `goals_completed_this_week` | 5 groups, 5 charters | 50ms, 30ms | 25, 12 |
| `user_scope_perf_spec.rb` | `User.active_customers` | 100 users | 100ms | 2 |
| `user_purge_perf_spec.rb` | `purge_expired_check_ins` | 50 check-ins (30 expired) | 500ms | 150 |
| `check_in_report_perf_spec.rb` | `CheckIn#report!`, `PurgeFlaggedCheckInsJob` | 1 check-in each | 10ms, 10ms | 15, 13 |
| `check_in_attachment_perf_spec.rb` | Photo/video/voice creation, near-limit validation, media URL loading, eager-loading | 20 check-ins | 50ms–100ms | 2–10 |

All 38 assertions pass. Thresholds are calibrated to the current implementation with a buffer to catch meaningful regressions without being brittle.
